# 📋 PANDUAN LENGKAP UPLOAD FIRMWARE ESP32-CAM
## Smart Trash Bin – Master Firmware

---

> [!IMPORTANT]
> Baca seluruh panduan ini dari awal hingga akhir SEBELUM mulai mengerjakan. Pahami dulu alurnya, baru lakukan.

---

## 🎯 TUJUAN PANDUAN INI

Panduan ini dibagi menjadi **2 Sesi Upload**:

| Sesi | Tujuan | Status Kamera |
|------|--------|---------------|
| **SESI 1** | Membuktikan WiFi & Pengiriman Data ke Vercel berhasil | ❌ Kamera DIMATIKAN (`// initCamera()`) |
| **SESI 2** | Menghidupkan kamera setelah Sesi 1 sukses | ✅ Kamera DIHIDUPKAN (`initCamera()`) |

**Lakukan Sesi 2 HANYA setelah Sesi 1 berhasil 100%.**

---

## 🔧 PERSIAPAN FISIK (Wajib Sebelum Mulai)

### Bahan yang Anda butuhkan:
- ✅ 1x kabel jumper ekstra (warna bebas) sebagai "Kabel Sakti Upload"
- ✅ Laptop dengan Arduino IDE sudah terbuka
- ✅ Kabel USB Type-C tersambung dari ESP32 ke Laptop
- ✅ Sistem dirakit (LM2596 + Sensor + Servo + LED)

### Posisi Fisik ESP32 Anda Saat Ini:
- Kabel **U0R** (dari papan MB Hi) → Pin **U0R** ESP32
- Kabel **U0T** (dari papan MB Hi) → Pin **U0T** ESP32
- *(Ini posisi LURUS yang tadi berhasil menampilkan teks di Serial Monitor)*

---

## ⚡ SESI 1: UPLOAD TANPA KAMERA

### LANGKAH 1 — Ubah Kodingan di Arduino IDE

1. Buka file `master.ino` di Arduino IDE Anda.
2. Tekan **Ctrl+F** untuk mencari teks.
3. Ketik `initCamera()` dan tekan Enter.
4. Temukan baris yang berbunyi persis seperti ini:
   ```cpp
   // Inisialisasi Camera
   initCamera();
   ```
5. Ubah **HANYA baris `initCamera();`** menjadi:
   ```cpp
   // Inisialisasi Camera
   // initCamera();
   ```
6. Simpan file dengan **Ctrl+S**.

> [!CAUTION]
> Pastikan HANYA baris `initCamera();` yang diberi tanda `//`. Jangan ubah baris lainnya!

---

### LANGKAH 2 — Persiapkan Mode Upload (Pasang Kabel Sakti)

> [!NOTE]
> ESP32-CAM tidak memiliki tombol Upload otomatis. Kita harus "memberitahu" ESP32 secara manual bahwa kita ingin mengisi kodingan baru dengan cara menghubungkan pin IO0 ke GND.

1. Pastikan sistem Anda **MENYALA** (mendapat listrik dari LM2596 atau USB).
2. Ambil **kabel jumper ekstra** Anda.
3. Colokkan satu ujung ke lubang **IO0** di punggung ESP32.
4. Colokkan ujung lain ke lubang **GND** yang terdekat dari IO0.
5. Tekan tombol **RESET** kecil di punggung ESP32 **satu kali**.

> [!IMPORTANT]
> Setelah Anda menekan Reset sambil IO0 terhubung ke GND, ESP32 Anda masuk "Mode Download". Pada saat ini, **layar Serial Monitor akan tampak kosong atau berhenti** — itu NORMAL dan berarti berhasil.

---

### LANGKAH 3 — Upload Kodingan

1. Di Arduino IDE, pastikan pengaturan Board sudah benar:
   - **Board**: `AI Thinker ESP32-CAM`
   - **Port**: COM yang sesuai (biasanya COM3, COM4, dll)
2. Klik tombol **Upload** (ikon panah ke kanan ➡️).
3. Pantau layar bagian **bawah** Arduino IDE (kotak hitam).
4. Anda akan melihat tulisan seperti:
   ```
   Connecting......
   Chip is ESP32-D0WD-V3
   Uploading stub...
   Running stub...
   ```
5. Proses upload berlangsung sekitar **1–3 menit**. Tunggu dengan sabar.

> [!CAUTION]
> Jika muncul tulisan merah `Failed to connect to ESP32` atau `A fatal error occurred`, artinya kabel IO0-GND belum terpasang dengan benar atau ESP32 belum dalam mode Download. Ulangi dari Langkah 2.

---

### LANGKAH 4 — Selesaikan Upload

1. Tunggu hingga di bagian bawah Arduino IDE muncul tulisan hijau:
   ```
   Leaving...
   Hard resetting via RTS pin...
   ```
2. Setelah tulisan itu muncul, **CABUT** kabel jumper IO0-GND Anda.
3. Tekan tombol **RESET** di ESP32 **satu kali lagi**.

---

### LANGKAH 5 — Pantau Serial Monitor

1. Buka **Serial Monitor** di Arduino IDE (ikon kaca pembesar kanan atas, atau Ctrl+Shift+M).
2. Pastikan **Baud Rate** di pojok kanan bawah Serial Monitor diset ke **115200**.
3. Pantau layar. Dalam beberapa detik, Anda harus melihat teks seperti ini:

```
=====================
SMART BIN MASTER
=====================
[SENSOR] Sensor Jarak & LED siap.
[SERVO] Servo Organik siap.
[GPS] Modul GPS NEO-6M siap pada port Serial2.
[WIFI] Connecting WiFi...
[WIFI] Attempt 1...
[WIFI] WiFi Connected!
[WIFI] IP   : 10.128.131.187
[WIFI] RSSI : -29
[WIFI] MAC  : B4:BF:E9:34:9F:8C
[NET] Memeriksa koneksi internet dengan PING HTTP GET...
[NET] Internet Terhubung (OK).
[ESPNOW] Menginisialisasi ESP-NOW...
[ESPNOW] ESP-NOW Siap!
[SYSTEM] Sistem Master Siap Beroperasi!
```

> [!IMPORTANT]
> Perhatikan dengan teliti — **JANGAN** sampai ada tulisan `SMART BIN MASTER` yang muncul berulang-ulang (itu tanda Boot Loop masih terjadi). Jika teksnya muncul SEKALI dan berhenti, berarti SUKSES!

---

### LANGKAH 6 — Tunggu Data Terkirim (Momen Kritis!)

1. Setelah teks di Langkah 5 muncul, **TUNGGU selama 15 detik** tanpa menyentuh apa pun.
2. Setelah 15 detik, Anda akan melihat di Serial Monitor:
   ```
   [SYSTEM] Menjalankan Siklus AI Deteksi (Dummy)...
   [AI] Hasil Klasifikasi: ORGANIK   ← (atau NON-ORGANIK, acak)
   [SERVO] Membuka pintu Organik...
   [SERVO] Menutup kembali pintu Organik...
   [SENSOR] Jarak aktual sampah Organik: 25 cm
   [SENSOR] Indikator: Tong Organik 43% Terisi (normal)
   [HTTP] Menyiapkan pengiriman data ke server API...
   [HTTP] Payload JSON: {"device_id":"smartbin_01",...}
   [HTTP] Sukses mengirim! Respons Kode: 200
   [HTTP] Respons Server: {"status":"success","message":"Data berhasil disimpan."}
   ```

3. Jika Anda melihat **`[HTTP] Sukses mengirim! Respons Kode: 200`** → 🎉 **SESI 1 BERHASIL!**

---

### ✅ VERIFIKASI SESI 1 — Cek di Browser

1. Buka browser HP atau laptop Anda.
2. Kunjungi: **`https://backend-iot-asep.vercel.app/status`**
3. Tekan **Refresh** (Muat Ulang).
4. Perhatikan nilai `"last_update"` — harus berubah menjadi **tanggal hari ini**.
5. Perhatikan nilai `"fill_level"` — harus berubah dari angka lama (85) menjadi angka baru.

---

## 📷 SESI 2: UPLOAD DENGAN KAMERA AKTIF

> [!WARNING]
> Lakukan Sesi 2 HANYA setelah Sesi 1 berhasil 100% (data terkirim ke Vercel). Jika Sesi 1 belum berhasil, jangan lanjutkan ke sini.

### LANGKAH 1 — Hidupkan Kembali Kamera di Kodingan

1. Buka file `master.ino` di Arduino IDE.
2. Cari baris:
   ```cpp
   // initCamera();
   ```
3. Hapus tanda `//` di depannya, sehingga menjadi:
   ```cpp
   initCamera();
   ```
4. Simpan file dengan **Ctrl+S**.

---

### LANGKAH 2 — Ulangi Proses Upload (Sama Persis dengan Sesi 1)

Ulangi **Langkah 2 sampai Langkah 5** dari Sesi 1:
- Pasang kabel sakti IO0 → GND
- Tekan Reset
- Klik Upload
- Tunggu `Hard resetting...`
- Cabut kabel sakti
- Tekan Reset
- Buka Serial Monitor

---

### LANGKAH 3 — Pantau Hasilnya

Ada **2 kemungkinan** yang akan terjadi:

#### ✅ KEMUNGKINAN A (Terbaik): Kamera Berhasil!
Layar Serial Monitor menampilkan teks berjalan normal dan muncul tulisan:
```
[CAM] Kamera berhasil diinisialisasi.
[ESPNOW] ESP-NOW Siap!
[SYSTEM] Sistem Master Siap Beroperasi!
```
Artinya: Sistem Anda SEMPURNA dan siap digunakan sepenuhnya!

#### ⚠️ KEMUNGKINAN B: Boot Loop Kembali
Tulisan `SMART BIN MASTER` muncul berulang-ulang tanpa henti.

Artinya: Masalah ada di **kelistrikan** (bukan kodingan). Kabel jumper di breadboard terlalu tipis untuk menyuplai daya ke kamera.

**Solusinya jika terjadi Kemungkinan B:**
- Tambahkan **kapasitor 100µF / 6.3V** antara jalur 5V dan GND di breadboard (untuk menstabilkan tegangan saat kamera menyala).
- Atau ganti kabel jumper breadboard dengan kabel yang lebih tebal.
- Kabari saya dan kita akan perbaiki bersama!

---

## 🚨 TABEL PESAN ERROR DAN SOLUSINYA

| Pesan Error di Arduino IDE | Penyebab | Solusi |
|---|---|---|
| `Failed to connect to ESP32` | Kabel IO0-GND belum benar / ESP32 belum di mode Download | Ulangi Langkah 2 Sesi 1 |
| `A fatal error occurred: Timed out waiting for packet header` | Sama seperti di atas | Ulangi Langkah 2 Sesi 1 |
| `SMART BIN MASTER` berulang di Serial Monitor | Boot Loop akibat kamera menyedot daya berlebih | Pastikan `// initCamera();` sudah benar |
| `[HTTP] Error pengiriman POST` | WiFi tidak terhubung saat mengirim | Periksa nama/password WiFi di kodingan |
| `[NET] Internet Gagal` | Router tidak ada internet | Periksa koneksi internet router Anda |

---

## 📞 RINGKASAN SUPER SINGKAT

```
SESI 1:
1. Tambahkan // di depan initCamera();
2. Pasang kabel IO0 → GND
3. Tekan Reset di ESP32
4. Klik Upload di Arduino IDE
5. Tunggu "Hard resetting..."
6. Cabut kabel IO0-GND
7. Tekan Reset lagi
8. Tunggu 15 detik → Pastikan "[HTTP] Sukses mengirim!" muncul
9. Refresh browser → Cek data berubah di Vercel

SESI 2 (setelah Sesi 1 sukses):
1. Hapus // dari initCamera();
2. Ulangi langkah 2-8 dari Sesi 1
3. Cek apakah kamera berhasil atau Boot Loop kembali
```
