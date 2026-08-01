PRODUCT REQUIREMENTS DOCUMENT (PRD)
Smart Trash Bin Mobile Monitoring Application

Versi Dokumen: 1.0

Platform: Android (Flutter)

Backend: Firebase

Perangkat IoT: ESP32-CAM Smart Trash Bin

Target Pengguna: Admin DISNAKER Kabupaten Tangerang

1. Informasi Produk
Item	Deskripsi
Nama Produk	Smart Trash Bin Mobile Monitoring
Jenis Aplikasi	Mobile Application
Platform	Android
Framework	Flutter
Backend	Firebase
Database	Cloud Firestore / Realtime Database
Authentication	Firebase Authentication
Maps	Google Maps SDK
Notification	Firebase Cloud Messaging
2. Latar Belakang

Pengelolaan tempat sampah secara manual menyebabkan petugas kesulitan mengetahui kondisi terkini setiap tempat sampah. Informasi mengenai tingkat kepenuhan, lokasi perangkat, serta status operasional baru diketahui setelah dilakukan pengecekan langsung ke lapangan.

Aplikasi Smart Trash Bin Mobile Monitoring dikembangkan sebagai media pemantauan kondisi perangkat Smart Trash Bin secara real-time. Aplikasi ini menerima data yang dikirimkan oleh perangkat IoT melalui Firebase dan menyajikannya dalam bentuk dashboard, peta lokasi, notifikasi, serta riwayat aktivitas sehingga petugas dapat mengambil keputusan dengan lebih cepat dan efisien.

3. Tujuan Produk

Aplikasi dikembangkan untuk:

Menampilkan kondisi seluruh Smart Trash Bin secara real-time.
Menampilkan lokasi perangkat.
Menampilkan tingkat kepenuhan.
Menampilkan hasil klasifikasi AI.
Menampilkan status perangkat.
Memberikan notifikasi ketika tong penuh.
Menjadi pusat monitoring seluruh Smart Trash Bin.
4. Target Pengguna
4.1 Admin

Bertugas memonitor seluruh Smart Trash Bin.

Kebutuhan:

Melihat kondisi tong.
Melihat lokasi.
Melihat status perangkat.
Melihat hasil AI.
Menerima notifikasi.
4.2 Petugas Lapangan

Kebutuhan:

Mengetahui tong yang penuh.
Melihat lokasi tong.
Melakukan pengosongan tong.
5. User Persona
Persona 1

Nama

Admin DISNAKER

Tujuan

Mengawasi seluruh Smart Trash Bin.

Pain Point

Harus mengecek tong satu per satu.

Harapan

Semua informasi tersedia pada satu aplikasi.

Persona 2

Petugas Kebersihan

Tujuan

Mengambil sampah hanya pada tong yang sudah penuh.

Pain Point

Tidak mengetahui tong mana yang perlu dikosongkan.

Harapan

Aplikasi memberikan notifikasi otomatis.

6. Scope Produk
Termasuk

✅ Login

✅ Dashboard

✅ Monitoring Smart Trash Bin

✅ Detail Smart Trash Bin

✅ Google Maps

✅ Riwayat

✅ Notifikasi

✅ Profil

Tidak Termasuk

❌ Mengontrol AI

❌ Upload Firmware

❌ Konfigurasi ESP32

❌ Melatih Model AI

7. Struktur Navigasi
Splash Screen
      │
      ▼
Login
      │
      ▼
Dashboard
      │
 ┌────┼────────────┬─────────────┬────────────┐
 ▼    ▼            ▼             ▼            ▼
Home Maps Detail Riwayat Profil

Bottom Navigation:

Home

Maps

History

Profile

8. Modul Aplikasi
Modul Login
Tujuan

Melakukan autentikasi pengguna.

Input

Email

Password

Output

Dashboard

Validasi

Email wajib diisi.

Password wajib diisi.

Password minimal 8 karakter.

Modul Dashboard

Menampilkan:

Jumlah Smart Trash Bin
    
Jumlah Online

Jumlah Offline

Tong Penuh

Tong Hampir Penuh

Total Sampah Organik

Total Sampah Non Organik

Status AI

Status Firebase

Terakhir Sinkronisasi

Dashboard Card

Smart Bin 01

Status

🟢 Online

Organik

65%

Non Organik

40%

Lokasi

Disnaker

AI

Aktif
Modul Monitoring

Menampilkan seluruh Smart Trash Bin.

Contoh

Smart Bin 01

Online

Organik

70%

Non Organik

20%

Update

13.20 WIB
Modul Detail Smart Trash Bin

Menampilkan

Nama Perangkat

ID Perangkat

Status

AI

Servo

Sensor

GPS

WiFi

Persentase Organik

Persentase Non Organik

Latitude

Longitude

Last Update

Modul Google Maps

Menampilkan seluruh marker.

Ketika marker dipilih.

Smart Bin 01

Organik

65%

Non Organik

50%

Status

Online

Update

13.20
Modul Riwayat

Menampilkan histori.

Contoh

Tanggal	Event
16 Juli	Tong penuh
16 Juli	Tong dikosongkan
16 Juli	AI mendeteksi Organik
Modul Notifikasi

Notifikasi otomatis.

Contoh

Tong Organik Penuh

Tong Offline

GPS Tidak Aktif

Sensor Bermasalah

WiFi Terputus

Modul Profil

Nama

Role

Logout

9. Functional Requirements
Kode	Requirement
FR-01	User dapat login
FR-02	User dapat logout
FR-03	Menampilkan Dashboard
FR-04	Menampilkan status Smart Trash Bin
FR-05	Menampilkan kepenuhan
FR-06	Menampilkan lokasi
FR-07	Menampilkan Google Maps
FR-08	Menampilkan hasil AI
FR-09	Menampilkan riwayat
FR-10	Menerima notifikasi
FR-11	Refresh data otomatis
FR-12	Menampilkan status online/offline perangkat
10. Non Functional Requirements
Kode	Requirement
NFR-01	Respon aplikasi <3 detik
NFR-02	UI mudah dipahami
NFR-03	Realtime Update
NFR-04	Support Android 10+
NFR-05	Keamanan login menggunakan Firebase Authentication
NFR-06	Data terenkripsi selama transmisi (HTTPS/TLS)
11. Data yang Diterima dari IoT
{
  "device_id":"smartbin01",
  "status":"online",
  "ai_result":"Organik",
  "fill_level":75,
  "latitude":-6.17,
  "longitude":106.63,
  "servo":"normal",
  "sensor":"normal",
  "wifi":"connected",
  "gps":"active",
  "battery":100,
  "timestamp":"2026-07-16T13:20:00"
}
12. Struktur Database Firebase
users
   └── uid

devices
   └── smartbin01

          ├── device_name

          ├── location

          ├── status

          ├── fill_level

          ├── ai_result

          ├── wifi

          ├── gps

          ├── servo

          ├── sensor

          ├── battery

          ├── timestamp

notifications

history
13. Flow Sistem
ESP32-CAM

↓

Firebase

↓

Cloud Firestore

↓

Flutter

↓

Dashboard

↓

Admin
14. Business Rules
Hanya pengguna yang berhasil login dapat mengakses aplikasi.
Setiap Smart Trash Bin memiliki Device ID yang unik.
Data terbaru menggantikan data sebelumnya pada dashboard.
Riwayat aktivitas disimpan secara kronologis.
Jika status perangkat berubah menjadi offline, aplikasi menampilkan indikator merah.
Jika tingkat kepenuhan mencapai atau melebihi 90%, aplikasi mengirimkan notifikasi kepada pengguna.
Lokasi perangkat ditampilkan berdasarkan koordinat GPS terakhir yang diterima.
Aplikasi hanya membaca data dari Firebase dan tidak mengubah logika kerja perangkat IoT.
15. Acceptance Criteria
Modul	Kriteria Keberhasilan
Login	Pengguna dapat masuk dengan akun yang valid.
Dashboard	Menampilkan data seluruh Smart Trash Bin secara real-time.
Monitoring	Status perangkat, hasil AI, dan tingkat kepenuhan diperbarui otomatis.
Detail Perangkat	Informasi lengkap perangkat dapat ditampilkan.
Maps	Marker perangkat muncul sesuai koordinat GPS.
Riwayat	Riwayat aktivitas dapat ditampilkan berdasarkan waktu.
Notifikasi	Peringatan muncul saat tong penuh atau perangkat offline.
Profil	Pengguna dapat melihat informasi akun dan melakukan logout.
16. Batasan Sistem
Aplikasi hanya mendukung platform Android pada tahap awal.
Perubahan status perangkat bergantung pada koneksi internet dan sinkronisasi Firebase.
Aplikasi tidak melakukan klasifikasi AI; hasil klasifikasi berasal dari ESP32-CAM.
Pengelolaan firmware dan konfigurasi perangkat dilakukan di luar aplikasi mobile.
17. Roadmap Pengembangan
Sprint	Target
Sprint 1	UI/UX (Login, Dashboard, Navigasi)
Sprint 2	Integrasi Firebase Authentication dan Database
Sprint 3	Monitoring real-time, Detail Perangkat, Riwayat
Sprint 4	Google Maps, Notifikasi, Profil
Sprint 5	Pengujian integrasi dengan perangkat IoT dan optimasi performa
18. Deliverables
Aplikasi Android berbasis Flutter.
Integrasi dengan Firebase Authentication, Cloud Firestore/Realtime Database, dan Firebase Cloud Messaging.
Dashboard monitoring Smart Trash Bin.
Halaman detail perangkat.
Peta lokasi perangkat.
Riwayat aktivitas.
Sistem notifikasi real-time.
Dokumentasi teknis aplikasi.