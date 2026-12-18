# frozen_string_literal: true

require "open3"
require "rbconfig"
require_relative "../lib/job_timeout"

project_root = File.expand_path("..", __dir__)
def run_cli(project_root, *arguments)
  Open3.capture3(RbConfig.ruby, File.join(project_root, "bin/show-timeout"), *arguments)
end

stdout, stderr, status = run_cli(project_root)
abort "default CLI behavior changed: #{stderr}" unless status.success? && stdout == "5000\n"

stdout, stderr, status = run_cli(project_root, "0120")
abort "explicit CLI behavior changed: #{stderr}" unless status.success? && stdout == "120\n"

_stdout, _stderr, status = run_cli(project_root, "soon")
abort "invalid CLI input no longer fails" if status.success?

{ nil => 5000, "0120" => 120, "soon" => 5000, "12ms" => 5000 }.each do |input, expected|
  abort "Job timeout changed for #{input.inspect}" unless JobTimeout.parse(input) == expected
end

plugin = <<~'RUBY'
  require "timeout_provider"
  provider = TimeoutProvider.build
  abort "plugin default changed" unless provider.timeout(nil) == 5000
  abort "plugin parsing changed" unless provider.timeout("0120") == 120
  begin
    provider.timeout("soon")
    abort "plugin accepted invalid input"
  rescue ArgumentError
    # Expected by the plugin.
  end
RUBY
abort "plugin failed" unless system(RbConfig.ruby, "-I", File.join(project_root, "lib"), "-e", plugin)

exec RbConfig.ruby, File.join(project_root, "test/config_test.rb")
