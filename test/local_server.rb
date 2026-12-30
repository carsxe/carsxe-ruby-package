# frozen_string_literal: true

require "json"
require "socket"
require "uri"
require "carsxe"

# A local HTTP server that records each request and always sends the same response.
class LocalServer
  Request = Struct.new(:http_method, :path, :query, :content_type, :body)

  attr_reader :requests, :url

  def initialize(response)
    @requests = []
    @server = TCPServer.new("127.0.0.1", 0)
    @url = "http://127.0.0.1:#{@server.addr[1]}"
    @thread = Thread.new do
      loop do
        socket = @server.accept
        @requests << read_request(socket)
        socket.write response
        socket.close
      end
    end
  end

  def self.response(status, body, headers = {})
    headers = {"Content-Length" => body.bytesize, "Connection" => "close", **headers}
    "HTTP/1.1 #{status}\r\n#{headers.map { |name, value| "#{name}: #{value}\r\n" }.join}\r\n#{body}"
  end

  def client(api_key)
    base_url = url
    Carsxe::CarsXE.new(api_key: api_key).tap do |client|
      client.define_singleton_method(:api_base_url) { base_url }
    end
  end

  def close
    @thread.kill
    @thread.join
    @server.close
  end

  private

  def read_request(socket)
    http_method, target = socket.gets.split
    headers = {}
    while (line = socket.gets.strip) != ""
      name, value = line.split(": ", 2)
      headers[name.downcase] = value
    end
    text = socket.read(headers["content-length"].to_i)
    uri = URI(target)
    body = JSON.parse(text) unless text.empty?
    Request.new(http_method, uri.path, URI.decode_www_form(uri.query), headers["content-type"], body)
  end
end
