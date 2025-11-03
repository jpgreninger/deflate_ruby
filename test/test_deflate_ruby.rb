# frozen_string_literal: true

require "test_helper"

class TestDeflateRuby < Minitest::Test
  def test_that_it_has_a_version_number
    refute_nil ::DeflateRuby::VERSION
  end

  def test_compressor_creation
    compressor = DeflateRuby::Compressor.new
    refute_nil compressor
    compressor.close
  end

  def test_compressor_with_level
    compressor = DeflateRuby::Compressor.new(level: 6)
    refute_nil compressor
    compressor.close
  end

  def test_decompressor_creation
    decompressor = DeflateRuby::Decompressor.new
    refute_nil decompressor
    decompressor.close
  end

  def test_deflate_compress_and_decompress
    data = "Hello, World! " * 100

    compressor = DeflateRuby::Compressor.new
    compressed = compressor.deflate_compress(data)
    compressor.close

    assert compressed.bytesize < data.bytesize

    decompressor = DeflateRuby::Decompressor.new
    decompressed = decompressor.deflate_decompress(compressed, data.bytesize)
    decompressor.close

    assert_equal data, decompressed
  end

  def test_zlib_compress_and_decompress
    data = "Testing zlib format" * 50

    compressor = DeflateRuby::Compressor.new
    compressed = compressor.zlib_compress(data)
    compressor.close

    assert compressed.bytesize < data.bytesize

    decompressor = DeflateRuby::Decompressor.new
    decompressed = decompressor.zlib_decompress(compressed, data.bytesize)
    decompressor.close

    assert_equal data, decompressed
  end

  def test_gzip_compress_and_decompress
    data = "Testing gzip format" * 50

    compressor = DeflateRuby::Compressor.new
    compressed = compressor.gzip_compress(data)
    compressor.close

    assert compressed.bytesize < data.bytesize

    decompressor = DeflateRuby::Decompressor.new
    decompressed = decompressor.gzip_decompress(compressed, data.bytesize)
    decompressor.close

    assert_equal data, decompressed
  end

  def test_deflate_compress_bound
    data = "Test data" * 10
    compressor = DeflateRuby::Compressor.new
    bound = compressor.deflate_compress_bound(data.bytesize)
    compressor.close

    assert bound > 0
    assert bound >= data.bytesize
  end

  def test_zlib_compress_bound
    data = "Test data" * 10
    compressor = DeflateRuby::Compressor.new
    bound = compressor.zlib_compress_bound(data.bytesize)
    compressor.close

    assert bound > 0
    assert bound >= data.bytesize
  end

  def test_gzip_compress_bound
    data = "Test data" * 10
    compressor = DeflateRuby::Compressor.new
    bound = compressor.gzip_compress_bound(data.bytesize)
    compressor.close

    assert bound > 0
    assert bound >= data.bytesize
  end

  def test_crc32
    data = "Hello, World!"
    crc = DeflateRuby.crc32(data)
    assert crc.is_a?(Integer)
    assert crc > 0
  end

  def test_crc32_with_initial_value
    data = "Hello, World!"
    crc1 = DeflateRuby.crc32("Hello, ")
    crc2 = DeflateRuby.crc32("World!", crc1)
    crc_full = DeflateRuby.crc32(data)
    assert_equal crc_full, crc2
  end

  def test_adler32
    data = "Hello, World!"
    adler = DeflateRuby.adler32(data)
    assert adler.is_a?(Integer)
    assert adler > 0
  end

  def test_adler32_with_initial_value
    data = "Hello, World!"
    adler1 = DeflateRuby.adler32("Hello, ")
    adler2 = DeflateRuby.adler32("World!", adler1)
    adler_full = DeflateRuby.adler32(data)
    assert_equal adler_full, adler2
  end

  def test_compression_levels
    data = "Test compression levels" * 100

    [0, 1, 6, 9, 12].each do |level|
      compressor = DeflateRuby::Compressor.new(level: level)
      compressed = compressor.deflate_compress(data)
      compressor.close

      assert compressed.bytesize > 0

      decompressor = DeflateRuby::Decompressor.new
      decompressed = decompressor.deflate_decompress(compressed, data.bytesize)
      decompressor.close

      assert_equal data, decompressed
    end
  end

  def test_empty_data
    data = ""

    compressor = DeflateRuby::Compressor.new
    compressed = compressor.deflate_compress(data)
    compressor.close

    decompressor = DeflateRuby::Decompressor.new
    decompressed = decompressor.deflate_decompress(compressed, 0)
    decompressor.close

    assert_equal data, decompressed
  end

  def test_large_data
    data = "A" * 1_000_000

    compressor = DeflateRuby::Compressor.new
    compressed = compressor.deflate_compress(data)
    compressor.close

    # Should compress very well for repeated data
    assert compressed.bytesize < data.bytesize / 10

    decompressor = DeflateRuby::Decompressor.new
    decompressed = decompressor.deflate_decompress(compressed, data.bytesize)
    decompressor.close

    assert_equal data, decompressed
  end

  def test_binary_data
    # Test with random binary data
    data = Array.new(1000) { rand(256) }.pack("C*")

    compressor = DeflateRuby::Compressor.new
    compressed = compressor.zlib_compress(data)
    compressor.close

    decompressor = DeflateRuby::Decompressor.new
    decompressed = decompressor.zlib_decompress(compressed, data.bytesize)
    decompressor.close

    assert_equal data, decompressed
  end

  def test_decompress_invalid_data
    decompressor = DeflateRuby::Decompressor.new

    assert_raises(DeflateRuby::DecompressionError) do
      decompressor.deflate_decompress("not compressed data", 100)
    end

    decompressor.close
  end

  def test_auto_close_compressor
    compressor = DeflateRuby::Compressor.new
    compressor.deflate_compress("test")
    # Should auto-close when garbage collected
  end

  def test_auto_close_decompressor
    decompressor = DeflateRuby::Decompressor.new
    # Should auto-close when garbage collected
  end
end
