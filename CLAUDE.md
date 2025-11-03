# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

DeflateRuby is a Ruby gem that provides bindings to libdeflate, a heavily optimized library for DEFLATE, gzip, and zlib compression/decompression. The gem bundles the complete libdeflate source code and compiles it as a native C extension.

## Architecture

### Core Components

1. **C Extension** (`ext/deflate_ruby/deflate_ruby.c`)
   - Wraps all libdeflate APIs using Ruby's C API
   - Implements `DeflateRuby::Compressor` and `DeflateRuby::Decompressor` classes
   - Provides module-level `crc32` and `adler32` functions
   - Uses Ruby's TypedData API for memory-safe object wrapping

2. **Bundled libdeflate Source** (`ext/deflate_ruby/libdeflate/`)
   - Complete libdeflate source code (from https://github.com/ebiggers/libdeflate)
   - Architecture-specific optimizations in subdirectories: `arm/`, `x86/`, `riscv/`
   - Build system selects appropriate CPU-specific code at compile time

3. **Build Configuration** (`ext/deflate_ruby/extconf.rb`)
   - Detects CPU architecture via `RbConfig::CONFIG['host_cpu']`
   - Includes only relevant architecture-specific C files to avoid symbol conflicts
   - Each architecture subdirectory has its own `cpu_features.c` - only one is compiled
   - Adds optimization flags (-O3) and sets up include paths

### API Design

The gem provides a Ruby-friendly API that mirrors libdeflate's functionality:

- **Compressor**: Stateful object for compression operations
  - `deflate_compress(data)` - Raw DEFLATE compression
  - `zlib_compress(data)` - Zlib format (with header/trailer)
  - `gzip_compress(data)` - Gzip format (with header/trailer)
  - `*_compress_bound(size)` - Calculates worst-case output size

- **Decompressor**: Stateful object for decompression operations
  - `deflate_decompress(data, output_size)` - Raw DEFLATE decompression
  - `zlib_decompress(data, output_size)` - Zlib format
  - `gzip_decompress(data, output_size)` - Gzip format
  - Requires output size parameter (libdeflate design constraint)

- **Module Functions**: Stateless checksum operations
  - `DeflateRuby.crc32(data, initial=0)` - CRC32 checksum
  - `DeflateRuby.adler32(data, initial=1)` - Adler32 checksum

## Development Workflow

### Building the Extension

```bash
# Generate Makefile and compile
cd ext/deflate_ruby
ruby extconf.rb
make

# Or use rake from root
rake compile
```

The compiled `.so` file is placed in `ext/deflate_ruby/` and should be copied to `lib/deflate_ruby/` for testing.

### Running Tests

```bash
# Run all tests
rake test

# Run specific test file
ruby -I./lib:./test test/test_deflate_ruby.rb
```

Tests use Minitest and cover:
- Compression/decompression round-trips for all formats
- Different compression levels (0-12)
- Edge cases (empty data, large data, binary data)
- Checksum functions with incremental updates
- Error handling for invalid compressed data

### Building the Gem

```bash
# Build gem package
rake build

# Install locally for testing
rake install
```

### Clean Build

```bash
# Clean compiled files
rake clobber
```

## Important Implementation Details

### Memory Management
- Compressor and decompressor objects use Ruby's TypedData with custom free functions
- `libdeflate_free_compressor/decompressor` called automatically during GC
- Explicit `close()` methods provided for manual resource management
- NULL checks prevent double-free issues

### Architecture-Specific Compilation
The `extconf.rb` script selects CPU-specific source files to avoid duplicate symbol errors:
- x86/x86_64: Includes `x86/cpu_features.c` and SSE optimizations
- ARM/AArch64: Includes `arm/cpu_features.c` and NEON optimizations
- RISC-V: Includes only base implementation
- Only ONE architecture's files are compiled per build

### Error Handling
- All libdeflate result codes are mapped to Ruby exceptions
- `DeflateRuby::CompressionError` - Compression failures
- `DeflateRuby::DecompressionError` - Decompression failures (bad data, size mismatch)
- Detailed error messages based on libdeflate result codes

## Testing Notes

- Tests verify compatibility with standard formats (can compress with DeflateRuby, decompress with Ruby Zlib and vice versa)
- Decompression requires knowing the original uncompressed size (libdeflate design)
- Compression level 0 = no compression (store only)
- Compression level 12 = maximum compression (slower)
- Default level 6 balances speed and compression ratio

## Publishing to RubyGems

The gemspec is already configured for publication:
- Homepage: https://github.com/jgreninger/deflate_ruby
- License: MIT (covers both gem and bundled libdeflate)
- Includes all libdeflate source in the gem package
- Extension builds automatically during `gem install`

To publish:
```bash
gem build deflate_ruby.gemspec
gem push deflate_ruby-0.1.0.gem
```
