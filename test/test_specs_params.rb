# frozen_string_literal: true

require "minitest/autorun"
require "socket"
require "uri"
require "carsxe"

# Check the query string the client sends, using a local HTTP server.
class SpecsParamsTest < Minitest::Test
  def sent_query(params)
    server = TCPServer.new("127.0.0.1", 0)
    request = Thread.new do
      socket = server.accept
      line = socket.gets
      nil until socket.gets.strip.empty?
      socket.write "HTTP/1.1 200 OK\r\nContent-Length: 2\r\nConnection: close\r\n\r\n{}"
      socket.close
      line
    end

    client = Carsxe::CarsXE.new(api_key: "test-key")
    client.define_singleton_method(:api_base_url) { "http://127.0.0.1:#{server.addr[1]}" }
    client.specs(params)

    uri = URI(request.value.split[1])
    assert_equal "/specs", uri.path
    query = URI.decode_www_form(uri.query).to_h
    assert_equal "test-key", query.delete("key")
    assert_equal "ruby", query.delete("source")
    query
  ensure
    server&.close
  end

  def test_specs_sends_deepdata
    [
      [{"deepdata" => "1"}, "1"],
      [{"deepData" => "1"}, "1"],
      [{"deepdata" => true}, "true"],
      [{"deepData" => true}, "true"],
      [{deepdata: "1"}, "1"],
      [{deepData: "1"}, "1"],
      # `deepdata` wins when both are set.
      [{"deepdata" => "1", "deepData" => "0"}, "1"],
      [{"deepdata" => false, "deepData" => true}, "false"],
      [{"deepdata" => nil, "deepData" => "1"}, "1"]
    ].each do |params, expected|
      input = {"vin" => "VIN", **params}.freeze
      assert_equal({"vin" => "VIN", "deepdata" => expected}, sent_query(input), params.inspect)
    end
  end

  def test_specs_without_deepdata
    assert_equal({"vin" => "VIN"}, sent_query({"vin" => "VIN"}))
  end
end
