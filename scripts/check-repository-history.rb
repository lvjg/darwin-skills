#!/usr/bin/env ruby
# frozen_string_literal: true

require "open3"
require "optparse"

# Keep the blocked term from matching the source of the check itself.
blocked_term = /sense[t]ime/i
ref_names = []
OptionParser.new do |options|
  options.banner = "Usage: ruby scripts/check-repository-history.rb [--ref NAME] [REV ...]"
  options.on("--ref NAME", "Also check this ref name") { |name| ref_names << name }
end.parse!

failed = false
ref_names.select { |name| blocked_term.match?(name) }.each do |name|
  warn "Blocked term in Git ref #{name.inspect}"
  failed = true
end

revisions = ARGV.empty? ? ["HEAD"] : ARGV
objects, status = Open3.capture2("git", "--no-replace-objects", "rev-list", "--objects",
                                "--no-object-names", "--end-of-options", *revisions, "--")
abort "Cannot enumerate Git history" unless status.success?

Open3.popen2("git", "--no-replace-objects", "cat-file", "--batch") do |requests, responses, process|
  responses.binmode
  objects.each_line do |object_id|
    requests.write(object_id)
    id, type, size = responses.readline.split
    abort "Cannot read Git object #{object_id.chomp}" unless size

    contents = responses.read(Integer(size))
    abort "Incomplete Git object #{id}" unless responses.read(1) == "\n"
    next unless blocked_term.match?(contents)

    warn "Blocked term in Git #{type} #{id}"
    failed = true
  end
  requests.close
  abort "Cannot read Git history" unless process.value.success?
end

exit 1 if failed
puts "Checked #{objects.lines.count} Git objects for blocked terms."
