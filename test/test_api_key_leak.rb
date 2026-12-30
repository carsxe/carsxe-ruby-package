# frozen_string_literal: true

require "minitest/autorun"
require_relative "local_server"

# The API key and the request URL must not be in any error, and the key must be encoded in URLs.
class ApiKeyLeakTest < Minitest::Test
  # Has characters that change the URL, or make it invalid, when they are not encoded.
  KEY = "secret key+/?&=#%41é"
  # The URL holds the encoded key, so look for the part that is the same in both.
  MARKER = "secret"

  # One for each HTTP method, and each older method that built its own URL.
  CALLS = {
    specs: {"vin" => "VIN"},
    market_value_v1: {"vin" => "VIN"},
    plate_image_recognition: {"upload_url" => "https://example.com/plate.jpg"},
    vin_ocr: {"upload_url" => "https://example.com/vin.jpg"},
    recalls_batch_submit: {"vins" => ["VIN"]},
    vehicle_classify: {"upload_url" => "https://example.com/plate.jpg"},
    watchlist_unregister: {"vins" => ["VIN"]}
  }.freeze

  def with_server(response)
    server = LocalServer.new(response)
    yield server
  ensure
    server&.close
  end

  def refute_leak(error, base_url)
    while error
      [error.message, error.inspect, error.full_message(highlight: false)].each do |text|
        refute_includes text, MARKER
        refute_includes text, "#{base_url}/"
        refute_includes text, "source=ruby"
      end
      error = error.cause
    end
  end

  # HTTP errors are returned, not raised. Nothing may be printed either.
  def assert_returned(expected, response)
    with_server(response) do |server|
      CALLS.each do |method, params|
        assert_silent { assert_equal expected, server.client(KEY).public_send(method, params), method }
      end
      assert_equal CALLS.size, server.requests.size, "redirects must not be followed"
    end
  end

  def test_key_is_encoded_in_every_url
    with_server(LocalServer.response("200 OK", "{}")) do |server|
      CALLS.each do |method, params|
        server.requests.clear
        server.client(KEY).public_send(method, params)
        query = server.requests.first.query
        assert_includes query, ["key", KEY], method
        assert_includes query, ["source", "ruby"], method
      end
    end
  end

  def test_network_failure
    with_server("") do |server|
      client = server.client(KEY)
      server.close
      CALLS.each do |method, params|
        error = assert_raises(Errno::ECONNREFUSED) { client.public_send(method, params) }
        refute_leak(error, server.url)
      end
    ensure
      # Already closed above.
      server.define_singleton_method(:close) {}
    end
  end

  def test_connection_closed_without_a_response
    with_server("") do |server|
      CALLS.each do |method, params|
        error = assert_raises(EOFError) { server.client(KEY).public_send(method, params) }
        refute_leak(error, server.url)
      end
    end
  end

  def test_unauthorized
    assert_returned({"error" => "Unauthorized"}, LocalServer.response("401 Unauthorized", '{"error":"Unauthorized"}'))
  end

  def test_invalid_json_body
    assert_returned("<html>Bad gateway</html>", LocalServer.response("502 Bad Gateway", "<html>Bad gateway</html>"))
  end

  def test_redirect_with_the_key_in_its_location
    location = "https://example.com/#{URI.encode_www_form_component(KEY)}?#{URI.encode_www_form("key" => KEY)}"
    assert_returned("Moved", LocalServer.response("302 Found", "Moved", "Location" => location))
  end

  def test_invalid_http_response_that_repeats_the_url
    with_server("Cannot read /specs?key=secret&source=ruby\r\n\r\n") do |server|
      CALLS.each do |method, params|
        error = assert_raises(Net::HTTPBadResponse) { server.client(KEY).public_send(method, params) }
        assert_equal "The server sent an invalid HTTP response", error.message
        refute_leak(error, server.url)
      end
    end
  end

  # Ruby 3.2 puts the result of inspect in NoMethodError messages.
  def test_inspect_and_missing_method
    client = Carsxe::CarsXE.new(api_key: MARKER)
    assert_equal "#<Carsxe::CarsXE>", client.inspect
    refute_leak(assert_raises(NoMethodError) { client.unknown }, client.api_base_url)
  end
end
