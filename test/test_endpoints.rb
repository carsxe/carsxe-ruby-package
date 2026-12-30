# frozen_string_literal: true

require "minitest/autorun"
require_relative "local_server"

# Check the request that each market value, vehicle, campaign and watchlist method sends, using a local HTTP server.
class EndpointsTest < Minitest::Test
  LOAN = {"vin" => "VIN", "mileage" => 42000, "zip" => "01234", "loan_term_months" => 48}.freeze
  WATCH = {
    "vins" => ["VIN"],
    "events" => ["recall_new", "value_shift"],
    "webhook_url" => "https://example.com/hook",
    "metadata" => {"fleet_id" => "f1"},
    "value_alert" => {"interval_days" => 7, "threshold_percent" => 8}
  }.freeze

  # method, HTTP method, path, params. GET sends the params in the query string, the others in a JSON body.
  CASES = [
    [:market_value, "GET", "/v2/marketvalue", {"vin" => "VIN", "state" => "CA"}],
    [:market_value_v1, "GET", "/marketvalue", {"vin" => "VIN"}],
    [:market_value_v1, "GET", "/marketvalue", {"vin" => "VIN", "format" => "json"}],
    # The API can answer with JSON when XML was requested. It ignores the case of format.
    [:market_value_v1, "GET", "/marketvalue", {"vin" => "VIN", "format" => "xml"}],
    [:market_value_v1, "GET", "/marketvalue", {"vin" => "VIN", "format" => "XML"}],
    [:recalls_campaigns, "GET", "/v1/recalls-campaigns", {"make" => "volkswagen", "code" => "37M2"}],
    [:recalls_campaigns_bulk, "POST", "/v1/recalls-campaigns/bulk", {"make" => "volkswagen", "codes" => ["37M2", "24TT"]}],
    [:vehicle_dimensions, "GET", "/v1/vehicle/dimensions", {"vin" => "VIN"}],
    [:vehicle_dimensions, "GET", "/v1/vehicle/dimensions", {"plate" => "7XER187", "state" => "CA"}],
    [:vehicle_dimensions, "GET", "/v1/vehicle/dimensions", {"year" => "2023", "make" => "Toyota", "model" => "Camry", "trim" => "LE"}],
    [:vehicle_classify, "POST", "/v1/vehicle/classify", {"upload_url" => "https://example.com/plate.jpg"}],
    [:vehicle_tco, "GET", "/v1/vehicle/tco", {"vin" => "VIN", "zip" => "01234", "annual_miles" => 0}],
    [:vehicle_tco, "GET", "/v1/vehicle/tco", {"vin" => "VIN", "zip" => "01234", "annual_miles" => 12000, "years" => 3}],
    [:collateral_score, "POST", "/v1/vehicle/collateral-score", LOAN],
    [:collateral_score_batch_submit, "POST", "/v1/vehicle/collateral-score/batch", {"vehicles" => [LOAN], "webhook_url" => "https://example.com/hook"}],
    [:collateral_score_batch_status, "GET", "/v1/vehicle/collateral-score/batch", {"batch_id" => "b1"}],
    [:watchlist, "GET", "/v1/watchlist", {"limit" => 25, "cursor" => "c1"}],
    [:watchlist_register, "POST", "/v1/watchlist/register", WATCH],
    [:watchlist_unregister, "DELETE", "/v1/watchlist/unregister", {"vins" => ["VIN"]}],
    [:watchlist_test, "POST", "/v1/watchlist/test", {"vin" => "VIN"}],
    [:watchlist_events, "GET", "/v1/watchlist/events", {"limit" => 25, "cursor" => "c1"}]
  ].freeze

  REQUIRED = {
    market_value_v1: %w[vin],
    recalls_campaigns: %w[make code],
    recalls_campaigns_bulk: %w[make codes],
    vehicle_classify: %w[upload_url],
    vehicle_tco: %w[vin zip annual_miles],
    collateral_score: %w[vin mileage zip],
    collateral_score_batch_submit: %w[vehicles],
    collateral_score_batch_status: %w[batch_id],
    watchlist_register: %w[vins events webhook_url],
    watchlist_unregister: %w[vins],
    watchlist_test: %w[vin]
  }.freeze

  def setup
    @server = LocalServer.new(LocalServer.response("200 OK", '{"success":true}'))
    @client = @server.client("test-key")
  end

  def teardown
    @server.close
  end

  def assert_sent(method, args, http_method, path, params)
    @server.requests.clear
    assert_equal({"success" => true}, @client.public_send(method, *args))

    auth = {"key" => "test-key", "source" => "ruby"}
    get = http_method == "GET"
    assert_equal 1, @server.requests.size
    request = @server.requests.first
    assert_equal [http_method, path], [request.http_method, request.path]
    assert_equal (get ? params.transform_values(&:to_s).merge(auth) : auth).sort, request.query.sort
    if get
      assert_nil request.body
    else
      assert_equal params, request.body
      assert_equal "application/json", request.content_type
    end
  end

  CASES.each_with_index do |(method, http_method, path, params), i|
    define_method(:"test_#{method}_request_#{i}") do
      # Unknown and nil params are left out, as in the older methods. Frozen: the caller's params must not change.
      given = {**params, "unknown" => "1", "webhook_url" => params["webhook_url"]}.freeze
      assert_sent(method, [given], http_method, path, params)
    end
  end

  {
    watchlist: "/v1/watchlist",
    watchlist_dashboard: "/v1/watchlist/dashboard",
    watchlist_events: "/v1/watchlist/events"
  }.each do |method, path|
    define_method(:"test_#{method}_without_params") do
      assert_sent(method, [], "GET", path, {})
    end
  end

  def test_market_value_v1_returns_xml_as_text
    # The API sends XML as text/html.
    server = LocalServer.new(LocalServer.response("200 OK", "<vin>VIN</vin>", "Content-Type" => "text/html"))
    %w[xml XML].each do |format|
      result = server.client("test-key").market_value_v1("vin" => "VIN", "format" => format)
      assert_equal "<vin>VIN</vin>", result
    end
  ensure
    server&.close
  end

  def test_missing_required_params
    params = CASES.to_h { |method, _, _, given| [method, given] }
    REQUIRED.each do |method, names|
      names.each do |name|
        error = assert_raises(ArgumentError) { @client.public_send(method, params[method].except(name)) }
        assert_equal "Missing required parameter(s): #{name}", error.message
      end
    end
    assert_empty @server.requests
  end

  # These sent a hand-built URL before.
  def test_older_post_methods
    {
      plate_image_recognition: ["/platerecognition", {"upload_url" => "https://example.com/plate.jpg"}],
      vin_ocr: ["/v1/vinocr", {"upload_url" => "https://example.com/vin.jpg"}],
      recalls_batch_submit: ["/v1/recalls-batch/submit", {"vins" => ["VIN"], "webhookUrl" => "https://example.com/hook"}]
    }.each do |method, (path, params)|
      assert_sent(method, [params], "POST", path, params)
    end
  end
end
