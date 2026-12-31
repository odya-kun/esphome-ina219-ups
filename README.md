# esphome-ina219-ups

Wemos D1 mini reads the INA219 on a Waveshare UPS Module 3S over I2C,
and reports to Home Assistant every 10 seconds. Sensors and calculations are
ported from the hass-ina219-ups-hat integration.

## Wiring

| UPS pin       | D1 mini |
|---------------|---------|
| 1 (SCL)       | D1      |
| 2 (SDA)       | D2      |
| 3 or 4 (3V3)  | 3V3     |
| 5 or 6 (GND)  | G       |

- Leave the 5V pin unconnected.
- Set the UPS I2C voltage switch to 3V3.
- Confirm pin 1 and the 3V3 voltage with a multimeter before connecting.
- Unplug the UPS 3V3 wire before connecting USB.

## Setup (Docker)

    cp config/secrets.yaml.example config/secrets.yaml   # then edit it

## First flash (USB)

Docker on macOS can't access USB, so the first flash goes through the browser.

    docker compose up -d        # dashboard: http://localhost:6052

1. In the dashboard: device menu > Install > Manual download.
2. Open https://web.esphome.io in Chrome, connect the board, choose Install
   and pick the downloaded file.

## OTA updates

    docker compose run --rm esphome run d1mini-ina219.yaml --device <node-ip>

## Failure behaviour

- If the INA219 stops answering, the battery entities show "unknown" in Home
  Assistant until it answers again.
- The board does not restart when Wi-Fi or Home Assistant is away, so the
  moving averages survive an outage. If it ever stays offline after the network
  is back, power-cycle it.

## To verify on hardware

- Board model is the UPS Module 3S.
- INA219 address 0x41 and shunt value (R100 = 0.1 ohm, R010 = 0.01 ohm);
  compare current with a multimeter.
- Current sign while charging and discharging.
- No restarts or Wi-Fi drops on 3V3 power (else add 470 uF, or use 5V).
