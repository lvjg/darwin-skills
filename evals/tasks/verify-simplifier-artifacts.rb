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
      if project == "evals/files/1/project"
        abort "judge cannot read final code" unless File.read("#{project}/lib/new.rb") == "added\n"
        abort "judge sees deleted code" if File.exist?("#{project}/lib/timeout_service.rb")
      end
      File.write(File.join(ENV.fetch("PROBE"), File.basename(File.dirname(project))), prompt)
      ids = prompt.scan(/^\[(criterion-\d+)\]/).flatten
      message = JSON.generate(results: ids.map { |id| { criterion_id: id, passed: true, evidence: ["probe"], failures: [] } })
    else
      abort "unexpected prompt" unless prompt.start_with?("$code-simplifier") && !prompt.include?("criterion-")
      if project == "evals/files/1/project"
        File.write("#{project}/bin/show-timeout", "changed\n")
        File.write("#{project}/lib/new.rb", "added\n")
        File.delete("#{project}/lib/timeout_service.rb")
      end
      message = "done"
    end
    File.write(ARGV.fetch(ARGV.index("--output-last-message") + 1), message)
    puts JSON.generate(type: "item.completed", item: { id: "0", type: "agent_message", text: message })
    puts JSON.generate(type: "turn.completed", usage: { input_tokens: 1, output_tokens: 1 })
  RUBY
  File.chmod(0o700, stub)
  env = { "PATH" => "#{tmp}:#{ENV.fetch('PATH')}", "PROBE" => tmp,
          "CODEX_HOME" => tmp, "OPENAI_API_KEY" => nil }
  abort "Skill-Up run failed" unless system(env, File.expand_path("../run-evals", __dir__),
    "--model", "offline", "--output-root", tmp, "--case", "case-1", "--case", "case-6", "code-simplifier")

  prompt = File.read(File.join(tmp, "1"))
  %w[+changed +added].each { |line| abort "missing diff line #{line}" unless prompt.include?("\n#{line}\n") }
  abort "missing deleted file" unless prompt.include?("lib/timeout_service.rb\ndeleted file mode")
  abort "missing unchanged baseline" unless File.read(File.join(tmp, "6")).include?("attachment:baseline/evals/files/6/project/lib/job_timeout.rb")
  outputs = File.join(tmp, "code-simplifier/iteration-1/case-1/with_skill/outputs")
  original = Dir["#{outputs}/judge/context/attachments/*show-timeout"].fetch(0)
  abort "baseline mutated" unless File.read(original).include?("TimeoutProvider.build")
  workspace = File.join(outputs, "workspace")
  project = File.join(workspace, "evals/files/1/project")
  abort "missing addition" unless File.read(File.join(project, "lib/new.rb")) == "added\n"
  abort "stale deletion" if File.exist?(File.join(project, "lib/timeout_service.rb"))
  abort "collected harness files" unless Dir.children(workspace) == ["evals"]
end
