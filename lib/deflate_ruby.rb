# frozen_string_literal: true

require_relative "deflate_ruby/version"
require_relative "deflate_ruby/deflate_ruby"

module DeflateRuby
  # Base error class for all DeflateRuby errors
  class Error < StandardError; end
end
