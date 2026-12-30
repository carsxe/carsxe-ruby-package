# frozen_string_literal: true

#
# Parameter "schemas" used by the client to determine required vs optional keys.
# Values are :required or :optional (simple representation, enough for validation here).

module Carsxe
  module Types
    VIN_INPUT = {
      "vin" => :required
    }.freeze

    MARKET_VALUE_INPUT = {
      "vin" => :required,
      "state" => :optional,
      "mileage" => :optional,
      "condition" => :optional
    }.freeze

    # Legacy v1 endpoint
    MARKET_VALUE_V1_INPUT = {
      "vin" => :required,
      "format" => :optional
    }.freeze

    PLATE_DECODER_PARAMS = {
      "plate" => :required,
      "country" => :optional, # country is allowed but not strictly required by default
      "state" => :optional,
      "district" => :optional
    }.freeze

    IMAGE_INPUT = {
      "make" => :required,
      "model" => :required,
      "year" => :optional,
      "trim" => :optional,
      "color" => :optional,
      "transparent" => :optional,
      "angle" => :optional,
      "photoType" => :optional,
      "size" => :optional,
      "license" => :optional
    }.freeze

    OBDCODESDECODER_INPUT = {
      "code" => :required
    }.freeze

    PLATE_IMAGE_RECOGNITION_INPUT = {
      "upload_url" => :required
    }.freeze

    VIN_OCR_INPUT = {
      "upload_url" => :required
    }.freeze

    YEAR_MAKE_MODEL_INPUT = {
      "year" => :required,
      "make" => :required,
      "model" => :required,
      "trim" => :optional
    }.freeze

    SPECS_INPUT = {
      "vin" => :required,
      "deepdata" => :optional,
      "disableIntVINDecoding" => :optional
    }.freeze

    RECALLS_YMM_INPUT = {
      "year" => :required,
      "make" => :required,
      "model" => :required
    }.freeze

    RECALLS_BATCH_INPUT = {
      "batchId" => :required
    }.freeze

    YMM_OPTIONS_INPUT = {
      "dimension" => :optional,
      "year" => :optional,
      "make" => :optional,
      "model" => :optional,
      "trim" => :optional
    }.freeze

    RECALLS_CAMPAIGNS_INPUT = {
      "make" => :required,
      "code" => :required
    }.freeze

    # 1 to 100 codes for one make
    RECALLS_CAMPAIGNS_BULK_INPUT = {
      "make" => :required,
      "codes" => :required
    }.freeze

    # Exactly one of: vin; plate + state (US); or year + make + model + trim
    VEHICLE_DIMENSIONS_INPUT = {
      "vin" => :optional,
      "plate" => :optional,
      "state" => :optional,
      "year" => :optional,
      "make" => :optional,
      "model" => :optional,
      "trim" => :optional
    }.freeze

    # Public URL of an image that shows one US plate
    VEHICLE_CLASSIFY_INPUT = {
      "upload_url" => :required
    }.freeze

    VEHICLE_TCO_INPUT = {
      "vin" => :required,
      "zip" => :required,
      "annual_miles" => :required,
      "years" => :optional
    }.freeze

    COLLATERAL_SCORE_INPUT = {
      "vin" => :required,
      "mileage" => :required,
      "zip" => :required,
      "loan_term_months" => :optional
    }.freeze

    # 1 to 500 vehicles, each with the COLLATERAL_SCORE_INPUT keys
    COLLATERAL_SCORE_BATCH_SUBMIT_INPUT = {
      "vehicles" => :required,
      "webhook_url" => :optional
    }.freeze

    COLLATERAL_SCORE_BATCH_INPUT = {
      "batch_id" => :required
    }.freeze

    # 1 to 25 VINs. value_alert needs the value_shift event
    WATCHLIST_REGISTER_INPUT = {
      "vins" => :required,
      "events" => :required,
      "webhook_url" => :required,
      "metadata" => :optional,
      "value_alert" => :optional
    }.freeze

    # 1 to 25 VINs
    WATCHLIST_UNREGISTER_INPUT = {
      "vins" => :required
    }.freeze

    WATCHLIST_PAGE_INPUT = {
      "limit" => :optional,
      "cursor" => :optional
    }.freeze
  end
end
