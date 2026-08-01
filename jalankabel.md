# 🔌 Panduan Perakitan Kabel (Wiring Guide) Smart Trash Bin

Gunakan tabel di bawah ini sebagai contekan mutlak saat Anda merakit komponen. Pastikan **Kabel Type-C DICABUT** saat Anda melakukan proses sambung-menyambung ini.

---

## 🛠️ PAPAN 1: MASTER ESP32-CAM (Sampah Organik & Otak AI)

> [!WARNING]
> Karena komponen di Master cukup banyak (menarik arus besar), pastikan semua pin `VCC` terhubung kuat ke sumber `5V` (bukan 3.3V) dan semua pin `GND` harus menyatu (Common Ground) dengan pin `GND` di ESP32.

| Komponen | Pin di Komponen | Sambung ke Pin ESP32-CAM |
| :--- | :--- | :--- |
| **Kamera AI** | Pita Hitam (Ribbon) | Biarkan tertancap di slot bawaan ESP32. |
| **Motor Servo (Organik)** | Kabel Sinyal (Kuning/Oranye) | **GPIO 14** |
| | Kabel Positif / VCC (Merah) | **5V** |
| | Kabel Negatif / GND (Coklat/Hitam) | **GND** |
| **HC-SR04 (Ultrasonik)** | VCC | **5V** |
| | TRIG | **GPIO 15** |
| | ECHO | **GPIO 12** |
| | GND | **GND** |
| **Modul GPS NEO-6M** | VCC | **5V** (atau 3.3V jika modul hanya mendukung 3.3V) |
| | TX | **GPIO 13** |
| | RX | *(Kosongkan / Biarkan saja)* |
| | GND | **GND** |
| **LED Indikator 2 Warna** | Kaki Sinyal Merah | **GPIO 2** |
| | Kaki Sinyal Hijau | **GPIO 4** |
| | Kaki Negatif (GND) | **GND** |

---

## 🛠️ PAPAN 2: SLAVE ESP32-CAM (Sampah Non-Organik)

> [!TIP]
> Papan Slave jauh lebih ringan pekerjaannya. Anda wajib **mencabut modul kamera** bawaannya untuk menghemat daya baterai.

| Komponen | Pin di Komponen | Sambung ke Pin ESP32-CAM |
| :--- | :--- | :--- |
| **Kamera AI** | Pita Hitam (Ribbon) | **CABUT & SIMPAN** (Tidak dipakai) |
| **Motor Servo (Non-Org)**| Kabel Sinyal (Kuning/Oranye) | **GPIO 14** |
| | Kabel Positif / VCC (Merah) | **5V** |
| | Kabel Negatif / GND (Coklat/Hitam) | **GND** |
| **HC-SR04 (Ultrasonik)** | VCC | **5V** |
| | TRIG | **GPIO 15** |
| | ECHO | **GPIO 12** |
| | GND | **GND** |
| **Buzzer Alarm** | Kaki Positif (+) / Kabel Merah | **GPIO 13** |
| | Kaki Negatif (-) / Kabel Hitam | **GND** |
| **LED Indikator 2 Warna** | Kaki Sinyal Merah | **GPIO 2** |
| | Kaki Sinyal Hijau | **GPIO 4** |
| | Kaki Negatif (GND) | **GND** |

---
## 💡 Tips Penting Saat Merakit:
1. Papan colokan USB (MB) biasanya menyediakan pin **5V** dan **GND**. Jika jumlah lubang 5V atau GND kurang untuk semua komponen, Anda bisa menggunakan bantuan papan roti (*Breadboard*) agar arus listriknya bisa dibagi/bercabang.
2. Jangan sampai ada serabut tembaga dari kabel Positif (5V) yang menyentuh kabel Negatif (GND), ini akan langsung menimbulkan korsleting (bau hangus) saat dihidupkan.
3. Setelah semuanya terpasang dengan kuat sesuai tabel ini, barulah Anda boleh mencolokkan kembali kabel listrik Type-C ke kedua papan tersebut!
