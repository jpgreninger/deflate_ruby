# frozen_string_literal: true

require_relative "lib/deflate_ruby/version"

Gem::Specification.new do |spec|
  spec.name = "deflate_ruby"
  spec.version = DeflateRuby::VERSION
  spec.authors = ["John Greninger"]
  spec.email = ["jgreninger@hotmail.com"]

  spec.summary = "Ruby bindings for libdeflate - fast DEFLATE, gzip, and zlib compression"
  spec.description = "DeflateRuby provides Ruby bindings for libdeflate, a heavily optimized library for DEFLATE, gzip, and zlib compression and decompression. Significantly faster than Ruby's built-in Zlib module."
  spec.homepage = "https://github.com/jgreninger/deflate_ruby"
  spec.license = "MIT"
  spec.required_ruby_version = ">= 3.2.0"

  spec.metadata["allowed_push_host"] = "https://rubygems.org"
  spec.metadata["homepage_uri"] = spec.homepage
  spec.metadata["source_code_uri"] = "https://github.com/jgreninger/deflate_ruby"

  # Specify which files should be added to the gem when it is released.
  # The `git ls-files -z` loads the files in the RubyGem that have been added into git.
  gemspec = File.basename(__FILE__)
  spec.files = IO.popen(%w[git ls-files -z], chdir: __dir__, err: IO::NULL) do |ls|
    ls.readlines("\x0", chomp: true).reject do |f|
      (f == gemspec) ||
        f.start_with?(*%w[bin/ Gemfile .gitignore])
    end
  end
  spec.bindir = "exe"
  spec.executables = spec.files.grep(%r{\Aexe/}) { |f| File.basename(f) }
  spec.require_paths = ["lib"]
  spec.extensions = ["ext/deflate_ruby/extconf.rb"]

  # Uncomment to register a new dependency of your gem
  # spec.add_dependency "example-gem", "~> 1.0"

  # For more information and examples about making a new gem, check out our
  # guide at: https://bundler.io/guides/creating_gem.html
end
