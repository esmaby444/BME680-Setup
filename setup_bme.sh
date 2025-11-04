#!/bin/bash

# 1️⃣ Create project directory if not exists
mkdir -p ~/B
cd ~/B

# 2️⃣ Create Python virtual environment
python3 -m venv venv
source venv/bin/activate

# 3️⃣ Install required packages
pip install --upgrade pip
pip install adafruit-circuitpython-bme680 rich

# 4️⃣ Create the Python script
cat << 'EOF' > bme_display.py
#!/usr/bin/env python3

import time
import board
import busio
import adafruit_bme680
from rich.console import Console
from rich.table import Table

i2c = busio.I2C(board.SCL, board.SDA)
bme680 = adafruit_bme680.Adafruit_BME680_I2C(i2c)
bme680.sea_level_pressure = 1013.25

console = Console()

def display_readings():
    temp_c = bme680.temperature
    temp_f = temp_c * 9/5 + 32
    pressure_mmhg = bme680.pressure * 0.750062
    humidity = bme680.humidity
    gas = bme680.gas
    altitude = bme680.altitude

    table = Table(title="BME680 Sensor Readings", expand=True)
    table.add_column("Parameter", justify="left", style="cyan", no_wrap=True)
    table.add_column("Value", justify="right", style="magenta")

    table.add_row("Temperature (°C)", f"{temp_c:.2f}")
    table.add_row("Temperature (°F)", f"{temp_f:.2f}")
    table.add_row("Pressure (mmHg)", f"{pressure_mmhg:.2f}")
    table.add_row("Humidity (%)", f"{humidity:.2f}")
    table.add_row("Gas (Ohms)", f"{gas:.2f}")
    table.add_row("Altitude (m)", f"{altitude:.2f}")

    console.clear()
    console.print(table)

if __name__ == "__main__":
    display_readings()
    console.print("\nType 'r' + Enter to refresh readings, 'q' + Enter to quit.")
    while True:
        user_input = input("> ").strip().lower()
        if user_input == "r":
            display_readings()
        elif user_input == "q":
            break
EOF

# 5️⃣ Create the launcher script
cat << 'EOF' > run_bme.sh
#!/bin/bash
cd ~/B
source venv/bin/activate
python bme_display.py
EOF

chmod +x bme_display.py run_bme.sh

# 6️⃣ Create systemd service
sudo bash -c 'cat << SYSTEMD > /etc/systemd/system/bme_display.service
[Unit]
Description=BME680 Display Service
After=multi-user.target

[Service]
Type=simple
User=pi
ExecStart=/home/pi/B/run_bme.sh
WorkingDirectory=/home/pi/B
Restart=on-failure

[Install]
WantedBy=multi-user.target
SYSTEMD'

# 7️⃣ Enable and start the service
sudo systemctl daemon-reload
sudo systemctl enable bme_display.service
sudo systemctl start bme_display.service

echo "✅ Setup complete! Reboot your Pi to see it run automatically."
