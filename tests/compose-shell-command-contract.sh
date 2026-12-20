#!/usr/bin/env bash
set -euo pipefail

repo_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

ruby - "$repo_root/compose/docker-compose.yml" <<'RUBY'
require "psych"
require "shellwords"

def mapping_pairs(node)
  abort "expected a YAML mapping" unless node.is_a?(Psych::Nodes::Mapping)

  node.children.each_slice(2).each_with_object({}) do |(key, value), result|
    result[key.value] = value
  end
end

root = Psych.parse_file(ARGV.fetch(0)).root
services = mapping_pairs(mapping_pairs(root).fetch("services"))
shell_command_services = []
string_command_services = []

services.each do |name, node|
  service = mapping_pairs(node)
  entrypoint = service["entrypoint"]
  next unless entrypoint

  tokens = if entrypoint.is_a?(Psych::Nodes::Sequence)
             entrypoint.children.map { |argument| argument.value.to_s }
           elsif entrypoint.is_a?(Psych::Nodes::Scalar)
             Shellwords.split(entrypoint.value)
           else
             []
           end
  shell_index = tokens.index do |token|
    File.basename(token).match?(/\A(?:sh|bash|dash|ash|zsh)\z/)
  end
  next unless shell_index
  next unless tokens.drop(shell_index + 1).any? do |argument|
    argument.match?(/\A-[a-z]*c[a-z]*\z/i)
  end

  shell_command_services << name
  string_command_services << name if service["command"].is_a?(Psych::Nodes::Scalar)
end

unless string_command_services.empty?
  abort "shell -c entrypoint has string-form command: #{string_command_services.join(', ')}"
end

storage_init = mapping_pairs(services.fetch("terrakube-storage-init"))
storage_command = storage_init["command"]
unless storage_command.is_a?(Psych::Nodes::Sequence) &&
       storage_command.children.length == 1 &&
       storage_command.children.first.is_a?(Psych::Nodes::Scalar)
  abort "storage initialization command must be a one-element YAML list"
end

storage_command_text = storage_command.children.first.value
unless storage_command_text.include?("lifecycle rule import")
  abort "storage initialization command must import the lifecycle rule"
end
if storage_command_text.include?("lifecycle rule add")
  abort "storage initialization command must not add lifecycle rules"
end

puts "compose-shell-command-contract: checked #{shell_command_services.length} shell command services; all commands use list form"
RUBY
