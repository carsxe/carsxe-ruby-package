# frozen_string_literal: true

require "net/http"
require "uri"
require "json"
require_relative "types"

module Carsxe
  class CarsXE
    include Types

    def initialize(api_key:)
      @api_key = api_key
    end

    attr_reader :api_key

    # Ruby 3.2 puts this text in NoMethodError messages. The default one shows the API key.
    def inspect
      "#<#{self.class}>"
    end

    def api_base_url
      "https://api.carsxe.com"
    end

    # Public API methods (mirror the python template)
    def specs(params = {})
      # The API parameter is `deepdata`. Keep accepting `deepData`, which older versions listed.
      params = params.transform_keys(&:to_s)
      legacy_deepdata = params.delete("deepData")
      params["deepdata"] = legacy_deepdata if params["deepdata"].nil?
      get("specs", params, Types::SPECS_INPUT)
    end

    def int_vin_decoder(params = {})
      get("v1/international-vin-decoder", params, Types::VIN_INPUT)
    end

    def recalls(params = {})
      get("v1/recalls", params, Types::VIN_INPUT)
    end

    def plate_decoder(params = {})
      # default country to US if not provided (matches Python template)
      params = params.dup
      params["country"] = "US" if params["country"].nil? || params["country"] == ""
      get("v2/platedecoder", params, Types::PLATE_DECODER_PARAMS)
    end

    def images(params = {})
      get("images", params, Types::IMAGE_INPUT)
    end

    def market_value(params = {})
      get("v2/marketvalue", params, Types::MARKET_VALUE_INPUT)
    end

    # Legacy v1 endpoint. Use market_value (v2) for new code.
    def market_value_v1(params = {})
      get("marketvalue", params, Types::MARKET_VALUE_V1_INPUT)
    end

    def history(params = {})
      get("history", params, Types::VIN_INPUT)
    end

    def plate_image_recognition(params = {})
      if params.size == 1
        first_key, first_value = params.first
        post_json("platerecognition", {first_key => first_value})
      else
        raise ArgumentError, "Expected exactly one parameter, but got #{params.size}"
      end
    end

    def vin_ocr(params = {})
      if params.size == 1
        first_key, first_value = params.first
        post_json("v1/vinocr", {first_key => first_value})
      else
        raise ArgumentError, "Expected exactly one parameter, but got #{params.size}"
      end
    end

    def year_make_model(params = {})
      get("v1/ymm", params, Types::YEAR_MAKE_MODEL_INPUT)
    end

    def obd_codes_decoder(params = {})
      get("obdcodesdecoder", params, Types::OBDCODESDECODER_INPUT)
    end

    def lien_and_theft(params = {})
      get("v1/lien-theft", params, Types::VIN_INPUT)
    end

    def recalls_ymm(params = {})
      get("v1/recalls-ymm", params, Types::RECALLS_YMM_INPUT)
    end

    def recalls_batch_submit(params = {})
      unless params["vins"] || params["csv"] || params["csvUrl"]
        raise ArgumentError, "Missing required parameter(s): vins, csv, or csvUrl"
      end

      payload = {}
      %w[vins csv csvUrl webhookUrl].each do |key|
        payload[key] = params[key] if params.key?(key) && !params[key].nil?
      end
      post_json("v1/recalls-batch/submit", payload)
    end

    def recalls_batch_status(params = {})
      get("v1/recalls-batch/status", params, Types::RECALLS_BATCH_INPUT)
    end

    def recalls_batch_results(params = {})
      get("v1/recalls-batch/results", params, Types::RECALLS_BATCH_INPUT)
    end

    def recalls_batch_download(params = {})
      get("v1/recalls-batch/download", params, Types::RECALLS_BATCH_INPUT)
    end

    def ymm_options(params = {})
      get("v1/ymm-options", params, Types::YMM_OPTIONS_INPUT)
    end

    def recalls_campaigns(params = {})
      get("v1/recalls-campaigns", params, Types::RECALLS_CAMPAIGNS_INPUT)
    end

    def recalls_campaigns_bulk(params = {})
      post("v1/recalls-campaigns/bulk", params, Types::RECALLS_CAMPAIGNS_BULK_INPUT)
    end

    def vehicle_dimensions(params = {})
      get("v1/vehicle/dimensions", params, Types::VEHICLE_DIMENSIONS_INPUT)
    end

    def vehicle_classify(params = {})
      post("v1/vehicle/classify", params, Types::VEHICLE_CLASSIFY_INPUT)
    end

    def vehicle_tco(params = {})
      get("v1/vehicle/tco", params, Types::VEHICLE_TCO_INPUT)
    end

    def collateral_score(params = {})
      post("v1/vehicle/collateral-score", params, Types::COLLATERAL_SCORE_INPUT)
    end

    def collateral_score_batch_submit(params = {})
      post("v1/vehicle/collateral-score/batch", params, Types::COLLATERAL_SCORE_BATCH_SUBMIT_INPUT)
    end

    def collateral_score_batch_status(params = {})
      get("v1/vehicle/collateral-score/batch", params, Types::COLLATERAL_SCORE_BATCH_INPUT)
    end

    def watchlist(params = {})
      get("v1/watchlist", params, Types::WATCHLIST_PAGE_INPUT)
    end

    def watchlist_register(params = {})
      post("v1/watchlist/register", params, Types::WATCHLIST_REGISTER_INPUT)
    end

    def watchlist_unregister(params = {})
      delete("v1/watchlist/unregister", params, Types::WATCHLIST_UNREGISTER_INPUT)
    end

    def watchlist_dashboard
      get("v1/watchlist/dashboard", {}, {})
    end

    def watchlist_test(params = {})
      post("v1/watchlist/test", params, Types::VIN_INPUT)
    end

    def watchlist_events(params = {})
      get("v1/watchlist/events", params, Types::WATCHLIST_PAGE_INPUT)
    end

    private

    # Determine required and optional keys from a param definition hash.
    # Also applies special plate/country logic:
    # - If country is 'PK' (Pakistan), both 'state' and 'district' are required.
    # - Otherwise ensure 'state' is required for plate decoder (mirrors Python behavior).
    def required_optional(param_def, params = nil)
      required = param_def.select { |_k, v| v == :required }.keys.map(&:to_s)
      optional = param_def.select { |_k, v| v == :optional }.keys.map(&:to_s)

      # Special case for plate decoder params
      if param_def.equal?(Types::PLATE_DECODER_PARAMS)
        country = if params && params["country"]
          params["country"].to_s.downcase
        else
          "us"
        end

        if country == "pk" || country == "pakistan"
          required |= ["state", "district"]
          optional -= ["state", "district"]
        else
          # ensure 'state' is required for non-PK
          required |= ["state"]
          optional -= ["state"]
        end
      end

      # If params is provided, check all required keys exist and are non-nil
      if params
        missing = required.reject { |k| params.key?(k) && !params[k].nil? }
        unless missing.empty?
          raise ArgumentError, "Missing required parameter(s): #{missing.join(", ")}"
        end
      end

      [required, optional]
    end

    # Validate params using the param_def, then drop unknown and nil params.
    def permitted_params(params, param_def)
      required, optional = required_optional(param_def, params)
      permitted = required + optional

      params.each_with_object({}) do |(k, v), result|
        key = k.to_s
        result[key] = v if permitted.include?(key) && !v.nil?
      end
    end

    # GET sends the params in the query string.
    def get(endpoint, params, param_def)
      perform_request(Net::HTTP::Get, endpoint, query: permitted_params(params, param_def))
    end

    # POST and DELETE send the params in a JSON body.
    def post(endpoint, params, param_def)
      post_json(endpoint, permitted_params(params, param_def))
    end

    def delete(endpoint, params, param_def)
      perform_request(Net::HTTP::Delete, endpoint, payload: permitted_params(params, param_def))
    end

    def post_json(endpoint, payload)
      perform_request(Net::HTTP::Post, endpoint, payload: payload)
    end

    # Low-level HTTP helper. The API key only goes into the encoded query string.
    def perform_request(request_class, endpoint, query: {}, payload: nil)
      uri = URI("#{api_base_url}/#{endpoint}")
      uri.query = URI.encode_www_form(query.merge("key" => api_key, "source" => "ruby"))

      request = request_class.new(uri)
      if payload
        request["Content-Type"] = "application/json"
        request.body = payload.to_json
      end

      response = Net::HTTP.start(uri.host, uri.port, use_ssl: uri.scheme == "https") do |http|
        http.request(request)
      end

      parse_response(response)
    rescue Net::HTTPBadResponse
      # The original message quotes the response, which can repeat the request URL.
      raise Net::HTTPBadResponse, "The server sent an invalid HTTP response", cause: nil
    end

    def parse_response(response)
      body = response.body.to_s
      JSON.parse(body)
    rescue JSON::ParserError
      body
    end
  end
end
