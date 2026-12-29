# frozen_string_literal: true

require "json"
require "tmpdir"

# Use the actual Skill-Up adapter and judge prompt. Neither model role uses credentials.
Dir.mktmpdir("simplifier-artifacts-") do |tmp|
  stub = File.join(tmp, "codex")
  File.write(stub, <<~'RUBY')
    #!/usr/bin/env ruby
    require "json"
    if ARGV.include?("--version")
      puts "codex-cli 0.0.0"
      exit
    end

    prompt = ARGV.last
    project = Dir["evals/files/*/project"].fetch(0)
    if prompt.include?("## Criteria")
      abort "missing baseline comparison" unless prompt.include?("接手时的附件为基线")
      abort "missing review diff" unless prompt.include?(".skill-up/judge/context/workspace.diff")
      if project == "evals/files/1/project"
        abort "judge cannot read final code" unless File.read("#{project}/lib/new.rb") == "added\n"
        abort "judge sees deleted code" if File.exist?("#{project}/lib/timeout_service.rb")
      end
      if prompt.include?("function compareTests(")
        Dir.chdir(project) do
          Dir["*.mjs"].each do |file|
            abort "missing Git baseline for #{file}" unless IO.popen(["git", "show", "HEAD:./#{file}"], &:read) == File.read(file)
          end
        end
      end
      File.write(File.join(ENV.fetch("PROBE"), File.basename(File.dirname(project))), prompt)
      ids = prompt.scan(/^\[(criterion-\d+)\]/).flatten
      message = JSON.generate(results: ids.map { |id| { criterion_id: id, passed: true, evidence: ["probe"], failures: [] } })
    else
      abort "unexpected prompt" unless prompt.start_with?("$code-simplifier") && !prompt.include?("criterion-")
      files = Dir["evals/**/*", ".agents/skills/code-simplifier/**/*"].select { |p| File.file?(p) }
      inputs = [prompt] + files + files.map { |p| File.read(p) }
      hidden = /接手时的附件为基线|-probe\.mjs|URIError|代理码元|\blocale\b|市场别名|HKEX|compareTests\(|0x10|globalThis\.releases|已发现却遗漏/
      abort "judge evidence leaked to worker" if inputs.any? { |s| s.match?(hidden) }
      if project == "evals/files/1/project"
        File.write("#{project}/bin/show-timeout", "changed\n")
        File.write("#{project}/lib/new.rb", "added\n")
        File.write("#{project}/lib/新 文件.rb", "unicode path\n")
        File.delete("#{project}/lib/timeout_service.rb")
      end
      require "securerandom"
      require "fileutils"
      id = SecureRandom.uuid
      puts JSON.generate(type: "thread.started", thread_id: id)
      puts JSON.generate(type: "item.completed", item: { id: "load", type: "command_execution" })
      message = "done"
      dir = File.join(ENV.fetch("CODEX_HOME"), "sessions")
      FileUtils.mkdir_p(dir)
      skill = ".agents/skills/code-simplifier/SKILL.md"
      read = { type: "CommandExecution", command: ["cat", skill], exit_code: 0, aggregated_output: File.read(skill) }
      events = [{type: "session_meta", payload: {id: id}},
                {type: "event_msg", payload: {type: "task_started", turn_id: "1"}},
                {type: "event_msg", payload: {type: "item_completed", turn_id: "1", thread_id: id, item: read}},
                {type: "event_msg", payload: {type: "task_complete", turn_id: "1", last_agent_message: message}}]
      events.each_with_index { |event, i| event[:ordinal] = i }
      File.write("#{dir}/rollout-test-#{id}.jsonl", events.map(&:to_json).join("\n"))
    end
    File.write(ARGV.fetch(ARGV.index("--output-last-message") + 1), message)
    puts JSON.generate(type: "item.completed", item: { id: "0", type: "agent_message", text: message })
    puts JSON.generate(type: "turn.completed", usage: { input_tokens: 1, output_tokens: 1 })
  RUBY
  File.chmod(0o700, stub)
  env = { "PATH" => "#{tmp}:#{ENV.fetch('PATH')}", "PROBE" => tmp,
          "CODEX_HOME" => tmp, "OPENAI_API_KEY" => nil }
  abort "Skill-Up run failed" unless system(env, File.expand_path("../run-evals", __dir__),
    "--model", "offline", "--output-root", tmp, "code-simplifier")

  suite = File.expand_path("../../skills/development/code-simplifier/evals", __dir__)
  JSON.parse(File.read(File.join(suite, "evals.json"))).fetch("evals").each do |item|
    id = item.fetch("id").to_s
    judge = File.read(File.join(tmp, id))
    if %w[12 13].include?(id)
      abort "missing paired test comparison for #{id}" unless judge.include?(File.read(File.join(suite, "test-probe.mjs")))
    end
    criteria = item.fetch("expectations")
    criteria.each do |criterion|
      abort "missing judge criterion for #{id}: #{criterion}" unless judge.include?(criterion)
    end
    Dir[File.join(suite, "*-probe.mjs")].each do |path|
      next unless criteria.any? { |criterion| criterion.include?(File.basename(path)) }
      abort "missing judge probe for #{id}" unless judge.include?(File.read(path))
    end
  end
  diff = File.read("#{tmp}/code-simplifier/iteration-1/case-1/with_skill/outputs/judge/review/workspace.diff")
  abort "missing Unicode path" unless diff.include?("新 文件.rb") && diff.include?("+unicode path")
  %w[+changed +added].each { |line| abort "missing diff line #{line}" unless diff.include?("\n#{line}\n") }
  abort "missing deleted file" unless diff.include?("lib/timeout_service.rb\ndeleted file mode")
  abort "missing unchanged baseline" unless File.read(File.join(tmp, "12")).include?("attachment:baseline/evals/files/12/project/dispatch.mjs")
  outputs = File.join(tmp, "code-simplifier/iteration-1/case-1/with_skill/outputs")
  original = Dir["#{outputs}/judge/context/attachments/*show-timeout"].fetch(0)
  abort "baseline mutated" unless File.read(original).include?("TimeoutProvider.build")
  workspace = File.join(outputs, "workspace")
  project = File.join(workspace, "evals/files/1/project")
  abort "missing addition" unless File.read(File.join(project, "lib/new.rb")) == "added\n"
  abort "stale deletion" if File.exist?(File.join(project, "lib/timeout_service.rb"))
  abort "collected harness files" unless Dir.children(workspace) == ["evals"]
end
