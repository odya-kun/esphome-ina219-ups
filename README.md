# esphome-ina219-ups

Wemos D1 mini reads the INA219 on a Waveshare UPS Module 3S over I2C,
reports to Home Assistant, then deep sleeps for 5 minutes.

## Wiring

| UPS pin       | D1 mini |
|---------------|---------|
| 1 (SCL)       | D1      |
| 2 (SDA)       | D2      |
| 3 or 4 (3V3)  | 3V3     |
| 5 or 6 (GND)  | G       |

- Join D0 to RST (wake-up from deep sleep). Leave the 5V pin unconnected.
- Set the UPS I2C voltage switch to 3V3.
- Confirm pin 1 and the 3V3 voltage with a multimeter before connecting.
- Unplug the UPS 3V3 wire before connecting USB.

## Setup (Docker)

    cp config/secrets.yaml.example config/secrets.yaml   # then edit it

In Home Assistant, create a Toggle helper named `d1mini_ota_mode`.

## First flash (USB)

Docker on macOS can't access USB, so the first flash goes through the browser.

    docker compose up -d        # dashboard: http://localhost:6052

1. In the dashboard: device menu > Install > Manual download.
2. Open https://web.esphome.io in Chrome, connect the board, choose Install
   and pick the downloaded file.

If the upload fails, remove the D0-RST jumper, retry, then put it back.

## OTA updates

Turn the `d1mini_ota_mode` toggle on, wait for the next wake-up, then:

    docker compose run --rm esphome run d1mini-ina219.yaml --device <node-ip>

## To verify on hardware

- Board model is the UPS Module 3S.
- INA219 address 0x41 and shunt 0.01 ohm (compare current with a multimeter).
- Current sign while charging and discharging.
- No restarts or Wi-Fi drops on 3V3 power (else add 470 uF, or use 5V).
