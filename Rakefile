# frozen_string_literal: true

require "bundler/gem_tasks"
require "rake/extensiontask"
require "rake/testtask"

task build: :compile

GEMSPEC = Gem::Specification.load("deflate_ruby.gemspec")

Rake::ExtensionTask.new("deflate_ruby", GEMSPEC) do |ext|
  ext.lib_dir = "lib/deflate_ruby"
end

Rake::TestTask.new(:test) do |t|
  t.libs << "test"
  t.libs << "lib"
  t.test_files = FileList["test/**/test_*.rb"]
end

task test: :compile

task default: %i[clobber compile test]
