# Product Requirements Document (PRD)
# Smart Trash Bin IoT

Versi : 1.0
Status : Draft
Author : Asep Hermawan
Project : Smart Trash Bin IoT
Jenis Dokumen : IoT Device Requirement

---

# BAB I
# PENDAHULUAN

## 1.1 Latar Belakang

...

## 1.2 Tujuan

...

## 1.3 Ruang Lingkup

Dokumen ini hanya membahas perangkat IoT yang terdiri dari:

- ESP32-CAM
- Kamera
- Servo
- HC-SR04
- LED
- Buzzer
- GPS
- Power Supply
- Wiring
- Firmware
- Komunikasi antar ESP32

Aplikasi Mobile tidak dibahas pada dokumen ini.

---

# BAB II
# GAMBARAN SISTEM IoT

## 2.1 Deskripsi Sistem

...

## 2.2 Diagram Blok Sistem

Power Supply
↓

ESP32-CAM 1
↓

ESP32-CAM 2
↓

Sensor
↓

Aktuator

↓

Server

---

## 2.3 Arsitektur Hardware

ESP32-CAM 1

- Kamera
- GPS
- Servo Organik
- HC-SR04 Organik
- LED Organik

ESP32-CAM 2

- Servo Non Organik
- HC-SR04 Non Organik
- LED Non Organik
- Buzzer

---

## 2.4 Arsitektur Komunikasi

ESP32-CAM 1

↓

ESP-NOW

↓

ESP32-CAM 2

---

# BAB III
# SPESIFIKASI HARDWARE

## 3.1 ESP32-CAM

Spesifikasi

Fungsi

GPIO

Power

---

## 3.2 Kamera OV2640

Resolusi

Fungsi

Koneksi

---

## 3.3 Servo SG90

Sudut

PWM

Power

---

## 3.4 HC-SR04

Jarak

TRIG

ECHO

---

## 3.5 GPS Neo-6M

UART

Baudrate

Akurasi

---

## 3.6 LED RGB

Hijau

Kuning

Merah

---

## 3.7 Buzzer

Jenis

Tegangan

Output

---

## 3.8 Power Supply

LM2596

5V 3A

Common Ground

---

# BAB IV
# SPESIFIKASI SOFTWARE EMBEDDED

Arduino IDE

Firmware ESP32

Library

ESP32 Camera

ESP-NOW

Servo

TinyGPS++

WiFi

HTTPClient

ArduinoJson

---

# BAB V
# PEMBAGIAN TUGAS ESP32

## ESP32-CAM 1

Kamera

GPS

Servo Organik

LED Organik

HC-SR04 Organik

Mengirim data

Mengirim perintah

---

## ESP32-CAM 2

Servo Non Organik

LED Non Organik

HC-SR04 Non Organik

Buzzer

Menerima perintah

---

# BAB VI
# WIRING

## Jalur Power

5V

GND

Breadboard

Common Ground

---

## Wiring ESP32-CAM 1

GPIO

Servo

GPS

LED

HC-SR04

---

## Wiring ESP32-CAM 2

GPIO

Servo

LED

HC-SR04

Buzzer

---

# BAB VII
# LOGIKA SISTEM

Start

↓

Inisialisasi

↓

Kamera Aktif

↓

Deteksi Sampah

↓

Organik ?

YA

↓

Servo Organik

↓

Baca HC-SR04

↓

LED

↓

Kirim Data

↓

Selesai

TIDAK

↓

Kirim Perintah ke ESP32 2

↓

Servo Non Organik

↓

Baca HC-SR04

↓

LED

↓

Buzzer jika penuh

↓

Kirim Data

---

# BAB VIII
# KOMUNIKASI DATA

ESP-NOW

WiFi

JSON

Format Data

Contoh Payload

---

# BAB IX
# ALGORITMA

Setup()

Loop()

Camera

AI

Servo

Ultrasonik

GPS

LED

Buzzer

Server

---

# BAB X
# KEBUTUHAN LISTRIK

Power Servo

Power ESP32

Power GPS

Power HC-SR04

Perhitungan Arus

Total Konsumsi

---

# BAB XI
# PENGUJIAN

Upload Program

Pengujian Servo

Pengujian Kamera

Pengujian GPS

Pengujian HC-SR04

Pengujian LED

Pengujian Buzzer

Pengujian Komunikasi ESP-NOW

Pengujian Keseluruhan

---

# BAB XII
# TROUBLESHOOTING

ESP32 gagal upload

Servo tidak bergerak

GPS tidak lock

Sensor tidak membaca

LED mati

Buzzer mati

Brownout

Power Drop

---

# BAB XIII
# PENGEMBANGAN SELANJUTNYA

Panel Surya

Battery Backup

AI lebih akurat

OLED Display

LoRa

Dashboard Monitoring

OTA Update