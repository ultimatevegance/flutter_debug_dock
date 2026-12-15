# The GitHub-hosted runner includes Ruby and a YAML parser. This step runs
# without publishing credentials and outputs data, never shell commands.
require "securerandom"
require "yaml"

package = ENV.fetch("PACKAGE")
prefix, product = {
  "flutter_debug_dock" => ["v", "Debug Dock"],
  "flutter_debug_dock_dio" => ["dio-v", "Debug Dock for Dio"],
  "flutter_debug_dock_bloc" => ["bloc-v", "Debug Dock for Bloc"],
  "flutter_debug_dock_riverpod" => ["riverpod-v", "Debug Dock for Riverpod"]
}.fetch(package)

directory = File.join("packages", package)
manifest = YAML.safe_load(File.read(File.join(directory, "pubspec.yaml")))
abort "Package name does not match #{directory}" unless manifest["name"] == package
version = manifest.fetch("version").to_s
abort "Expected a stable x.y.z version" unless /\A(?:0|[1-9]\d*)(?:\.(?:0|[1-9]\d*)){2}\z/.match?(version)

tag = "#{prefix}#{version}"
case ENV.fetch("GITHUB_EVENT_NAME")
when "push"
  abort "Expected refs/tags/#{tag}" unless ENV.fetch("GITHUB_REF") == "refs/tags/#{tag}"
when "workflow_dispatch"
  puts "Rehearsal only. The release tag for this version is #{tag}."
else
  abort "Unknown release event"
end

changelog = File.read(File.join(directory, "CHANGELOG.md"))
sections = changelog.split(/^##[ \t]+/, 3)
heading, body = sections.fetch(1, "").split("\n", 2)
abort "Add a non-empty ## #{version} section first in CHANGELOG.md" unless
  heading&.strip == version && !body.to_s.strip.empty?

title = "#{product} #{version}"
notes = "#{body.strip}\n\n[#{package} #{version}](https://pub.dev/packages/#{package}/versions/#{version})"
puts "#{title}\n#{notes}"
delimiter = SecureRandom.hex(20)
File.open(ENV.fetch("GITHUB_OUTPUT"), "a") do |file|
  file.puts "title=#{title}", "notes<<#{delimiter}", notes, delimiter
end
