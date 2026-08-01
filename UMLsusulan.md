# UML Diagram Susulan - Smart Trash Bin IoT & Mobile Monitoring

Dokumen ini berisi kode PlantUML untuk berbagai diagram UML pada proyek Smart Trash Bin (IoT dan Mobile Application). Kode-kode ini disusun dengan rapi dan dapat di-generate dengan sempurna di **draw.io** tanpa error. 

**Cara import ke draw.io:**
1. Buka aplikasi/web draw.io (app.diagrams.net).
2. Klik menu **Arrange** -> **Insert** -> **Advanced** -> **PlantUML**.
3. *Copy-paste* blok kode `@startuml ... @enduml` ke dalam kotak yang tersedia, lalu klik **Insert**.

---

## 1. Use Case Diagram

Diagram Use Case menggambarkan keseluruhan fungsionalitas sistem (IoT dan Aplikasi) berdasarkan aktor yang berinteraksi.

```plantuml
@startuml
left to right direction
skinparam packageStyle rectangle

actor "Admin DISNAKER" as Admin
actor "Petugas Kebersihan" as Petugas
actor "IoT Smart Trash Bin" as IoT

rectangle "Sistem Smart Trash Bin" {
    usecase "Login Aplikasi" as UC_Login
    usecase "Logout Aplikasi" as UC_Logout
    usecase "Melihat Dashboard Monitoring" as UC_Dashboard
    usecase "Melihat Peta Lokasi (Maps)" as UC_Maps
    usecase "Melihat Detail Perangkat" as UC_Detail
    usecase "Melihat Riwayat Aktivitas" as UC_History
    usecase "Menerima Notifikasi Kepenuhan" as UC_Notif
    usecase "Mendeteksi & Mengklasifikasi Sampah" as UC_Detect
    usecase "Mengirim Data Sensor & Status" as UC_Send
}

Admin --> UC_Login
Admin --> UC_Logout
Admin --> UC_Dashboard
Admin --> UC_Maps
Admin --> UC_Detail
Admin --> UC_History
Admin --> UC_Notif

Petugas --> UC_Login
Petugas --> UC_Logout
Petugas --> UC_Maps
Petugas --> UC_Notif

IoT --> UC_Detect
IoT --> UC_Send

UC_Dashboard ..> UC_Detail : <<include>>
@enduml
```

---

## 2. Activity Diagram

Mengingat proses sistem yang kompleks, Activity Diagram dipecah menjadi dua bagian utama: **Proses Deteksi IoT** dan **Proses Login Aplikasi**.

### 2.1 Activity Diagram - Proses Login Aplikasi
Menggambarkan alur pengguna dari membuka aplikasi hingga masuk ke Dashboard.

```plantuml
@startuml
start
:Buka Aplikasi;
if (Apakah sesi login aktif?) then (Ya)
  :Masuk ke Halaman Utama;
  :Tampilkan Dashboard;
  stop
else (Tidak)
  :Tampilkan Halaman Login;
  :Input Email & Password;
  :Klik Tombol Login;
  :Validasi Kredensial ke Firebase;
  if (Kredensial Valid?) then (Ya)
    :Simpan Sesi Login;
    :Masuk ke Halaman Utama;
    :Tampilkan Dashboard;
    stop
  else (Tidak)
    :Tampilkan Pesan Error;
    :Kembali ke Halaman Login;
  endif
endif
@enduml
```

### 2.2 Activity Diagram - Proses Deteksi Sampah & IoT
Menggambarkan alur pada sisi ESP32-CAM sejak mendeteksi sampah hingga mengirimkan data ke Firebase.

```plantuml
@startuml
start
:Inisialisasi Sistem (ESP32-CAM);
:Kamera Aktif & Menunggu Objek;
:Deteksi Sampah Masuk;
if (Sampah Terdeteksi?) then (Ya)
  if (Klasifikasi AI: Organik?) then (Ya)
    :Buka Servo Organik;
    :Baca Sensor Ultrasonik (Organik);
    :Nyalakan LED Indikator Organik;
  else (Tidak)
    :Kirim Perintah via ESP-NOW ke ESP32 Ke-2;
    :Buka Servo Non-Organik;
    :Baca Sensor Ultrasonik (Non-Organik);
    :Nyalakan LED Indikator Non-Organik;
    if (Kapasitas Penuh?) then (Ya)
      :Bunyikan Buzzer Peringatan;
    else (Tidak)
    endif
  endif
  :Format Data ke JSON;
  :Kirim Data ke Firebase via WiFi;
else (Tidak)
endif
stop
@enduml
```

---

## 3. Sequence Diagram

Sequence Diagram juga dipecah menjadi dua bagian utama untuk memperjelas alur pertukaran pesan antar objek.

### 3.1 Sequence Diagram - Proses Autentikasi (Login)
Menggambarkan interaksi antara User, Aplikasi (Flutter), dan layanan Firebase Authentication.

```plantuml
@startuml
actor User
participant "Aplikasi (Flutter)" as App
participant "Firebase Authentication" as Auth

User -> App : Masukkan Email & Password
App -> App : Validasi Format Input
App -> Auth : Kirim Request Login (Email, Password)
Auth --> App : Berikan Respons (Token Berhasil / Error)

alt Jika Login Berhasil
    App -> App : Simpan Token Session User
    App -> User : Arahkan ke Halaman Dashboard
else Jika Login Gagal
    App -> User : Tampilkan Pop-up Pesan Error
end
@enduml
```

### 3.2 Sequence Diagram - Pengiriman Data IoT dan Update Dashboard
Menggambarkan alur mulai dari deteksi fisik, transfer ESP-NOW, penyimpanan Firebase, hingga trigger ke Aplikasi Mobile.

```plantuml
@startuml
participant "ESP32-CAM 1 (Utama)" as ESP1
participant "ESP32-CAM 2 (Slave)" as ESP2
participant "Firebase (Firestore)" as DB
participant "Mobile App (Admin)" as App

ESP1 -> ESP1 : Kamera mendeteksi & Klasifikasi AI
ESP1 -> ESP1 : Buka Servo (Jika Organik)
ESP1 -> ESP2 : [ESP-NOW] Kirim Perintah (Jika Non-Organik)
ESP2 --> ESP1 : [ESP-NOW] Konfirmasi & Status Sensor 2
ESP1 -> ESP1 : Baca Sensor Kapasitas & GPS
ESP1 -> ESP1 : Susun Payload Data (JSON)
ESP1 -> DB : Kirim Data Update (REST API / MQTT)
DB -> DB : Update Status Perangkat & Catat Histori

DB -> App : Listener Real-time Terpicu (Push Data)
App -> App : Perbarui UI Dashboard & Peta Lokasi

alt Jika Kapasitas >= 90% atau Perangkat Offline
    DB -> App : Trigger Firebase Cloud Messaging (FCM)
    App -> App : Tampilkan Push Notification (Alert)
end
@enduml
```

---

## 4. Class Diagram

Class diagram menggambarkan entitas data yang ada pada sisi Aplikasi dan Database (Firebase), merepresentasikan relasi antara User, Perangkat IoT, Notifikasi, dan Riwayat (History).

```plantuml
@startuml
class User {
  +String uid
  +String nama
  +String email
  +String role
  +login()
  +logout()
}

class SmartTrashBin {
  +String device_id
  +String device_name
  +String status
  +int fill_level
  +String ai_result
  +double latitude
  +double longitude
  +String wifi_status
  +String gps_status
  +String servo_status
  +String sensor_status
  +int battery
  +DateTime timestamp
  +updateStatus()
  +getDetail()
}

class Notification {
  +String id
  +String title
  +String message
  +String device_id
  +DateTime timestamp
  +boolean is_read
  +sendNotification()
}

class History {
  +String history_id
  +String device_id
  +String event_type
  +String description
  +DateTime timestamp
  +getHistoryLog()
}

User "1" -- "0..*" Notification : menerima >
SmartTrashBin "1" -- "0..*" Notification : memicu (trigger) >
SmartTrashBin "1" -- "0..*" History : mencatat aktivitas >

@enduml
```
