# 🚗 CarsXE API (Ruby Gem)

[![Gem Version](https://img.shields.io/gem/v/carsxe.svg)](https://rubygems.org/gems/carsxe)

**CarsXE** is a powerful and developer-friendly API that gives you instant access to a wide range of vehicle data. From VIN decoding and market value estimation to vehicle history, images, OBD code explanations, and plate recognition, CarsXE provides everything you need to build automotive applications at scale.

🌐 **Website:** [https://carsxe.com](https://carsxe.com)  
📄 **Docs:** [https://docs.carsxe.com](https://docs.carsxe.com)

### Products

- [Vehicle History](https://carsxe.com/vehicle-history)
- [Vehicle Plate Decoder](https://carsxe.com/vehicle-plate-decoder)
- [Vehicle Specifications](https://carsxe.com/vehicle-specifications)
- [International VIN Decoder](https://carsxe.com/international-vin-decoder)
- [Vehicle Images](https://carsxe.com/vehicle-images)
- [Vehicle Recalls](https://carsxe.com/vehicle-recalls)
- [Vehicle Market Value](https://carsxe.com/vehicle-market-value)

To get started with the CarsXE API, follow these steps:

1. **Sign up for a CarsXE account:**
   - [Register here](https://api.carsxe.com/register)
   - Add a [payment method](https://api.carsxe.com/dashboard/billing#payment-methods) to activate your subscription and get your API key.

2. **Install the CarsXE Ruby gem:**

   Run this command in your terminal:

   ```bash
   gem install carsxe
   ```

   Or add it to your Gemfile:

   ```ruby
   gem 'carsxe'
   ```

   Then run `bundle install`.

3. **Require the CarsXE API in your code:**

   ```ruby
   require 'carsxe'
   ```

4. **Initialize the API with your API key:**

   ```ruby
   API_KEY = 'YOUR_API_KEY'
   carsxe = Carsxe::CarsXE.new(api_key: API_KEY)
   ```

5. **Use the various endpoint methods provided by the API to access the data you need.**

## Usage

```ruby
vin = 'WBAFR7C57CC811956'

begin
  vehicle = carsxe.specs('vin' => vin)
  puts vehicle['input']['vin']
rescue StandardError => error
  puts "Error: #{error.message}"
end
```

---

## 📚 Endpoints

The CarsXE API provides the following endpoint methods:

### `specs` – Decode VIN & get full vehicle specifications ([Vehicle Specifications](https://carsxe.com/vehicle-specifications))

**Required:**

- `vin`

**Optional:**

- `deepdata`
- `disableIntVINDecoding`

**Example:**

```ruby
vehicle = carsxe.specs('vin' => 'WBAFR7C57CC811956')
```

---

### `int_vin_decoder` – Decode VIN with worldwide support ([International VIN Decoder](https://carsxe.com/international-vin-decoder))

**Required:**

- `vin`

**Optional:**

- None

**Example:**

```ruby
intvin = carsxe.int_vin_decoder('vin' => 'WF0MXXGBWM8R43240')
```

---

### `plate_decoder` – Decode license plate info (plate, country) ([Vehicle Plate Decoder](https://carsxe.com/vehicle-plate-decoder))

**Required:**

- `plate`
- `country` (always required except for US, where it is optional and defaults to 'US')

**Optional:**

- `state` (required for some countries, e.g. US, AU, CA)
- `district` (required for Pakistan)

> **Note:**
>
> - The `state` parameter is required only when applicable (for
>   specific countries such as US, AU, CA, etc.).
> - For Pakistan (`country='pk'`), both `state` and `district`
>   are required.

**Example:**

```ruby
decoded_plate = carsxe.plate_decoder('plate' => '7XER187', 'state' => 'CA', 'country' => 'US')
```

---

### `market_value` – Estimate vehicle market value based on VIN ([Vehicle Market Value](https://carsxe.com/vehicle-market-value))

**Required:**

- `vin`

**Optional:**

- `state`
- `mileage`
- `condition`

**Example:**

```ruby
marketvalue = carsxe.market_value('vin' => 'WBAFR7C57CC811956', 'state' => 'CA', 'mileage' => '80000', 'condition' => 'clean')
```

---

### `market_value_v1` – Legacy market value (v1)

This is the legacy v1 endpoint (`GET /marketvalue`). It still works for existing integrations. For new code, use `market_value` (v2), which also supports `state`, `mileage` and `condition`.

> **Note:** This method is not in every release. In a release without it, calling it raises a `NoMethodError`. To upgrade to the newest release, run `gem update carsxe`. If it is still missing, it is not published yet.

**Required:**

- `vin`

**Optional:**

- `format` (`'json'` | `'xml'`) — default `json`. With `xml`, the method returns the response as text

**Example:**

```ruby
marketvalue_v1 = carsxe.market_value_v1('vin' => 'WBAFR7C57CC811956')
```

---

### `history` – Retrieve vehicle history ([Vehicle History](https://carsxe.com/vehicle-history))

**Required:**

- `vin`

**Optional:**

- None

**Example:**

```ruby
history = carsxe.history('vin' => 'WBAFR7C57CC811956')
```

---

### `images` – Fetch images by make, model, year, trim ([Vehicle Images](https://carsxe.com/vehicle-images))

**Required:**

- `make`
- `model`

**Optional:**

- `year`
- `trim`
- `color`
- `transparent`
- `angle`
- `photoType`
- `size`
- `license`

**Example:**

```ruby
images = carsxe.images('make' => 'BMW', 'model' => 'X5', 'year' => '2019')
```

---

### `recalls` – Get safety recall data for a VIN ([Vehicle Recalls](https://carsxe.com/vehicle-recalls))

**Required:**

- `vin`

**Optional:**

- None

**Example:**

```ruby
recalls = carsxe.recalls('vin' => '1C4JJXR64PW696340')
```

---

### `plate_image_recognition` – Read & decode plates from images ([Vehicle Plate Decoder](https://carsxe.com/vehicle-plate-decoder))

![Sample license plate](https://imagedelivery.net/moyiiSImjJPI_EZVxNMBBw/f49aed53-d736-4370-f3f4-97418841c800/public)

**Required:**

- `upload_url`

**Optional:**

- None

**Example:**

```ruby
plateimg = carsxe.plate_image_recognition('upload_url' => 'https://imagedelivery.net/moyiiSImjJPI_EZVxNMBBw/f49aed53-d736-4370-f3f4-97418841c800/public')
```

---

### `vin_ocr` – Extract VINs from images using OCR

**Required:**

- `upload_url`

**Optional:**

- None

**Example:**

```ruby
vinocr = carsxe.vin_ocr('upload_url' => 'https://imagedelivery.net/moyiiSImjJPI_EZVxNMBBw/f49aed53-d736-4370-f3f4-97418841c800/public')
```

---

### `year_make_model` – Query vehicle by year, make, model and trim (optional)

**Required:**

- `year`
- `make`
- `model`

**Optional:**

- `trim`

**Example:**

```ruby
yymm = carsxe.year_make_model('year' => '2012', 'make' => 'BMW', 'model' => '5 Series')
```

---

### `obd_codes_decoder` – Decode OBD error/diagnostic codes

**Required:**

- `code`

**Optional:**

- None

**Example:**

```ruby
obdcode = carsxe.obd_codes_decoder('code' => 'P0115')
```

---

### `lien_and_theft` – Check for lien and theft records

**Required:**

- `vin`

**Optional:**

- None

**Example:**

```ruby
lientheft = carsxe.lien_and_theft('vin' => '2C3CDXFG1FH762860')
```

---

### `recalls_ymm` – Get safety recalls by year, make, and model ([Vehicle Recalls](https://carsxe.com/vehicle-recalls))

**Required:**

- `year`
- `make`
- `model`

**Optional:**

- None

**Example:**

```ruby
recalls_ymm = carsxe.recalls_ymm('year' => '2026', 'make' => 'toyota', 'model' => 'corolla')
```

---

### `recalls_batch_submit` – Submit VINs for bulk recall checking ([Vehicle Recalls](https://carsxe.com/vehicle-recalls))

**Required (at least one of):**

- `vins`
- `csv`
- `csvUrl`

**Optional:**

- `webhookUrl`

**Example:**

```ruby
batch = carsxe.recalls_batch_submit('vins' => ['1HGBH41JXMN109186', '5YJSA1E26HF000001'])
```

---

### `recalls_batch_status` – Check a bulk recalls batch ([Vehicle Recalls](https://carsxe.com/vehicle-recalls))

**Required:**

- `batchId`

**Optional:**

- None

**Example:**

```ruby
status = carsxe.recalls_batch_status('batchId' => 'brb_mnablbn7_wvbaqv')
```

---

### `recalls_batch_results` – Fetch bulk recalls results as JSON ([Vehicle Recalls](https://carsxe.com/vehicle-recalls))

**Required:**

- `batchId`

**Optional:**

- None

**Example:**

```ruby
results = carsxe.recalls_batch_results('batchId' => 'brb_mnablbn7_wvbaqv')
```

---

### `recalls_batch_download` – Download bulk recalls results as CSV ([Vehicle Recalls](https://carsxe.com/vehicle-recalls))

**Required:**

- `batchId`

**Optional:**

- None

**Example:**

```ruby
csv = carsxe.recalls_batch_download('batchId' => 'brb_mnablbn7_wvbaqv')
```

---

### `ymm_options` – List year, make, model, trim, or variant options

**Required:**

- None

**Optional:**

- `dimension`
- `year`
- `make`
- `model`
- `trim`

**Example:**

```ruby
options = carsxe.ymm_options('year' => '2026', 'make' => 'Toyota')
```

---

> **Note:** The 14 methods below, from `recalls_campaigns` to `watchlist_events`, are not in every release. In a release without them, calling them raises a `NoMethodError`. To upgrade to the newest release, run `gem update carsxe`. If they are still missing, they are not published yet.

### `recalls_campaigns` – Look up a manufacturer [recall campaign](https://carsxe.com/recalls-campaigns) code

`GET /v1/recalls-campaigns`

**Required:**

- `make`
- `code`

**Optional:**

- None

**Example:**

```ruby
campaign = carsxe.recalls_campaigns('make' => 'volkswagen', 'code' => '37M2')
```

---

### `recalls_campaigns_bulk` – Look up 1 to 100 [recall campaign](https://carsxe.com/recalls-campaigns) codes for one make

`POST /v1/recalls-campaigns/bulk`

**Required:**

- `make`
- `codes` (array of 1 to 100 codes)

**Optional:**

- None

**Example:**

```ruby
campaigns = carsxe.recalls_campaigns_bulk('make' => 'volkswagen', 'codes' => ['37M2', '37M3'])
```

---

### `vehicle_dimensions` – Get measurements, parking category and weight class

`GET /v1/vehicle/dimensions`

**Required (exactly one set):**

- `vin`
- or `plate` and `state` (US)
- or `year`, `make`, `model` and `trim`

**Optional:**

- None

**Example:**

```ruby
dimensions = carsxe.vehicle_dimensions('vin' => '3TMKB5FNXRM012539')
```

---

### `vehicle_classify` – Get the same dimensions data from a photo of one US plate

`POST /v1/vehicle/classify`

**Required:**

- `upload_url` (public image URL)

**Optional:**

- None

**Example:**

```ruby
classified = carsxe.vehicle_classify('upload_url' => 'https://example.com/us-plate.jpg')
```

---

### `vehicle_tco` – Project the [total cost of ownership](https://carsxe.com/vehicle-tco)

`GET /v1/vehicle/tco`

Available on request.

**Required:**

- `vin`
- `zip` (string, to keep leading zeros)
- `annual_miles`

**Optional:**

- `years`

**Example:**

```ruby
tco = carsxe.vehicle_tco('vin' => '4T1BF1FK6HU280187', 'zip' => '20878', 'annual_miles' => 12000)
```

---

### `collateral_score` – Score vehicle collateral risk for lenders

`POST /v1/vehicle/collateral-score`

Available on request.

**Required:**

- `vin`
- `mileage`
- `zip` (string, to keep leading zeros)

**Optional:**

- `loan_term_months`

**Example:**

```ruby
loan = { 'vin' => '3TMKB5FNXRM012539', 'mileage' => 42000, 'zip' => '20878', 'loan_term_months' => 48 }
score = carsxe.collateral_score(loan)
```

---

### `collateral_score_batch_submit` – Score 1 to 500 vehicles in one batch

`POST /v1/vehicle/collateral-score/batch`

Available on request.

**Required:**

- `vehicles` (array of hashes with the `collateral_score` parameters)

**Optional:**

- `webhook_url`

**Example:**

```ruby
score_batch = carsxe.collateral_score_batch_submit('vehicles' => [loan])
```

---

### `collateral_score_batch_status` – Get batch progress and results

`GET /v1/vehicle/collateral-score/batch`

Available on request.

**Required:**

- `batch_id`

**Optional:**

- None

**Example:**

```ruby
score_results = carsxe.collateral_score_batch_status('batch_id' => score_batch['batch_id'])
```

---

### `watchlist_register` – Monitor 1 to 25 VINs and get webhooks for recall and value changes

`POST /v1/watchlist/register`

> **Note:** VIN Watchlist endpoints work only when VIN Watchlist is available (otherwise they return 404), and your account must be on credit billing (otherwise 403).

Store the `webhook_secret` returned for each VIN. You need it to verify webhooks.

**Required:**

- `vins` (array of 1 to 25 VINs)
- `events` (array of `recall_new`, `recall_remedy_available`, `value_shift`)
- `webhook_url`

**Optional:**

- `value_alert` (hash with `interval_days`, `threshold_percent`, `comparison_days`; only with `value_shift`)
- `metadata` (hash)

**Example:**

```ruby
registered = carsxe.watchlist_register(
  'vins' => ['1HGCV1F34LA000001'],
  'events' => ['recall_new', 'recall_remedy_available', 'value_shift'],
  'webhook_url' => 'https://example.com/webhooks/carsxe-watchlist',
  'value_alert' => { 'interval_days' => 7, 'threshold_percent' => 8, 'comparison_days' => 30 }
)
```

---

### `watchlist_unregister` – Stop monitoring 1 to 25 VINs

`DELETE /v1/watchlist/unregister`

**Required:**

- `vins` (array of 1 to 25 VINs)

**Optional:**

- None

**Example:**

```ruby
carsxe.watchlist_unregister('vins' => ['1HGCV1F34LA000001'])
```

---

### `watchlist` – List monitored VINs

`GET /v1/watchlist`

**Required:**

- None

**Optional:**

- `limit`
- `cursor` (the `next_cursor` of the previous page)

**Example:**

```ruby
watched = carsxe.watchlist('limit' => 25)
```

---

### `watchlist_dashboard` – Get a summary of the monitored fleet

`GET /v1/watchlist/dashboard`

**Required:**

- None

**Optional:**

- None

**Example:**

```ruby
fleet = carsxe.watchlist_dashboard
```

---

### `watchlist_test` – Send a test webhook event for a registered VIN

`POST /v1/watchlist/test`

**Required:**

- `vin`

**Optional:**

- None

**Example:**

```ruby
carsxe.watchlist_test('vin' => '1HGCV1F34LA000001')
```

---

### `watchlist_events` – List webhook events and delivery status

`GET /v1/watchlist/events`

**Required:**

- None

**Optional:**

- `limit`
- `cursor` (the `next_cursor` of the previous page)

**Example:**

```ruby
events = carsxe.watchlist_events('limit' => 25)
```

---

## Notes & Best Practices

- **Parameter requirements:** Each endpoint requires specific parameters—see the Required/Optional fields above.
- **Return values:** Responses are Ruby hashes. `recalls_batch_download` returns CSV text.
- **Error handling:** Use begin/rescue blocks to gracefully handle API errors.
- **More info:** For advanced usage and full details, visit the [official API documentation](https://docs.carsxe.com).

---

## Overall

CarsXE API provides a wide range of powerful, easy-to-use tools for accessing and integrating vehicle data into your applications and services. Whether you're a developer or a business owner, you can quickly get the information you need to take your projects to the next level—without hassle or inconvenience.
