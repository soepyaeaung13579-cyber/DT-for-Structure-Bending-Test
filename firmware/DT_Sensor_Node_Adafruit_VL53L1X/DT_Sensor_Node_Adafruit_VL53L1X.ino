/*
 * Digital Twin Workbench - Smart Structures Lab
 * Arduino Sensor Acquisition Node (Version 2: Adafruit_VL53L1X Library)
 * ---------------------------------------------------------------------
 * Libraries Required (Arduino IDE Library Manager):
 *   1. HX711 by Bogdan Necula
 *   2. Adafruit VL53L1X by Adafruit
 *   3. Wire (built-in)
 *
 * Output Format (115200 baud):
 *   S1_Raw,S2_Raw,S3_Raw,LoadCell_Raw,Laser_Dist_mm
 */

#include "HX711.h"
#include <Wire.h>
#include "Adafruit_VL53L1X.h"

// --- Hardware Pin Assignments ---
// Strain Gauge 1 (Left Support, Bottom Fiber L1 = 11 mm)
const int SCK_S1  = 10;
const int DT_S1   = 11;
HX711 gaugeS1;

// Strain Gauge 2 (Mid-Span, Bottom Fiber L2 = 257 mm)
const int SCK_S2  = 8;
const int DT_S2   = 9;
HX711 gaugeS2;

// Strain Gauge 3 (Right Support, Bottom Fiber L3 = 497 mm)
const int SCK_S3  = 6;
const int DT_S3   = 7;
HX711 gaugeS3;

// Full-Bridge Load Cell (GND=Black, VCC=Purple, DT=White, SCK=Grey)
const int SCK_LC  = 4;
const int DT_LC   = 5;
HX711 loadCell;

// TOF400C (VL53L1X) Laser Sensor
// Wiring: SDA -> A4 (Red), SCL -> A5 (Soft Green)
Adafruit_VL53L1X laserSensor;

void setup() {
  Serial.begin(115200);

  // Initialize Hardware I2C for the TOF400C Laser Sensor (Default I2C Addr: 0x29)
  Wire.begin();
  if (!laserSensor.begin(0x29, &Wire)) {
    Serial.println("Failed to detect and initialize TOF400C sensor! Check A4/A5 wiring.");
    while (1); // Halt execution if sensor is missing
  }

  // Start continuous ranging and configure timing budget (valid: 15,20,33,50,100,200,500 ms)
  if (!laserSensor.startRanging()) {
    Serial.println("Failed to start TOF400C ranging!");
    while (1);
  }
  laserSensor.setTimingBudget(500); // 500 ms high-stability photon integration budget

  // Initialize HX711 Modules
  gaugeS1.begin(DT_S1, SCK_S1);
  gaugeS1.read();
  gaugeS1.set_gain(64);  // Locked at 64x gain mode to prevent strain saturation

  gaugeS2.begin(DT_S2, SCK_S2);
  gaugeS2.read();
  gaugeS2.set_gain(64);  // Locked at 64x gain mode to prevent strain saturation

  gaugeS3.begin(DT_S3, SCK_S3);
  gaugeS3.read();
  gaugeS3.set_gain(64);  // Locked at 64x gain mode to prevent strain saturation

  loadCell.begin(DT_LC, SCK_LC);
  loadCell.read();
  loadCell.set_gain(128); // Kept at default 128x gain for full load-cell resolution

  // Print raw CSV header signature to serial line
  Serial.println("S1_Raw,S2_Raw,S3_Raw,LoadCell_Raw,Laser_Dist_mm");
}

void loop() {
  long rawS1 = 0;
  long rawS2 = 0;
  long rawS3 = 0;
  long rawLoadCell = 0;
  int16_t rawLaser_mm = -1;

  // 1. Fetch raw bits from Strain Gauge 1
  if (gaugeS1.is_ready()) {
    rawS1 = gaugeS1.read();
  }

  // 2. Fetch raw bits from Strain Gauge 2
  if (gaugeS2.is_ready()) {
    rawS2 = gaugeS2.read();
  }

  // 3. Fetch raw bits from Strain Gauge 3
  if (gaugeS3.is_ready()) {
    rawS3 = gaugeS3.read();
  }

  // 4. Fetch raw bits from Load Cell
  if (loadCell.is_ready()) {
    rawLoadCell = loadCell.read();
  }

  // 5. Fetch raw distance from TOF400C (mm) via Adafruit VL53L1X API
  if (laserSensor.dataReady()) {
    rawLaser_mm = laserSensor.distance(); // Returns -1 if ranging failed
    laserSensor.clearInterrupt();
  }

  // 6. Direct CSV Output Stream
  Serial.print(rawS1);
  Serial.print(",");
  Serial.print(rawS2);
  Serial.print(",");
  Serial.print(rawS3);
  Serial.print(",");
  Serial.print(rawLoadCell);
  Serial.print(",");
  Serial.println(rawLaser_mm);

  delay(1000); // 1 Hz telemetry sweep (reduce to delay(50) with 50ms budget for 20 Hz)
}
