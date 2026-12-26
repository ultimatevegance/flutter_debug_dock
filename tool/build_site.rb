# GitHub Pages serves docs/ directly. Check in both languages and the sitemap.
require "erb"
require "fileutils"
require "json"

abort "Usage: ruby tool/build_site.rb [--check]" unless ARGV.empty? || ARGV == ["--check"]

SITE_URL = "https://ultimatevegance.github.io/flutter_debug_dock/"

Page = Struct.new(:lang, :path, :title, :description) do
  include ERB::Util

  def url
    SITE_URL + path
  end

  def t(english, chinese)
    h(lang == "en" ? english : chinese)
  end

  def render(template)
    template.result(binding)
  end
end

pages = [
  Page.new("en", "",
    "Debug Dock – Flutter Debug Panel and Network Inspector",
    "Inspect HTTP requests, search logs and measure widgets in your Flutter app. Add adapters to inspect Dio responses and compare Bloc, Cubit and Riverpod states."),
  Page.new("zh-Hans", "zh/",
    "Debug Dock – Flutter 应用内调试面板与网络请求检查器",
    "在 Flutter 应用内查看 HTTP 请求、搜索日志、测量组件间距。通过 Debug Dock 的扩展包检查 Dio 响应，对比 Bloc、Cubit 和 Riverpod 的状态变化。")
]

def output(name, content)
  file = File.expand_path("../docs/#{name}", __dir__)
  return if File.file?(file) && File.read(file, encoding: "UTF-8") == content

  abort "docs/#{name} is out of date. Run ruby tool/build_site.rb." if ARGV == ["--check"]
  FileUtils.mkdir_p(File.dirname(file))
  File.write(file, content, encoding: "UTF-8")
  puts "Updated docs/#{name}"
end

source = File.read(File.join(__dir__, "site.html.erb"), encoding: "UTF-8")
template = ERB.new(source, trim_mode: "-")
pages.each { |page| output("#{page.path}index.html", page.render(template)) }
output("sitemap.xml", <<~XML)
  <?xml version="1.0" encoding="UTF-8"?>
  <urlset xmlns="http://www.sitemaps.org/schemas/sitemap/0.9">
  #{pages.map { |page| "  <url><loc>#{page.url}</loc></url>" }.join("\n")}
  </urlset>
XML
