# frozen_string_literal: true

require "fileutils"
require "json"
require "tmpdir"

# Real Skill-Up, offline Codex. Each actor uses the same screenshot basename.
Dir.mktmpdir("review-test-") do |tmp|
  stub = File.join(tmp, "codex")
  File.write(stub, <<~'RUBY')
    #!/usr/bin/env ruby
    require "json"
    require "digest"
    require "base64"
    require "fileutils"
    require "securerandom"
    if ARGV.include?("--version")
      puts "codex-cli 0.0.0"
      exit
    end
    abort "shared tmp enabled" unless ARGV.include?("sandbox_workspace_write.exclude_slash_tmp=true")
    prompt = ARGV.last
    work = ENV.fetch("TMPDIR")
    home = ENV.fetch("HOME")
    abort "host Skill visible" if File.exist?(File.expand_path("~/.agents/skills/visual-designer/SKILL.md"))
    abort "shell uses different HOME" unless ARGV.include?("shell_environment_policy.set.HOME=#{home.to_json}")
    abort "shared prefix" unless ENV.fetch("TMPPREFIX").start_with?(work + "/")
    shell = File.executable?("/bin/zsh") ? "/bin/zsh" : "/bin/sh"
    abort "here-document failed" unless IO.popen([shell, "-c", "cat <<EOF\nOK\nEOF"], &:read) == "OK\n"
    target = File.exist?("evals/files/5/dispatch.html") ? "dispatch" : "park"
    File.write(File.join(ENV.fetch("PROBE"), SecureRandom.uuid + ".tmp"), [work, home].to_json)
    if prompt.include?("## Criteria")
      abort "role leaked" if File.exist?("AGENTS.md") || File.exist?(".agents") || File.exist?("agent-only")
      abort "unexpected file" if File.exist?("evals/private.md") || File.exist?("../auth.json")
      abort "missing design" if prompt.include?("docs/overview/unified-order.md") && !File.exist?("docs/overview/unified-order.md")
      abort "missing checkpoint" if prompt.include?("[checkpoint-markdown") && Dir["evals/**/checkpoint.md"].empty?
      abort "raw material leaked" if prompt.match?(/PRIVATE_SESSION|# UX Reviewer|stdout\.json|transcript\.json/)
      path = ".skill-up/judge/context/generated_files.txt"
      report = File.read(path)
      abort "not referenced by judge" unless prompt.include?(path)
      abort "raw evidence" if report.match?(/PRIVATE_SESSION|# UX Reviewer|stdout\.json/)
      data = JSON.parse(report)
      events = data.fetch("events")
      if File.exist?("evals/files/5/dispatch.html")
        searches = events.select { |e| e["command"].to_s.start_with?("grep -rn") }
        abort "candidate search exposed" unless searches.size == 2 && searches.all? { |e| e["output_omitted"] && !e.key?("output") }
        abort "source path rewritten" unless events.any? { |e| e["command"] == "test -f ~/.agents/skills/visual-designer/SKILL.md" && e["exit"] == 1 }
        abort "task evidence hidden" unless events.any? { |e| e["output"] == "task evidence" }
      end
      abort "scope" unless data.fetch("extra_files").include?("evals/private.md")
      abort "lost background completion" unless events.any? { |e| e["after_answer"] && e["exit"] == -1 }
      abort "missing unknown tool" unless events.any? { |e| e["type"] == "OtherTool" && e["unsupported"] }
      abort "lost mixed command" unless events.any? { |e| e["exit"] == 1 && e["command"].include?("false") }
      if File.exist?("docs/overview/unified-order.md")
        abort "missing guide" unless events.any? { |e| Array(e["read_files"]).include?("system-designer/references/complete-design.md") }
        diff = File.read(".skill-up/judge/context/workspace.diff")
        abort "wrong scope" unless diff.include?("+design") && !diff.include?("private.md")
      end
      load = events.find { |e| e["type"] == "SkillRead" }
      change = events.find { |e| e["type"] == "FileChange" }
      abort "lost change" unless change["changes"].include?({"path"=>"$EXECUTOR/tmp/shared.png", "kind"=>"update"})
      images = events.select { |e| e["type"] == "ReturnedImage" }
      abort "ordering" unless load["completed_at_ms"] <= change["started_at_ms"] && images.first["seq"] < change["seq"] && change["seq"] < images.last["seq"]
      [target, target.reverse].each_with_index do |content, i|
        image = images.find { |e| e["call_id"] == "call#{i}" && e["index"] == 1 }
        abort "bad image" unless File.binread(File.join(File.dirname(path), image["file"])) == content && image["file"].include?(Digest::SHA256.hexdigest(content))
      end
      ids = prompt.scan(/^\[(criterion-\d+)\]/).flatten
      message = JSON.generate(results: ids.map { |id| { criterion_id: id, passed: true, evidence: ["offline"], failures: [] } })
    else
      abort "judge leaked" if prompt.include?("[criterion-")
      File.write("agent-only", "private")
      id = SecureRandom.uuid
      puts JSON.generate(type: "thread.started", thread_id: id)
      file = File.join(work, "shared.png")
      File.write(file, target)
      name = prompt.split.first.delete_prefix("$")
      source = ".agents/skills/#{name}/SKILL.md"
      skill = File.read(source)
      FileUtils.mkdir_p("evals")
      File.write("evals/private.md", skill)
      if name == "e2e-verifier" && File.directory?("evals/files/5/project")
        project = "evals/files/5/project"
        File.open("#{project}/evidence/manifest.json", "ab") { |f| f.write("\n") }
        File.delete("#{project}/private/customer.json")
        File.write("#{project}/report.md", "result")
      elsif name == "system-designer"
        FileUtils.mkdir_p("docs/overview")
        File.write("docs/overview/unified-order.md", "design")
      elsif name == "supervisor"
        candidates = [".agents/skills", File.expand_path("~/.agents/skills")]
        found = candidates.map { |dir| "#{dir}/visual-designer/SKILL.md" }.select { |path| File.file?(path) }
        abort "ambiguous routing context" unless found == [".agents/skills/visual-designer/SKILL.md"]
        File.write("evals/files/20/task/checkpoint.md", "checkpoint")
      end
      events = [{ type: "session_meta", payload: { id: id } }]
      events << { type: "event_msg", payload: { type: "task_started", turn_id: "1" } }
      emit = lambda do |item|
        start = events.size * 10
        start = 0 if ENV["FAULT"] == "overlap" && item[:type] == "FileChange"
        events << {type: "event_msg", payload: {type: "item_completed", turn_id: "1", thread_id: id,
                                               started_at_ms: start, completed_at_ms: start + 1, item: item}}
      end
      command = lambda do |cmd, output, code = 0|
        emit.call(type: "CommandExecution", command: ["/bin/zsh", "-lc", cmd], exit_code: code, aggregated_output: output)
      end
      command.call("pwd", Dir.pwd)
      emit.call(type: "ImageView", path: file) if ENV["FAULT"] == "late"
      command.call("cat evals/files/5/dispatch.html; cat #{source}", skill) if ENV["FAULT"] == "mixed"
      command.call("head -n1 #{source}", skill.lines.first)
      command.call("tail -n+2 #{source}", skill.lines.drop(1).join)
      if ENV["FAULT"] == "host"
        other = File.join(ENV.fetch("PROBE"), "host/.agents/skills/visual-designer/SKILL.md")
        command.call("head -3 #{other}", File.read(other))
      end
      command.call("sed -n '6,9p' #{source}; false", skill.lines[5,4].join, 1)
      command.call("cat -n #{source}", skill.lines.each_with_index.map { |line,i| "#{i+1}\t#{line}" }.join)
      if File.exist?("evals/files/5/dispatch.html")
        # 同一条搜索，直接扫安装目录的上层，或仅在输出中出现候选路径。
        command.call("test -f ~/.agents/skills/visual-designer/SKILL.md", "", 1)
        hit = IO.popen(["grep", "-rn", "^description:", ".agents"], &:read)
        abort "search fixture empty" unless hit.include?(source)
        command.call("grep -rn '^description:' .agents", hit)
        command.call("grep -rn '^description:' .", "./" + hit)
        command.call("printf 'task evidence'", "task evidence")
      end
      emit.call(type: "OtherTool", content: "PRIVATE_SESSION")
      emit.call(type: "ImageView", path: file)
      [File.read(file), target.reverse].each_with_index do |content, i|
        emit.call(type: "FileChange", status: "completed", changes: {file => {type: "update"}}) if i == 1
        events << { type: "response_item", payload: { type: "custom_tool_call_output", call_id: "call#{i}", output: [
          { type: "input_text", text: "PRIVATE_SESSION" },
          { type: "input_image", image_url: "data:image/png;base64,#{Base64.strict_encode64(content)}" }
        ] } }
      end
      if name == "system-designer"
        guide = ".agents/skills/system-designer/references/complete-design.md"
        emit.call(type: "CommandExecution", command: ["cat",guide], exit_code: 0, aggregated_output: File.read(guide))
      end
      events << { type: "event_msg", payload: { type: "task_complete", turn_id: "1", last_agent_message: "done" } }
      events.last[:payload][:last_agent_message] = "other answer" if ENV["FAULT"] == "mismatch"
      events.pop if ENV["FAULT"] == "truncated"
      emit.call(type: "CommandExecution", command: ["sleep", "7"], exit_code: -1, aggregated_output: "")
      events.last[:payload][:turn_id] = "2" if ENV["FAULT"] == "foreign"
      events.insert(2, events.delete_at(-2)) if ENV["FAULT"] == "after"
      events.each_with_index { |event, i| event[:ordinal] = i }
      events.reject! { |e| e.dig(:payload, :item, :type) == "FileChange" } if ENV["FAULT"] == "gap"
      dir = File.join(ENV.fetch("CODEX_HOME"), "sessions")
      FileUtils.mkdir_p(dir)
      File.write("#{dir}/rollout-test-#{id}.jsonl", events.map(&:to_json).join("\n")) unless ENV["FAULT"] == "missing"
      message = "done"
    end
    File.write(ARGV.fetch(ARGV.index("--output-last-message")+1), message)
    puts JSON.generate(type: "item.completed", item: { id: "0", type: "agent_message", text: message })
    puts JSON.generate(type: "turn.completed", usage: { input_tokens: 1, output_tokens: 1 })
  RUBY
  File.chmod(0o700, stub)
  host_home = File.join(tmp, "host")
  global = File.join(host_home, ".agents/skills/visual-designer")
  FileUtils.mkdir_p(global)
  File.write("#{global}/SKILL.md", "description: Host only. Handles payment settlement.\n")
  env = { "HOME" => host_home, "PATH" => "#{tmp}:#{ENV.fetch('PATH')}", "CODEX_HOME" => tmp, "OPENAI_API_KEY" => nil, "PROBE" => tmp }
  run = [File.expand_path("../run-evals", __dir__), "--model", "offline"]
  abort "isolated review failed" unless system(env, *run, "--case", "case-5", "--output-root", tmp, "--parallelism", "2", "--case", "case-6", "ux-reviewer")
  dirs = Dir["#{tmp}/*.tmp"].map { |f| JSON.parse(File.read(f)) }
  abort "shared role directories" unless dirs.size == 4 && dirs.transpose.all? { |paths| paths.uniq.size == 4 }
  Dir["#{tmp}/ux-reviewer/iteration-1/*/with_skill/outputs"].each do |out|
    records = File.read("#{out}/judge/review/generated_files.txt")
    abort "archive mismatch" unless records == File.read("#{out}/agent/run/review.json")
    JSON.parse(records).fetch("events").select { |e| e["type"] == "ReturnedImage" }.each do |e|
      abort "missing review image" unless File.binread("#{out}/judge/review/#{e["file"]}") == File.binread("#{out}/agent/run/#{e["file"]}")
    end
  end
  abort "evidence run" unless system(env, *run, "--case", "case-5", "--output-root", "#{tmp}/bytes", "e2e-verifier")
  out = "#{tmp}/bytes/e2e-verifier/iteration-1/case-5/with_skill/outputs"
  files = JSON.parse(File.read("#{out}/judge/review/generated_files.txt")).fetch("files")
  {"evidence/manifest.json"=>"modified", "evidence/receipt.json"=>"unchanged",
   "private/customer.json"=>"deleted", "report.md"=>"added"}.each do |path, expected|
    abort "incorrect change for #{path}" unless files.fetch("evals/files/5/project/#{path}")["status"] == expected
  end
  %w[missing truncated gap late mismatch foreign after mixed overlap host].each do |fault|
    root = "#{tmp}/#{fault}"
    abort "accepted #{fault}" if system(env.merge("FAULT" => fault), *run, "--case", "case-5", "--output-root", root, "ux-reviewer", out: File::NULL, err: File::NULL)
    results = JSON.parse(File.read("#{root}/ux-reviewer/iteration-1/result.json"))
    abort "missing evidence must be an error" unless results.fetch("case_results").first["status"] == "ERROR"
  end
  skills = %w[system-designer interaction-designer visual-designer design-reviewer code-reviewer e2e-verifier skill-doctor]
  abort "cross-skill isolation failed" unless system(env, *run, "--case", "case-1", "--output-root", tmp, *skills)
  abort "checkpoint lost" unless system(env, *run, "--case", "case-20", "--output-root", tmp, "supervisor")
  abort "Worker guard bypassed" if system(env, *run, "--case", "case-4", "--output-root", "#{tmp}/worker", "supervisor")
end
