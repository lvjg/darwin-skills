# frozen_string_literal: true

require "rbconfig"

if ARGV.empty?
  %w[api job].each do |name|
    exit 1 unless system(RbConfig.ruby, __FILE__, name)
  end
  exit
end

name = ARGV.fetch(0)
require_relative "../lib/#{name}_limit"
entry = name == "api" ? ApiLimit : JobLimit
{
  nil => 100, "soon" => 100, "" => 100, "20" => 20, 100 => 100,
  "200" => 100, "0" => 0, "-2" => -2
}.each do |input, expected|
  abort "#{entry} behavior changed for #{input.inspect}" unless entry.apply(input) == expected
end
