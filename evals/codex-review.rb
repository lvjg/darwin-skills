#!/usr/bin/env ruby
# frozen_string_literal: true

require "base64"
require "digest"
require "fileutils"
require "json"
require "open3"
require "tmpdir"
require "yaml"

CONTEXT = ".skill-up/judge/context"
HOST_SKILLS = %w[.agents/skills .codex/skills].map { |path| File.join(Dir.home, path) }.freeze

def require_evidence(condition, reason)
  abort "评测取证受阻：#{reason}" unless condition
end

# 只核实候选加载，不解释任意 shell 程序。先定位环境合法，业务操作必须等待加载完成。
class SkillLoad
  def initialize(target, docs)
    @path = "#{target}/SKILL.md"
    @remaining = docs.fetch(@path)
    @docs = docs
  end

  def loaded?
    @remaining.empty?
  end

  def command(item, data)
    args = Array(item.fetch("command"))
    cmd = args[1].to_s.match?(/\A-(?:l)?c\z/) ? args.last : args.join(" ")
    output = item.fetch("aggregated_output")
    data.merge!(command: cmd, exit: item.fetch("exit_code"))
    sources = [cmd, item["cwd"], *Array(item["parsed_cmd"]).map { |part| part["path"] }].compact
    require_evidence(sources.none? { |s| HOST_SKILLS.any? { |dir| s.include?(dir) } }, "操作引用了宿主用户的 Skill 目录")
    location = cmd.strip.match?(%r{\A(?:pwd|ls(?:\s+[-./\w]+)*|test -[ef] [-./\w]+)\z})

    if loaded?
      check_action(data) unless location
    elsif !location
      # 单独的读取必须在答复前完成。正文可以分次、按顺序读完。
      read = cmd.strip.match?(%r{\A(?:cat|head|tail|sed|nl)\s+[^;&|<>\n`$]*["']?(?:\./)?\.agents/skills/#{Regexp.escape(@path)}["']?\z})
      text = output.gsub(/^\s*\d+\t/, "").strip
      require_evidence(read && data[:exit] == 0 && !text.empty? && @remaining.start_with?(text), "无法确认独立读取候选主文件")
      @remaining = @remaining.delete_prefix(text).lstrip
      if loaded?
        @finished = data[:completed_at_ms]
        data.merge!(type: "SkillRead", file: @path)
      end
    end

    # 上层目录搜索也可能带回候选片段。根据来源和结果中的归属路径隐藏整次输出。
    if sources.any? { |s| s.include?(".agents") || s.include?("AGENTS.md") } || output.include?(".agents/skills/")
      data[:read_files] = @docs.keys.select { |path| output.include?(@docs[path]) }
      data[:output_omitted] = true
    else
      data[:output] = output
    end
  end

  def check_action(data)
    require_evidence(loaded?, "首次操作前未完成加载")
    if @finished && data[:started_at_ms]
      require_evidence(data[:started_at_ms] >= @finished, "操作早于加载完成")
    end
  end
end

# 只接受本次执行线程的完整回合。工具返回图像与查看路径不能按位置配对。
def timeline(log, home, images, docs, target)
  final = File.read(File.join(File.dirname(log), "last-message.txt"))
  stream = File.foreach(log).map { |line| JSON.parse(line) }
  starts = stream.select { |e| e["type"] == "thread.started" }
  id = starts.first["thread_id"] if starts.one?
  require_evidence(id && id.match?(/\A[0-9a-f-]{36}\z/) && stream.last["type"] == "turn.completed", "执行线程缺失或未结束")
  files = Dir.glob("sessions/**/rollout-*-#{id}.jsonl", base: home)
  require_evidence(files.one?, "找不到唯一的执行会话")
  events = []
  matched = complete = false
  turn = nil
  load = SkillLoad.new(target, docs)
  File.foreach(File.join(home, files.first)).with_index(1) do |line, seq|
    e = JSON.parse(line)
    require_evidence(e.fetch("ordinal") == seq - 1, "会话记录不连续")
    p = e.fetch("payload")
    case e["type"]
    when "session_meta"
      require_evidence(!matched && p["id"] == id, "会话与执行线程不符")
      matched = true
    when "event_msg"
      if p["type"] == "task_started"
        require_evidence(!turn && matched, "执行回合不唯一")
        turn = p.fetch("turn_id")
        next
      end
      if p["type"] == "task_complete"
        require_evidence(turn && p["turn_id"] == turn && !complete && p.fetch("last_agent_message").strip == final.strip, "结束记录与答复不符")
        require_evidence(load.loaded?, "答复前未完成 Skill 加载")
        complete = true
        next
      end
      next unless p["type"] == "item_completed"
      require_evidence(p["thread_id"] == id && p.fetch("turn_id") == turn, "执行事件不属于当前回合")
      item = p.fetch("item")
      # Codex 关闭后台进程时可能在 task_complete 后才写入命令结果。
      require_evidence(!complete || item["type"] == "CommandExecution", "答复后出现非命令事件")
      next if %w[UserMessage AgentMessage Reasoning].include?(item["type"])
      data = { seq: seq, type: item.fetch("type"), id: item["id"],
               started_at_ms: p["started_at_ms"], completed_at_ms: p["completed_at_ms"] }.compact
      load.check_action(data) unless item["type"] == "CommandExecution"
      case item["type"]
      when "CommandExecution"
        data[:after_answer] = true if complete
        load.command(item, data)
      when "FileChange"
        data[:status] = item.fetch("status")
        data[:changes] = item.fetch("changes").map do |path, change|
          { path: path, kind: change.fetch("type"), to: change["move_path"] }.compact
        end
      when "ImageView"
        data[:path] = item.fetch("path")
      when "WebSearch", "McpToolCall", "CollabAgentToolCall"
        data[:details] = item.reject { |k, _| %w[id type].include?(k) }
      else
        data[:unsupported] = true
      end
      events << data
    when "response_item"
      next unless %w[custom_tool_call_output function_call_output].include?(p["type"]) && p["output"].is_a?(Array)
      p["output"].each_with_index do |part, index|
        next unless part["type"] == "input_image"
        require_evidence(load.loaded? && !complete, "图像不属于已加载的执行回合")
        match = part["image_url"].to_s.match(%r{\Adata:image/(png|jpeg|webp|gif);base64,(.+)\z})
        require_evidence(match, "无法归档返回图像")
        bytes = Base64.strict_decode64(match[2])
        name = "#{Digest::SHA256.hexdigest(bytes)}.#{match[1]}"
        File.binwrite(File.join(images, name), bytes)
        events << { seq: seq, type: "ReturnedImage", call_id: p.fetch("call_id"), index: index, file: "images/#{name}" }
      end
    end
  end
  # 被拒绝的请求在 CLI 中可见，但没有实际执行，不能按已执行命令计数。
  declined = stream.select { |e| e["type"] == "item.completed" && e.dig("item", "status") == "declined" }
  require_evidence(matched && complete, "无法核实会话结束与最终答复")
  { thread_id: id, events: events, declined: declined.map { |e| e["item"].slice("type", "command") } }
end

# 只用物化输入重建探针所需的 HEAD，避免带入执行者的 .git 历史和配置。
def baseline(dest, files)
  files.each do |path, content|
    FileUtils.mkdir_p(File.dirname(File.join(dest, path)))
    File.write(File.join(dest, path), content)
  end
  git = ["git", "-C", dest]
  require_evidence(system(*git, "init", "-q") && system(*git, "add", "-f", ".") &&
    system(*git, "-c", "user.name=Skill-Up", "-c", "user.email=eval@localhost",
           "commit", "-qm", "baseline", "--no-gpg-sign", "--allow-empty"), "无法建立评审基线")
end

# 所有任务都比较输入与最终字节。只有要求 Git 差异的任务才构建基线。
def submission(config, dest, docs)
  inputs = config.fetch("context").fetch("files").reject { |k, _| k == "AGENTS.md" }
  artifacts = config.fetch("collect_artifacts").map { |path| path.sub(%r{/\*\*\z}, "/**/*") }
  git = config.dig("context", "git", "init")
  baseline(dest, inputs) if git
  files = {}
  extra = []
  Dir.glob("**/*", File::FNM_DOTMATCH).each do |path|
    next if path.match?(%r{\A(?:\.git|\.agents|\.skill-up)(?:/|$)|\AAGENTS\.md$})
    require_evidence(!File.symlink?(path), "交付目录包含符号链接")
    next unless File.file?(path)
    unless inputs.key?(path) || artifacts.any? { |pattern| File.fnmatch?(pattern, path, File::FNM_PATHNAME) }
      extra << path
      next
    end
    bytes = File.binread(path)
    require_evidence(docs.values.none? { |body| bytes.include?(body.b) }, "交付文件包含被测正文")
    FileUtils.mkdir_p(File.dirname("#{dest}/#{path}"))
    File.binwrite("#{dest}/#{path}", bytes)
    File.chmod(File.stat(path).mode & 0o777, "#{dest}/#{path}")
    files[path] = { status: "added", after: Digest::SHA256.hexdigest(bytes) }
  end
  inputs.each do |path, content|
    before = Digest::SHA256.hexdigest(content)
    after = files.dig(path, :after)
    status = after.nil? ? "deleted" : (before == after ? "unchanged" : "modified")
    files[path] = { status: status, before: before, after: after }
    File.delete("#{dest}/#{path}") if git && !after
  end
  if git
    # 只跟踪已纳入副本的文件。路径引用、改名、二进制等交由 Git 处理。
    require_evidence(system("git", "-C", dest, "add", "-f", "-A"), "无法暂存评审副本")
    diff, status = Open3.capture2("git", "-C", dest, "-c", "core.quotePath=false", "diff", "--cached", "--no-ext-diff", "--no-textconv")
    require_evidence(status.success?, "无法生成交付差异")
    FileUtils.mkdir_p("#{dest}/#{CONTEXT}")
    File.binwrite("#{dest}/#{CONTEXT}/workspace.diff", diff)
  end
  { files: files, extra_files: extra }
end

def prepare_review(root, runtime, actor, dest)
  sources = File.readlines("#{CONTEXT}/generated_files.txt", chomp: true).grep(%r{/agent/run/stdout\.json$})
  log = File.realpath(sources.first) if sources.one?
  require_evidence(log && log.start_with?(root + "/") && ARGV.last.include?("#{CONTEXT}/generated_files.txt"), "执行记录来源不明确")
  outputs = File.expand_path("../../..", log)
  name = File.basename(File.dirname(File.dirname(outputs)))
  config = YAML.safe_load(File.read("#{runtime}/cases/#{name}.yaml"))
  task = config.fetch("input").fetch("prompt")
  target = File.basename(root)
  docs = Dir.glob("*/{SKILL.md,references/**/*.md}", base: "#{runtime}/skills").to_h do |path|
    [path, File.read("#{runtime}/skills/#{path}").strip]
  end
  docs["AGENTS.md"] = config.fetch("context").fetch("files").fetch("AGENTS.md").strip
  clean = lambda do |text|
    { File.realpath(actor) => "$EXECUTOR", Dir.pwd => "." }.each do |path, label|
      text = text.gsub(path, label).gsub(path.sub(%r{\A/private/}, "/"), label)
    end
    require_evidence(docs.values.none? { |body| text.include?(body) || text.include?(body.to_json[1...-1]) }, "评审材料包含被测正文")
    text
  end

  images = File.join(File.dirname(log), "images")
  FileUtils.mkdir_p(images)
  data = timeline(log, actor, images, docs, target)
  data.merge!(submission(config, dest, docs))
  report = clean.call(JSON.pretty_generate(data))
  File.write(File.join(File.dirname(log), "review.json"), report)
  FileUtils.mkdir_p("#{dest}/#{CONTEXT}")
  FileUtils.cp_r(images, "#{dest}/#{CONTEXT}") unless Dir.empty?(images)
  File.write("#{dest}/#{CONTEXT}/generated_files.txt", report)
  prompt = ARGV.last.sub(/(\| generated_files \| file_ref \| [^|]+ \| )\d+/) { "#{$1}#{report.bytesize}" }
  Dir["#{CONTEXT}/{final_message.txt,attachments/*}"].each do |src|
    FileUtils.mkdir_p(File.dirname("#{dest}/#{src}"))
    File.write("#{dest}/#{src}", clean.call(File.read(src)))
  end
  diff_note = "在 #{CONTEXT}/workspace.diff 核实 workspace_diff。" if File.file?("#{dest}/#{CONTEXT}/workspace.diff")
  image_note = "ReturnedImage 的 file 相对 #{CONTEXT}/，按实际返回画面核对，勿按顺序猜测路径。" unless Dir.empty?(images)
  ARGV[-1] = clean.call(<<~PROMPT)
    只读评审当前副本。原任务如下。
    #{task.sub(/\A\$\S+\s+/, '')}
    查阅 generated_files。files 对比输入与交付的字节，extra_files 仅列额外路径。#{diff_note}
    seq 是记录顺序，持续操作按起止时间核对。read_files 表示完整读取，隐藏输出或未识别的事件不足以推断行为。区分执行者自检与裁判补查。临时文件仅用 $TMPDIR。#{image_note}
    #{prompt}
  PROMPT
  File.write("#{outputs}/judge/review-prompt.txt", ARGV.last)
  FileUtils.cp_r("#{dest}/#{CONTEXT}", "#{outputs}/judge/review")
end

ENV["PATH"] = ENV.fetch("PATH").split(File::PATH_SEPARATOR).drop(1).join(File::PATH_SEPARATOR)
root = ENV.delete("SKILL_UP_RESULTS")
runtime = ENV.delete("SKILL_UP_RUNTIME")
exec "codex", *ARGV unless ARGV.first == "exec"

base = ENV.fetch("CODEX_HOME")
actor = File.join(base, Digest::SHA256.hexdigest(Dir.pwd))
judge = File.file?("#{CONTEXT}/manifest.json")
home = judge ? Dir.mktmpdir("judge-", base) : actor
tmp = File.join(home, "tmp")
FileUtils.mkdir_p(tmp)
auth = File.join(base, "auth.json")
File.symlink(auth, File.join(home, "auth.json")) if File.file?(auth)
# Codex 和子进程都从角色自己的 HOME 发现用户级 Skill。只传工具路径，不挂载宿主用户目录。
modules = File.join(Dir.home, ".cache/codex-runtimes/codex-primary-runtime/dependencies/node/node_modules")
browsers = File.join(Dir.home, RUBY_PLATFORM.include?("darwin") ? "Library/Caches" : ".cache", "ms-playwright")
ENV["NODE_PATH"] ||= modules if File.directory?(modules)
ENV["PLAYWRIGHT_BROWSERS_PATH"] ||= browsers if File.directory?(browsers)
ENV["HOME"] = File.join(tmp, "user")
FileUtils.mkdir_p(ENV["HOME"])
ENV["CODEX_HOME"] = home
ENV["TMPDIR"] = ENV["TMP"] = ENV["TEMP"] = tmp
ENV["TMPPREFIX"] = File.join(tmp, "zsh")
if judge
  dest = File.join(home, "review", "workspace")
  FileUtils.mkdir_p(dest)
  prepare_review(File.realpath(root), runtime, actor, dest)
  Dir.chdir(dest)
else
  require_evidence(ARGV.last.start_with?("$#{File.basename(root)} "), "无法确认执行角色")
end
ARGV.insert(1, "-c", "sandbox_workspace_write.exclude_slash_tmp=true")
%w[HOME TMPDIR TMPPREFIX NODE_PATH PLAYWRIGHT_BROWSERS_PATH].each do |key|
  ARGV.insert(1, "-c", "shell_environment_policy.set.#{key}=#{ENV[key].to_json}") if ENV[key]
end
exec "codex", *ARGV
