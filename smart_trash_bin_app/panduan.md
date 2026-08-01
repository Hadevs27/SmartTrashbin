# Panduan Penggunaan & Uji Coba Aplikasi Smart Trash Bin

Panduan ini berisi langkah-langkah komprehensif untuk menjalankan aplikasi **Smart Trash Bin** di berbagai perangkat, serta penjelasan mengenai arsitektur *Cloud Database* yang digunakan.

---

## 1. Persiapan Awal (Wajib)
Sebelum menjalankan aplikasi di perangkat mana pun, Anda harus memastikan *Database* sudah siap dan kredensialnya sudah dimasukkan ke dalam aplikasi.

1. **Siapkan Database Neon:**
   - Buka pengaturan SQL Editor di proyek Neon Anda.
   - Eksekusi (Run) *script* `neon_schema.sql` untuk membuat tabel `users`, `devices`, dan `history`.
2. **Koneksikan Aplikasi:**
   - Buka file `lib/config/database_config.dart`.
   - Pastikan variabel `host`, `databaseName`, `username`, dan `password` sudah sesuai dengan *Connection Details* yang ada di dasbor Neon Anda.
3. **Akun Login:**
   - **Email:** `admin@disnaker.tangerangkab.go.id`
   - **Password:** `admin123`

---

## 2. Pilihan A: Menjalankan di HP Android Fisik (Rekomendasi Utama 🌟)
Ini adalah cara terbaik, teringan, dan paling merepresentasikan penggunaan aplikasi di dunia nyata. Anda **TIDAK PERLU** menginstal Visual Studio Build Tools yang berat.

### Langkah-Langkah:
1. **Aktifkan Mode Pengembang (Developer Options) di HP Anda:**
   - Buka **Pengaturan (Settings)** di HP > Tentang Ponsel (About Phone).
   - Ketuk "Nomor Bentukan" (Build Number) sebanyak 7 kali berturut-turut hingga muncul pesan "Anda sekarang adalah pengembang!".
2. **Aktifkan USB Debugging:**
   - Kembali ke menu Pengaturan utama, cari menu **Opsi Pengembang (Developer Options)**.
   - Aktifkan tuas **USB Debugging**.
3. **Sambungkan ke Laptop:**
   - Colokkan HP ke laptop menggunakan kabel data USB.
   - Jika muncul *pop-up* di layar HP yang meminta izin "Allow USB debugging?", centang "Selalu izinkan dari komputer ini", lalu klik **Allow/OK**.
4. **Jalankan Aplikasi:**
   - Buka Terminal / CMD di folder aplikasi ini (`d:\0-Projekorang\ASEPHERMAWAN\smart_trash_bin_app`).
   - Ketik: `flutter run`
   - Aplikasi akan dikompilasi (butuh waktu 1-3 menit) lalu akan otomatis terbuka di layar HP Anda.

> **Catatan Internet:** Pastikan HP Anda terhubung ke Wi-Fi atau memiliki kuota paket data. Aplikasi di HP akan langsung menembak ke server *cloud* Neon menggunakan koneksi internet dari HP Anda.

---

## 3. Pilihan B: Menjalankan di Laptop (Windows Desktop App)
Jika Anda tidak memiliki kabel data atau ingin menguji aplikasi langsung di layar laptop, Anda bisa membangunnya sebagai aplikasi Desktop Windows.

### Syarat Mutlak (Wajib Diikuti):
- Windows harus berada dalam mode **Developer Mode**. (Buka Pengaturan Windows > cari *Developer Settings* > aktifkan).
- Harus sudah menginstal **Visual Studio C++ Build Tools** (Ukuran ~5GB). Anda bisa mengunduhnya dari situs resmi Microsoft, lalu saat instalasi centang bagian **"Desktop development with C++"**.

### Langkah-Langkah:
1. Buka Terminal / CMD di folder aplikasi ini.
2. Jalankan perintah:
   ```bash
   flutter run -d windows
   ```
3. Aplikasi akan terbuka di layar laptop Anda. Karena laptop terhubung ke internet, ia juga akan otomatis mengambil data dari Neon.

---

## 4. Cara Kerja Arsitektur Serverless (Tanya Jawab)

**T: "Apakah saya harus menginstal XAMPP/MySQL/Server lokal di laptop saya?"**
J: **Tidak.** Database kita (Neon) berada di *Cloud* (AWS). Server ini menyala 24 jam nonstop secara *online*. 

**T: "Kalau laptop saya dimatikan, apakah aplikasinya di HP masih bisa jalan?"**
J: **Tentu saja!** Laptop Anda hanya bertugas untuk menyuntikkan ( *install* ) aplikasi ke HP. Setelah aplikasinya terpasang permanen di HP Anda (layaknya aplikasi biasa dari Playstore), laptop boleh dimatikan. Aplikasi di HP akan terhubung langsung ke Server Neon di internet.

**T: "Bagaimana cara alat IoT (Tong Sampah) berkomunikasi dengan aplikasi ini nantinya?"**
J: Perangkat keras (misal: ESP32) akan terhubung ke Wi-Fi di lokasi penempatan. Perangkat tersebut harus diprogram untuk mengirim pembaruan nilai *sensor/kepenuhan* langsung ke tabel `devices` di Neon Database. Aplikasi di HP telah dilengkapi dengan fitur *Polling*, yang artinya aplikasi akan otomatis mendeteksi perubahan nilai di *database* tersebut setiap 5 detik, dan memperbarui layar secara instan (termasuk memunculkan *push notification* jika tong sudah penuh).
