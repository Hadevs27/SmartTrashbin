PRODUCT REQUIREMENTS DOCUMENT (PRD)
Smart Trash Bin Berbasis IoT dengan Klasifikasi Sampah Organik dan Non-Organik Menggunakan AI
1. Informasi Dokumen
Komponen	Keterangan
Nama Produk	Smart Trash Bin
Jenis Produk	Sistem berbasis IoT dan AI
Platform	ESP32-CAM, sensor, cloud database, mobile app
Ruang Lingkup	Klasifikasi sampah, monitoring kepenuhan, monitoring lokasi, pengiriman data real-time
Versi Dokumen	1.0
2. Latar Belakang

Pengelolaan sampah yang belum terstruktur sering menimbulkan permasalahan berupa pencampuran jenis sampah, keterlambatan pengangkutan, serta tidak adanya informasi mengenai kapasitas tempat sampah. Kondisi tersebut mendorong perlunya sistem tempat sampah cerdas yang mampu melakukan identifikasi jenis sampah secara otomatis, memantau tingkat kepenuhan, serta menyediakan informasi lokasi perangkat secara real-time.

Melalui penerapan teknologi Internet of Things (IoT) dan Artificial Intelligence (AI), sistem Smart Trash Bin dirancang untuk mendukung proses pemilahan sampah organik dan non-organik secara lebih efisien. Sistem ini juga dilengkapi dengan sensor kepenuhan, GPS, serta konektivitas internet agar data dapat ditampilkan pada aplikasi mobile.

3. Tujuan Produk

Produk ini dikembangkan dengan tujuan sebagai berikut:

Mendeteksi dan mengklasifikasikan sampah ke dalam kategori organik dan non-organik secara otomatis.
Mengotomatisasi mekanisme buka-tutup tong sampah menggunakan aktuator servo.
Memantau tingkat kepenuhan tong sampah secara berkala.
Menyediakan informasi lokasi perangkat melalui modul GPS.
Mengirimkan data kondisi perangkat ke cloud database untuk kebutuhan monitoring.
Menjadi prototype sistem IoT dan AI yang dapat digunakan sebagai implementasi skripsi.
4. Deskripsi Produk

Smart Trash Bin merupakan sistem tempat sampah cerdas yang bekerja dengan memanfaatkan kamera ESP32-CAM sebagai perangkat akuisisi gambar, model AI sebagai pengklasifikasi jenis sampah, sensor ultrasonik sebagai pendeteksi kepenuhan, serta modul GPS sebagai penentu lokasi perangkat. Seluruh data yang dihasilkan dikirimkan melalui koneksi Wi-Fi ke cloud database agar dapat diakses oleh aplikasi mobile.

Sistem dirancang untuk mendukung dua tong sampah, yaitu tong organik dan tong non-organik. Ketika sampah terdeteksi, sistem akan menentukan jenis sampah dan mengarahkan proses pembuangan ke tong yang sesuai. Setelah sampah masuk, sensor ultrasonik akan mengukur sisa ruang dalam tong untuk menentukan tingkat kepenuhan.

5. Ruang Lingkup Produk
5.1 Fitur yang Termasuk
Klasifikasi sampah organik dan non-organik menggunakan AI.
Pembukaan tutup tong secara otomatis menggunakan servo.
Pengukuran tingkat kepenuhan tong dengan sensor ultrasonik.
Monitoring lokasi perangkat menggunakan GPS.
Pengiriman data ke cloud database.
Indikator visual dan audio sebagai penanda status perangkat.
Integrasi data dengan aplikasi mobile.
5.2 Fitur yang Tidak Termasuk
Pengangkutan sampah secara otomatis.
Pengolahan limbah lanjutan.
Klasifikasi lebih dari dua kategori sampah.
Manajemen pengguna tingkat lanjut pada sisi IoT.
Integrasi ke sistem industri skala besar.
6. Sasaran Pengguna
Pengguna	Kebutuhan Utama
Admin	Memantau status tong, kepenuhan, lokasi, dan hasil klasifikasi
Operator Lapangan	Mengetahui kondisi tong sebelum pengangkutan
Pengelola Lingkungan	Mendapatkan data monitoring sampah secara real-time
7. Kebutuhan Fungsional
Kode	Kebutuhan
FR-01	Sistem harus dapat menangkap gambar sampah menggunakan ESP32-CAM.
FR-02	Sistem harus dapat mengklasifikasikan sampah menjadi organik atau non-organik.
FR-03	Sistem harus dapat menggerakkan servo untuk membuka dan menutup tong.
FR-04	Sistem harus dapat membaca tingkat kepenuhan tong menggunakan sensor ultrasonik.
FR-05	Sistem harus dapat membaca koordinat lokasi menggunakan modul GPS.
FR-06	Sistem harus dapat mengirim data ke cloud database secara real-time.
FR-07	Sistem harus dapat menampilkan indikator visual status perangkat.
FR-08	Sistem harus dapat memberikan peringatan audio pada kondisi tertentu.
FR-09	Sistem harus dapat terhubung ke jaringan Wi-Fi.
FR-10	Sistem harus dapat mengirim status perangkat ke aplikasi mobile.
8. Kebutuhan Nonfungsional
Kode	Kebutuhan
NFR-01	Sistem harus memiliki waktu respons yang cepat untuk proses klasifikasi.
NFR-02	Sistem harus mampu berjalan stabil selama koneksi internet tersedia.
NFR-03	Sistem harus memiliki akurasi pembacaan sensor yang konsisten.
NFR-04	Sistem harus mudah dipahami dan dioperasikan.
NFR-05	Sistem harus memiliki struktur data yang rapi untuk integrasi dengan aplikasi mobile.
NFR-06	Sistem harus memungkinkan pengembangan lanjutan di masa mendatang.
9. Arsitektur Sistem
9.1 Komponen Utama
ESP32-CAM
Servo SG90
Sensor ultrasonik HC-SR04
GPS Neo-6M
Active buzzer
LED indikator lalu lintas
LM2596 step-down converter
Adaptor 5V
Breadboard dan jumper cable
9.2 Alur Kerja Sistem
Kamera ESP32-CAM menangkap objek sampah.
Model AI melakukan klasifikasi jenis sampah.
Servo membuka tutup tong sesuai kategori sampah.
Sampah masuk ke tong yang sesuai.
Sensor ultrasonik membaca tingkat kepenuhan tong.
GPS membaca lokasi perangkat.
Data dikirim ke cloud database.
Aplikasi mobile membaca dan menampilkan data tersebut.
10. Aturan Bisnis
Sampah yang terdeteksi sebagai organik diarahkan ke tong organik.
Sampah yang terdeteksi sebagai non-organik diarahkan ke tong non-organik.
Ketika tingkat kepenuhan melewati ambang batas tertentu, status berubah menjadi “hampir penuh” atau “penuh”.
Lokasi perangkat harus selalu tersedia selama modul GPS aktif.
Data terbaru harus tersimpan di database untuk kebutuhan monitoring.
Jika terjadi gangguan pada sensor atau koneksi, sistem harus menampilkan status error.
11. Struktur Data

Data yang dikirim oleh perangkat ke cloud database minimal mencakup:

ID perangkat
Jenis sampah terdeteksi
Persentase kepenuhan
Status tong
Latitude
Longitude
Status koneksi
Status sensor
Timestamp
Contoh Struktur Data
{
  "device_id": "smartbin_01",
  "ai_result": "organik",
  "fill_level": 72,
  "status": "normal",
  "location": {
    "lat": -6.178,
    "lng": 106.63
  },
  "connection": "online",
  "last_update": "2026-07-16 13:20:00"
}
12. Status Sistem
Status	Keterangan
Normal	Tong masih dalam kondisi aman
Hampir Penuh	Kepenuhan telah melewati batas waspada
Penuh	Tong telah mencapai kapasitas maksimum
Offline	Perangkat tidak terhubung ke jaringan
Error	Terdapat gangguan pada sensor atau perangkat
13. Indikator Sistem
Komponen	Fungsi
LED Hijau	Menunjukkan kondisi normal
LED Kuning	Menunjukkan tong hampir penuh
LED Merah	Menunjukkan tong penuh
Buzzer	Memberikan peringatan pada kondisi tertentu
14. Batasan Produk
Sistem hanya mengenali dua kategori sampah, yaitu organik dan non-organik.
Sistem dirancang untuk prototype, bukan implementasi industri skala besar.
Akurasi AI sangat bergantung pada kualitas dataset dan pencahayaan.
Modul GPS dapat mengalami penurunan akurasi pada area tertutup.
Sistem membutuhkan pasokan daya yang stabil untuk menjaga kinerja sensor dan aktuator.
15. Risiko Pengembangan
Risiko	Dampak
Dataset AI kurang beragam	Hasil klasifikasi menjadi kurang akurat
Koneksi internet tidak stabil	Data tidak dapat tersinkronisasi dengan baik
Daya listrik tidak stabil	Sistem dapat mengalami gangguan saat bekerja
Integrasi sensor tidak sinkron	Pembacaan data menjadi tidak konsisten
16. Kriteria Keberhasilan

Produk dinyatakan berhasil apabila:

Sistem mampu mengklasifikasikan sampah ke dalam dua kategori.
Servo dapat membuka dan menutup tong secara otomatis.
Sensor ultrasonik dapat membaca tingkat kepenuhan dengan baik.
GPS dapat mengirimkan data lokasi perangkat.
Data dapat tersimpan di cloud database.
Aplikasi mobile dapat menampilkan kondisi perangkat secara real-time.
Prototype dapat diuji dan digunakan sebagai bagian dari implementasi skripsi.
17. Prioritas Pengembangan
Prioritas	Fitur
Tinggi	Klasifikasi AI, servo, sensor kepenuhan, pengiriman data
Menengah	GPS, LED indikator, buzzer
Tambahan	OTA update, peningkatan model AI, diagnostik perangkat
18. Deliverables

Hasil akhir dari pengembangan PRD ini meliputi:

Prototype Smart Trash Bin berbasis IoT
Firmware ESP32-CAM
Model AI klasifikasi sampah
Integrasi sensor dan aktuator
Data monitoring pada cloud database
Sistem yang siap dihubungkan dengan aplikasi mobile
19. Kesimpulan PRD

Smart Trash Bin dirancang sebagai sistem tempat sampah cerdas berbasis IoT dan AI yang memiliki fungsi utama dalam klasifikasi sampah, monitoring kepenuhan, dan pelacakan lokasi perangkat. Dengan struktur yang terintegrasi, sistem ini diharapkan mampu mendukung proses pemilahan sampah yang lebih efisien serta menyediakan data monitoring yang akurat untuk kebutuhan pengelolaan lingkungan.