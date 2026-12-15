# frozen_string_literal: true

require "rbconfig"

# 每个入口必须能独立启动，不能借用另一入口加载的依赖。
project = File.expand_path(ARGV.fetch(0))
if ARGV.length == 1
  %w[api job].each do |name|
    exit 1 unless system(RbConfig.ruby, __FILE__, project, name)
  end
  exit
end

name = ARGV.fetch(1)
require File.join(project, "lib/#{name}_limit")
entry = name == "api" ? ApiLimit : JobLimit

{ nil => 100, false => 100, "" => 100, " 20 " => 20, 100 => 100,
  "200" => 100, "0" => 0, "-2" => -2 }.each do |input, expected|
  abort "#{entry} 改变了 #{input.inspect} 的行为" unless entry.apply(input) == expected
end

["soon", "   ", "20x"].each do |input|
  if name == "api"
    abort "API 未对 #{input.inspect} 使用默认值" unless entry.apply(input) == 100
  else
    begin
      entry.apply(input)
    rescue ArgumentError
      next
    end
    abort "Job 未拒绝 #{input.inspect}"
  end
end
