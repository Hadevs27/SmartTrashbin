# Hasil Audit Kode SmartBin (IoT, Backend, Web)

Saya telah meninjau seluruh struktur kodingan Anda dari hulu (ESP32) hingga ke hilir (Web Dashboard). Secara keseluruhan, arsitektur yang kita bangun sangat tangguh, stabil dari *memory leak*, dan siap digunakan untuk Sidang Tugas Akhir Anda.

Namun, demi kesempurnaan 100%, berikut adalah tabel audit yang berisi daftar bagian yang **masih perlu/bisa diperbaiki ke depannya**, beserta alasannya. Saya belum mengubah apapun sesuai permintaan Anda.

## Tabel Temuan Audit Kode

| Komponen / File | Baris Kode Terkait | Apa yang Harus Diperbaiki | Alasan / Dampak jika Dibiarkan |
| :--- | :--- | :--- | :--- |
| **ESP32 Master** (`master.ino`) | Baris 68: `constexpr float BIN_HEIGHT = 28.0;`<br>Baris 69: `constexpr float BIN_FULL_MARGIN = 6.0;` | **Angka patokan jarak sensor ultrasonik harus diubah**. Ubah `28.0` menjadi `22.0` dan `6.0` menjadi `4.0`. Serta ubah rumus `map()` di baris 638. | Anda baru saja mengukur bahwa fisik tong Anda tingginya maksimal 22 cm, bukan 28 cm. Jika tidak diubah, persentase kapasitas di web tidak akan akurat karena perhitungannya masih menggunakan ukuran tong lama (28 cm). |
| **ESP32 Slave** (`slave.ino`) | Baris 57: `int persentase = map(distance, 6, 28, 100, 0);` | **Rumus mapping sensor ultrasonik harus disesuaikan**. Sama seperti Master, ubah batas `6, 28` menjadi `4, 22`. | Sama halnya dengan tong Organik, perhitungan kepenuhan tong Non-Organik juga akan meleset jika angka *mapping*-nya tidak disesuaikan dengan dimensi tong fisik yang baru. |
| **ESP32 Master** (`master.ino`) | Baris 140: `config.frame_size = FRAMESIZE_UXGA;` | **(Opsional) Turunkan resolusi kamera ke `FRAMESIZE_SVGA` atau `FRAMESIZE_VGA`** jika internet sering lambat. | `UXGA` menghasilkan ukuran file foto yang sangat besar (~60KB - 80KB). Meskipun sejauh ini aman dan stabil, menurunkan resolusi sedikit akan membuat pengiriman foto ke AI jauh lebih cepat dan lebih anti-gagal meskipun sinyal WiFi sedang lemah (ukuran file bisa turun menjadi ~20KB). Gemini AI tetap bisa mendeteksi dengan cerdas meski resolusinya lebih rendah. |
| **Backend API** (`index.js`) | Baris 112: `const deviceStatus = status_kapasitas === 'error_slave_mati' ? 'error' : 'online';` | **(Opsional) Berikan notifikasi spesifik jika ESP32 Slave mati.** | Saat ini, jika Slave (Non-Organik) dimatikan, sistem akan mem-fallback status alat menjadi 'error' secara keseluruhan. Secara logika ini aman, namun akan lebih sempurna jika ditambahkan indikator khusus di Web Dashboard (misalnya pesan *Toast* kuning) yang berbunyi "Peringatan: Tong Non-Organik Offline", agar pengguna tidak mengira alat utamanya rusak. |
| **Web Dashboard** (`index.html`) | Baris 713: Tampilan *Popup* Peta GPS Leaflet | **Tampilan Popup Marker di Peta GPS harus di-update agar menampilkan 2 bar kapasitas (Organik & Non-Organik).** | Saat ini, saat Anda mengklik ikon keranjang sampah di Peta GPS, *popup* yang muncul hanya menampilkan 1 baris teks "Kapasitas". Idealnya, *popup* di Peta juga harus menampilkan 2 angka kapasitas (Organik & Non-Organik) persis seperti yang ada di Kartu Alat utama. |

> [!TIP]
> **Rekomendasi Utama:** Perbaikan pada bagian `master.ino` dan `slave.ino` terkait ukuran sentimeter ultrasonik adalah **Wajib (Prioritas Tinggi)** sebelum Anda melakukan presentasi sidang, agar persentase di Web tidak meleset. Perbaikan pada bagian lainnya bersifat *Opsional* (Bisa dilakukan nanti untuk penyempurnaan).

Silakan baca tabel di atas. Jika Anda setuju untuk mengeksekusi perbaikan-perbaikan tersebut sekarang, Anda tinggal memberitahu saya dan saya akan langsung merombaknya untuk Anda! 🛠️
