## [Unreleased]

- Add `market_value_v1` for the legacy v1 market value endpoint. Use `market_value` (v2) for new code
- Fix `specs` dropping the `deepdata` parameter. `deepData` still works and is sent as `deepdata`
- Add 14 methods: `recalls_campaigns`, `recalls_campaigns_bulk`, `vehicle_dimensions`, `vehicle_classify`, `vehicle_tco`, `collateral_score`, `collateral_score_batch_submit`, `collateral_score_batch_status`, `watchlist`, `watchlist_register`, `watchlist_unregister`, `watchlist_dashboard`, `watchlist_test`, and `watchlist_events`
- Fix `plate_image_recognition`, `vin_ocr`, and `recalls_batch_submit` not encoding the API key in the URL. A key with a character that URLs do not allow raised an error that showed the key
- Keep the API key out of `inspect` and of errors about invalid HTTP responses

## [2.0.0] - 2026-12-23

- **Breaking:** Remove the ownership API methods: `ownership_vin`, `ownership_person`, `ownership_address`, and `ownership_zip`

## [1.3.0] - 2026-09-09

- Add `recalls_ymm`, `ymm_options`, ownership lookups, and recalls-batch methods

## [1.0.0] - 2025-09-10

- Initial release
