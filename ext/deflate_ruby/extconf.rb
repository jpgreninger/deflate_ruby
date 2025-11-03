# frozen_string_literal: true

require "mkmf"
require "rbconfig"

# Makes all symbols private by default to avoid unintended conflict
# with other gems. To explicitly export symbols you can use RUBY_FUNC_EXPORTED
# selectively, or entirely remove this flag.
append_cflags("-fvisibility=hidden")

# Add libdeflate source directory and subdirectories to include path
$INCFLAGS << " -I$(srcdir)/libdeflate"
$INCFLAGS << " -I$(srcdir)/libdeflate/arm"
$INCFLAGS << " -I$(srcdir)/libdeflate/x86"
$INCFLAGS << " -I$(srcdir)/libdeflate/riscv"

# Detect CPU architecture
arch = RbConfig::CONFIG['host_cpu']

# Get base libdeflate C files (not in subdirectories)
libdeflate_sources = Dir.glob("#{__dir__}/libdeflate/*.c")

# Add architecture-specific files
if arch =~ /arm|aarch64/
  libdeflate_sources += Dir.glob("#{__dir__}/libdeflate/arm/*.c")
elsif arch =~ /x86_64|i686|i386/
  libdeflate_sources += Dir.glob("#{__dir__}/libdeflate/x86/*.c")
elsif arch =~ /riscv/
  libdeflate_sources += Dir.glob("#{__dir__}/libdeflate/riscv/*.c")
end

# Build source file list for mkmf
$srcs = ["deflate_ruby.c"] + libdeflate_sources.map { |f| File.basename(f) }

# Optimization flags for better performance
append_cflags("-O3")

# Platform-specific optimizations
if arch =~ /x86_64|i686|i386/
  # Enable SSE2 on x86 (generally available on x86_64)
  have_func("__builtin_cpu_supports")
end

create_makefile("deflate_ruby/deflate_ruby")
