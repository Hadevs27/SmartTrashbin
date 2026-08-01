from reportlab.lib import colors
from reportlab.lib.enums import TA_CENTER, TA_LEFT
from reportlab.lib.pagesizes import A4, landscape
from reportlab.lib.styles import getSampleStyleSheet, ParagraphStyle
from reportlab.lib.units import cm
from reportlab.platypus import (
    SimpleDocTemplate, Paragraph, Spacer, Table, TableStyle, PageBreak,
    Flowable, KeepTogether
)
from reportlab.pdfbase.ttfonts import TTFont
from reportlab.pdfbase import pdfmetrics
from reportlab.graphics.shapes import Drawing, Rect, String, Line, Polygon, Circle
from reportlab.graphics import renderPDF
from pathlib import Path


ROOT = Path(__file__).resolve().parents[2]
OUT = ROOT / "output" / "pdf" / "PANDUAN.PDF"


def register_fonts():
    candidates = [
        Path("C:/Windows/Fonts/arial.ttf"),
        Path("C:/Windows/Fonts/calibri.ttf"),
    ]
    bold_candidates = [
        Path("C:/Windows/Fonts/arialbd.ttf"),
        Path("C:/Windows/Fonts/calibrib.ttf"),
    ]
    if candidates[0].exists() and bold_candidates[0].exists():
        pdfmetrics.registerFont(TTFont("DocFont", str(candidates[0])))
        pdfmetrics.registerFont(TTFont("DocFont-Bold", str(bold_candidates[0])))
    elif candidates[1].exists() and bold_candidates[1].exists():
        pdfmetrics.registerFont(TTFont("DocFont", str(candidates[1])))
        pdfmetrics.registerFont(TTFont("DocFont-Bold", str(bold_candidates[1])))
    else:
        return "Helvetica", "Helvetica-Bold"
    return "DocFont", "DocFont-Bold"


FONT, FONT_BOLD = register_fonts()


styles = getSampleStyleSheet()
styles.add(ParagraphStyle(
    name="TitleMain", fontName=FONT_BOLD, fontSize=24, leading=30,
    alignment=TA_CENTER, textColor=colors.HexColor("#163A5F"), spaceAfter=12
))
styles.add(ParagraphStyle(
    name="Subtitle", fontName=FONT, fontSize=11, leading=16,
    alignment=TA_CENTER, textColor=colors.HexColor("#40566D"), spaceAfter=18
))
styles.add(ParagraphStyle(
    name="Chapter", fontName=FONT_BOLD, fontSize=17, leading=22,
    textColor=colors.white, backColor=colors.HexColor("#163A5F"),
    borderPadding=(8, 10, 8), spaceBefore=10, spaceAfter=10
))
styles.add(ParagraphStyle(
    name="H2", fontName=FONT_BOLD, fontSize=12.5, leading=16,
    textColor=colors.HexColor("#1F4E79"), spaceBefore=8, spaceAfter=5
))
styles.add(ParagraphStyle(
    name="Body", fontName=FONT, fontSize=9.2, leading=13.2,
    textColor=colors.HexColor("#1F2933"), spaceAfter=5
))
styles.add(ParagraphStyle(
    name="Small", fontName=FONT, fontSize=8, leading=11,
    textColor=colors.HexColor("#334E68"), spaceAfter=3
))
styles.add(ParagraphStyle(
    name="TableHeader", fontName=FONT_BOLD, fontSize=8, leading=11,
    textColor=colors.white, spaceAfter=0
))
styles.add(ParagraphStyle(
    name="CodeBlock", fontName="Courier", fontSize=7.4, leading=9.3,
    textColor=colors.HexColor("#1B263B"), backColor=colors.HexColor("#F2F6FA"),
    borderColor=colors.HexColor("#D7E3EF"), borderWidth=0.5, borderPadding=6,
    spaceBefore=3, spaceAfter=6
))


def p(txt, style="Body"):
    return Paragraph(txt.replace("&", "&amp;"), styles[style])


def bullets(items):
    return [p(f"- {item}") for item in items]


def table(data, widths=None, font_size=8):
    rows = []
    for row_idx, row in enumerate(data):
        style = styles["TableHeader"] if row_idx == 0 else styles["Small"]
        rows.append([Paragraph(str(cell).replace("&", "&amp;"), style) for cell in row])
    t = Table(rows, colWidths=widths, repeatRows=1)
    t.setStyle(TableStyle([
        ("BACKGROUND", (0, 0), (-1, 0), colors.HexColor("#1F4E79")),
        ("TEXTCOLOR", (0, 0), (-1, 0), colors.white),
        ("FONTNAME", (0, 0), (-1, 0), FONT_BOLD),
        ("FONTNAME", (0, 1), (-1, -1), FONT),
        ("FONTSIZE", (0, 0), (-1, -1), font_size),
        ("GRID", (0, 0), (-1, -1), 0.35, colors.HexColor("#B8C7D6")),
        ("VALIGN", (0, 0), (-1, -1), "TOP"),
        ("ROWBACKGROUNDS", (0, 1), (-1, -1), [colors.white, colors.HexColor("#F6F9FC")]),
        ("LEFTPADDING", (0, 0), (-1, -1), 5),
        ("RIGHTPADDING", (0, 0), (-1, -1), 5),
        ("TOPPADDING", (0, 0), (-1, -1), 4),
        ("BOTTOMPADDING", (0, 0), (-1, -1), 4),
    ]))
    return t


class Diagram(Flowable):
    def __init__(self, kind):
        super().__init__()
        self.kind = kind
        self.width = 17 * cm
        self.height = 8.5 * cm if kind != "roadmap" else 9.5 * cm

    def draw_box(self, c, x, y, w, h, title, body, fill="#EAF4FF"):
        c.setFillColor(colors.HexColor(fill))
        c.setStrokeColor(colors.HexColor("#7AA7C7"))
        c.roundRect(x, y, w, h, 6, stroke=1, fill=1)
        c.setFillColor(colors.HexColor("#163A5F"))
        c.setFont(FONT_BOLD, 9)
        c.drawCentredString(x + w / 2, y + h - 14, title)
        c.setFillColor(colors.HexColor("#233D4D"))
        c.setFont(FONT, 7.2)
        for i, line in enumerate(body):
            c.drawCentredString(x + w / 2, y + h - 27 - i * 9, line)

    def arrow(self, c, x1, y1, x2, y2):
        c.setStrokeColor(colors.HexColor("#557A95"))
        c.setLineWidth(1.2)
        c.line(x1, y1, x2, y2)
        ang = 1 if x2 >= x1 else -1
        c.setFillColor(colors.HexColor("#557A95"))
        c.line(x2, y2, x2 - 7 * ang, y2 + 4)
        c.line(x2, y2, x2 - 7 * ang, y2 - 4)

    def draw(self):
        c = self.canv
        if self.kind == "architecture":
            y = 125; w = 80; h = 62
            xs = [10, 115, 220, 325, 430]
            labels = [
                ("Sensor", ["HC-SR04", "GPS", "Kamera"]),
                ("ESP32 Master", ["AI dummy", "Servo organik", "HTTP + ESP-NOW"]),
                ("ESP32 Slave", ["Servo non-organik", "Buzzer", "Balas status"]),
                ("Backend Vercel", ["/update-sampah", "/status", "/history"]),
                ("Neon + App", ["PostgreSQL", "Web dashboard", "Flutter app"]),
            ]
            for x, lab in zip(xs, labels):
                self.draw_box(c, x, y, w, h, lab[0], lab[1])
            for i in range(len(xs)-1):
                self.arrow(c, xs[i]+w, y+h/2, xs[i+1], y+h/2)
            self.draw_box(c, 145, 35, 260, 48, "Alur data utama", ["ESP32 mengirim JSON ke API", "API memperbarui tabel devices dan menulis history"], "#F1FFF5")
            self.arrow(c, 365, 125, 330, 83)
        elif self.kind == "wiring":
            self.draw_box(c, 20, 130, 210, 70, "Papan 1 - Master ESP32-CAM", ["GPIO14 Servo organik", "GPIO15 TRIG, GPIO12 ECHO", "GPIO13 GPS TX, GPIO2/4 LED"], "#FFF7E6")
            self.draw_box(c, 300, 130, 210, 70, "Papan 2 - Slave ESP32-CAM", ["GPIO14 Servo non-organik", "GPIO15 TRIG, GPIO12 ECHO", "GPIO13 Buzzer, GPIO2/4 LED"], "#F1FFF5")
            self.draw_box(c, 155, 35, 220, 54, "Power wajib stabil", ["5V ke sensor/servo/modul", "Semua GND harus common ground", "Gunakan LM2596 5V minimal 3A"], "#EAF4FF")
            self.arrow(c, 125, 130, 205, 89)
            self.arrow(c, 405, 130, 325, 89)
        else:
            steps = [
                ("1", "Database", "Buat tabel dan data awal"),
                ("2", "Backend", "Jalankan API dan deploy Vercel"),
                ("3", "Firmware", "Set WiFi, MAC ESP-NOW, upload"),
                ("4", "Aplikasi", "Flutter run/build APK"),
                ("5", "Uji integrasi", "Sensor sampai dashboard"),
            ]
            x = 20
            for no, title, body in steps:
                c.setFillColor(colors.HexColor("#1F4E79"))
                c.circle(x + 20, 160, 16, fill=1, stroke=0)
                c.setFillColor(colors.white); c.setFont(FONT_BOLD, 12); c.drawCentredString(x+20, 156, no)
                self.draw_box(c, x, 70, 92, 58, title, [body], "#F6F9FC")
                if no != "5":
                    self.arrow(c, x+40, 160, x+100, 160)
                x += 105


def add_chapter(story, title):
    story.append(Paragraph(title, styles["Chapter"]))


def page_num(canvas, doc):
    canvas.saveState()
    canvas.setFont(FONT, 8)
    canvas.setFillColor(colors.HexColor("#6B7C8F"))
    canvas.drawString(1.5 * cm, 1 * cm, "Panduan Penyelesaian Project Smart Trash Bin")
    canvas.drawRightString(A4[0] - 1.5 * cm, 1 * cm, f"Halaman {doc.page}")
    canvas.restoreState()


def build():
    doc = SimpleDocTemplate(
        str(OUT), pagesize=A4, rightMargin=1.45*cm, leftMargin=1.45*cm,
        topMargin=1.35*cm, bottomMargin=1.45*cm
    )
    story = []

    story.append(Spacer(1, 2.2*cm))
    story.append(p("PANDUAN LENGKAP PENYELESAIAN PROJECT", "TitleMain"))
    story.append(p("Smart Trash Bin IoT Berbasis ESP32-CAM, Backend Vercel/Neon, dan Aplikasi Flutter", "Subtitle"))
    story.append(Diagram("architecture"))
    story.append(Spacer(1, 0.4*cm))
    story.append(p("Dokumen ini dibuat berdasarkan pemeriksaan folder project D:\\0-Projekorang\\ASEPHERMAWAN. Fokusnya adalah tata cara menyelesaikan project dari kondisi kode yang ada saat ini sampai siap diuji sebagai prototype.", "Body"))
    story.append(PageBreak())

    add_chapter(story, "BAB 1 - Gambaran Umum Project")
    story += bullets([
        "Firmware: folder firmware/master dan firmware/slave untuk dua ESP32-CAM.",
        "Backend: folder api-backend berisi Express.js, endpoint monitoring, WiFi manager, dan OTA firmware.",
        "Database: Neon PostgreSQL. Kode aktual tidak memakai Firebase walaupun PRD lama masih menyebut Firebase.",
        "Aplikasi: folder smart_trash_bin_app berisi Flutter Android/desktop dengan polling data setiap 5 detik.",
        "Dashboard web: api-backend/public dan smart_trash_bin_app/web berisi dashboard berbasis browser.",
    ])
    story.append(Diagram("roadmap"))
    story.append(p("Urutan penyelesaian yang disarankan: rapikan database, jalankan backend lokal, verifikasi API, upload firmware tanpa kamera, aktifkan kamera, jalankan aplikasi Flutter, lalu lakukan uji integrasi penuh.", "Body"))

    add_chapter(story, "BAB 2 - Struktur Folder dan Fungsi File")
    story.append(table([
        ["Lokasi", "Fungsi", "Catatan penting"],
        ["firmware/master/master.ino", "Otak sistem: WiFi, kamera, GPS, sensor organik, servo organik, ESP-NOW, HTTP ke backend", "SLAVE_MAC masih FF:FF:FF:FF:FF:FF dan harus diganti MAC slave asli."],
        ["firmware/slave/slave.ino", "Papan non-organik: menerima OPEN_NONORG, menggerakkan servo, membaca sensor, buzzer, balas status", "masterAddress masih FF:FF:FF:FF:FF:FF dan harus diganti MAC master asli."],
        ["api-backend/index.js", "REST API Express untuk status, history, WiFi scan, WiFi connect, OTA", "DATABASE_URL sebaiknya dipindah ke environment variable, jangan hardcode credential."],
        ["api-backend/public", "Dashboard web monitoring", "Mengarah ke https://backend-iot-asep.vercel.app."],
        ["smart_trash_bin_app/lib", "Aplikasi Flutter monitoring mobile", "Repository langsung konek ke Neon PostgreSQL."],
        ["panduan_upload_esp32.md dan jalankabel.md", "Panduan awal upload dan wiring", "Dipakai sebagai dasar, ditulis ulang lebih sistematis di dokumen ini."],
    ], [4.0*cm, 6.0*cm, 6.4*cm]))

    add_chapter(story, "BAB 3 - Arsitektur Sistem")
    story.append(Diagram("architecture"))
    story += bullets([
        "Master membaca kamera, GPS, ultrasonik organik, lalu mengirim data ke API /update-sampah.",
        "Jika hasil AI adalah non-organik, master mengirim perintah OPEN_NONORG ke slave melalui ESP-NOW.",
        "Slave membuka servo non-organik, membaca kapasitas, lalu mengirim STATUS_UPDATE kembali ke master.",
        "Backend memperbarui tabel devices dan menambahkan catatan di tabel history.",
        "Aplikasi Flutter dan dashboard web membaca data dari Neon/API untuk ditampilkan ke pengguna.",
    ])

    add_chapter(story, "BAB 4 - Menyiapkan Database Neon")
    story.append(p("Buat database PostgreSQL di Neon, lalu jalankan schema berikut di SQL Editor. Sesuaikan password admin bila diperlukan.", "Body"))
    schema = """CREATE TABLE IF NOT EXISTS users (
  id SERIAL PRIMARY KEY,
  email VARCHAR(120) UNIQUE NOT NULL,
  password_hash VARCHAR(120) NOT NULL,
  role VARCHAR(40) DEFAULT 'admin'
);

CREATE TABLE IF NOT EXISTS devices (
  device_id VARCHAR(50) PRIMARY KEY,
  status VARCHAR(20) DEFAULT 'offline',
  ai_result VARCHAR(40) DEFAULT '-',
  fill_level INTEGER DEFAULT 0,
  latitude DOUBLE PRECISION DEFAULT 0,
  longitude DOUBLE PRECISION DEFAULT 0,
  servo VARCHAR(30) DEFAULT 'normal',
  sensor VARCHAR(30) DEFAULT 'normal',
  wifi VARCHAR(30) DEFAULT 'connected',
  gps VARCHAR(30) DEFAULT 'active',
  battery INTEGER DEFAULT 100,
  last_update TIMESTAMP DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS history (
  id SERIAL PRIMARY KEY,
  device_id VARCHAR(50),
  event_description TEXT,
  event_type VARCHAR(30) DEFAULT 'info',
  created_at TIMESTAMP DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS firmwares (
  id SERIAL PRIMARY KEY,
  version VARCHAR(50),
  file_data BYTEA,
  uploaded_at TIMESTAMP DEFAULT NOW()
);

INSERT INTO users (email, password_hash, role)
VALUES ('admin@disnaker.tangerangkab.go.id', 'admin123', 'admin')
ON CONFLICT (email) DO NOTHING;

INSERT INTO devices (device_id, status, ai_result, fill_level)
VALUES ('smartbin_01', 'offline', '-', 0)
ON CONFLICT (device_id) DO NOTHING;"""
    story.append(Paragraph(schema.replace("&", "&amp;").replace("\n", "<br/>"), styles["CodeBlock"]))
    story.append(p("Catatan keamanan: kode saat ini membandingkan password langsung dengan kolom password_hash. Untuk prototype boleh dipakai, tetapi untuk produksi wajib gunakan hashing seperti bcrypt dan jangan taruh kredensial database di kode Flutter atau index.js.", "Body"))

    add_chapter(story, "BAB 5 - Menjalankan Backend API")
    story += bullets([
        "Masuk ke folder api-backend.",
        "Jalankan npm install jika node_modules belum ada.",
        "Buat file .env berisi DATABASE_URL=postgresql://... dari Neon.",
        "Jalankan npm start.",
        "Buka http://localhost:3000/status untuk memastikan API hidup.",
    ])
    story.append(Paragraph("cd api-backend<br/>npm install<br/>$env:DATABASE_URL='postgresql://USER:PASSWORD@HOST/neondb?sslmode=require'<br/>npm start", styles["CodeBlock"]))
    story.append(table([
        ["Endpoint", "Metode", "Fungsi"],
        ["/status", "GET", "Mengambil daftar perangkat dari tabel devices."],
        ["/history?limit=50", "GET", "Mengambil riwayat event terbaru."],
        ["/update-sampah", "POST", "Menerima JSON dari ESP32 dan memperbarui devices/history."],
        ["/scan-wifi", "POST", "Membuat perintah scan WiFi untuk ESP32."],
        ["/pending-command/:device_id", "GET", "Dipolling ESP32 untuk mengambil perintah pending."],
        ["/upload-firmware", "POST", "Upload firmware .bin untuk OTA."],
    ], [4.2*cm, 2.2*cm, 9.8*cm]))

    add_chapter(story, "BAB 6 - Wiring Hardware")
    story.append(Diagram("wiring"))
    story.append(table([
        ["Papan", "Komponen", "Pin komponen", "Pin ESP32-CAM"],
        ["Master", "Servo organik", "Signal/VCC/GND", "GPIO14 / 5V / GND"],
        ["Master", "HC-SR04", "TRIG/ECHO/VCC/GND", "GPIO15 / GPIO12 / 5V / GND"],
        ["Master", "GPS NEO-6M", "TX/RX/VCC/GND", "GPIO13 / kosong / 5V / GND"],
        ["Master", "LED", "Merah/Hijau/GND", "GPIO2 / GPIO4 / GND"],
        ["Slave", "Servo non-organik", "Signal/VCC/GND", "GPIO14 / 5V / GND"],
        ["Slave", "HC-SR04", "TRIG/ECHO/VCC/GND", "GPIO15 / GPIO12 / 5V / GND"],
        ["Slave", "Buzzer", "+ / -", "GPIO13 / GND"],
        ["Slave", "LED", "Merah/Hijau/GND", "GPIO2 / GPIO4 / GND"],
    ], [2.2*cm, 4.0*cm, 4.2*cm, 5.8*cm]))
    story.append(p("Aturan wajib: cabut daya saat merakit, satukan semua GND, gunakan 5V stabil dari LM2596, dan hindari memberi beban servo langsung dari pin 3.3V.", "Body"))

    add_chapter(story, "BAB 7 - Menyiapkan Firmware ESP32")
    story += bullets([
        "Install Arduino IDE dan board ESP32.",
        "Install library: ESP32Servo, TinyGPSPlus, ArduinoJson. Library WiFi, HTTPClient, HTTPUpdate, esp_now, dan esp_camera berasal dari core ESP32.",
        "Buka firmware/master/master.ino dan firmware/slave/slave.ino.",
        "Ganti WIFI_SSID dan WIFI_PASS di master sesuai WiFi lokasi.",
        "Cari MAC address master dan slave melalui Serial Monitor, lalu ganti SLAVE_MAC di master dan masterAddress di slave.",
        "Untuk upload ESP32-CAM: hubungkan IO0 ke GND, tekan RESET, klik Upload, tunggu selesai, cabut IO0-GND, tekan RESET lagi.",
    ])
    story.append(table([
        ["Parameter", "File", "Nilai saat ini", "Yang harus dilakukan"],
        ["WIFI_SSID", "master.ino", "iotasep", "Ganti sesuai SSID WiFi."],
        ["WIFI_PASS", "master.ino", "12345678", "Ganti sesuai password WiFi."],
        ["API_BASE", "master.ino", "https://backend-iot-asep.vercel.app", "Biarkan jika deploy Vercel sudah benar, ganti jika backend baru."],
        ["SLAVE_MAC", "master.ino", "FF:FF:FF:FF:FF:FF", "Ganti MAC address slave asli."],
        ["masterAddress", "slave.ino", "FF:FF:FF:FF:FF:FF", "Ganti MAC address master asli."],
    ], [3.2*cm, 3.2*cm, 4.4*cm, 5.4*cm]))
    story.append(p("Upload master disarankan dua sesi: pertama matikan sementara initCamera() untuk membuktikan WiFi dan HTTP berhasil; setelah stabil, aktifkan kembali initCamera(). Jika muncul boot loop saat kamera aktif, fokus ke daya: kabel lebih tebal, 5V stabil, dan kapasitor 100uF sampai 470uF di jalur 5V-GND.", "Body"))

    add_chapter(story, "BAB 8 - Menjalankan Aplikasi Flutter")
    story += bullets([
        "Masuk ke folder smart_trash_bin_app.",
        "Jalankan flutter pub get.",
        "Pastikan lib/config/database_config.dart sesuai detail Neon.",
        "Untuk HP Android, aktifkan Developer Options dan USB Debugging, lalu jalankan flutter run.",
        "Untuk membuat APK release, jalankan flutter build apk --release.",
        "Akun awal: admin@disnaker.tangerangkab.go.id dengan password admin123, sesuai data users di database.",
    ])
    story.append(Paragraph("cd smart_trash_bin_app<br/>flutter pub get<br/>flutter run<br/>flutter build apk --release", styles["CodeBlock"]))
    story.append(p("Catatan desain teknis: aplikasi Flutter saat ini langsung membuka koneksi PostgreSQL dari client. Untuk prototype skripsi ini bisa diuji, tetapi arsitektur yang lebih aman adalah Flutter membaca API backend, bukan langsung ke database.", "Body"))

    add_chapter(story, "BAB 9 - Uji Integrasi End-to-End")
    story.append(table([
        ["Urutan", "Yang diuji", "Tanda berhasil"],
        ["1", "Database", "SELECT * FROM devices menampilkan smartbin_01."],
        ["2", "Backend", "GET /status mengembalikan JSON array."],
        ["3", "POST dummy", "/update-sampah mengembalikan status success dan history bertambah."],
        ["4", "Firmware master", "Serial Monitor menampilkan WiFi Connected dan HTTP 200."],
        ["5", "ESP-NOW", "Master berhasil mengirim OPEN_NONORG dan menerima STATUS_UPDATE dari slave."],
        ["6", "Dashboard web", "Kartu perangkat berubah setelah data ESP32 masuk."],
        ["7", "Flutter", "Dashboard, monitoring, history, maps, profil dapat dibuka."],
    ], [1.7*cm, 5.4*cm, 9.4*cm]))
    story.append(Paragraph('curl -X POST https://backend-iot-asep.vercel.app/update-sampah -H "Content-Type: application/json" -d "{\\"device_id\\":\\"smartbin_01\\",\\"jenis_tong\\":\\"organik\\",\\"status_kapasitas\\":\\"normal\\",\\"persentase_isi\\":42,\\"lokasi_gps\\":{\\"lat\\":-6.178,\\"lng\\":106.63}}"', styles["CodeBlock"]))

    add_chapter(story, "BAB 10 - Checklist Penyelesaian Project")
    story.append(table([
        ["Area", "Checklist selesai"],
        ["Database", "Tabel users, devices, history, wifi_networks, device_commands, firmwares tersedia; data awal smartbin_01 ada."],
        ["Backend", "DATABASE_URL memakai environment variable; API /status, /history, /update-sampah berhasil; deploy Vercel aktif."],
        ["Firmware", "WiFi benar; MAC address ESP-NOW diganti; upload master dan slave sukses; Serial Monitor tidak boot loop."],
        ["Hardware", "Servo bergerak; sensor membaca jarak; LED berubah; buzzer aktif saat penuh; GPS lock bila di area terbuka."],
        ["Aplikasi", "Login berhasil; dashboard menampilkan data; notifikasi penuh muncul; maps menampilkan marker saat koordinat valid."],
        ["Dokumentasi", "Foto alat, video demo, screenshot dashboard, hasil uji sensor, dan source code siap dilampirkan."],
    ], [3.0*cm, 13.4*cm]))

    add_chapter(story, "BAB 11 - Troubleshooting")
    story.append(table([
        ["Masalah", "Penyebab paling mungkin", "Solusi"],
        ["Failed to connect to ESP32", "IO0 belum ke GND atau reset belum ditekan", "Pasang IO0-GND, tekan RESET, upload ulang."],
        ["Boot loop saat kamera aktif", "Daya turun ketika kamera menyala", "Gunakan adaptor/LM2596 5V stabil, kabel lebih tebal, kapasitor 100uF-470uF."],
        ["HTTP gagal", "WiFi salah, internet mati, API_BASE salah", "Cek Serial Monitor, buka /status di browser, pastikan WiFi punya internet."],
        ["Data tidak berubah", "device_id tidak ada di tabel devices atau UPDATE tidak menemukan row", "Pastikan smartbin_01 ada di tabel devices."],
        ["ESP-NOW gagal", "MAC masih broadcast atau channel WiFi beda", "Ganti MAC asli dan samakan channel seperti logika slave.ino."],
        ["Login Flutter gagal", "Data users belum ada atau credential DB salah", "Insert user admin dan cek database_config.dart."],
        ["Maps kosong", "GPS belum lock atau latitude/longitude masih 0", "Uji GPS di luar ruangan dan tunggu beberapa menit."],
    ], [4.0*cm, 5.6*cm, 6.8*cm]))

    add_chapter(story, "BAB 12 - Catatan Revisi yang Disarankan")
    story += bullets([
        "Pindahkan credential Neon dari kode ke .env pada backend. Jangan simpan password database di aplikasi mobile untuk versi produksi.",
        "Samakan nama field waktu: backend memakai last_update/created_at, beberapa UI web membaca timestamp. Pilih satu standar agar tampilan waktu konsisten.",
        "Tambahkan endpoint login di backend supaya Flutter tidak perlu konek langsung ke PostgreSQL.",
        "Tambahkan endpoint mobile untuk /status dan /history, lalu ubah repository Flutter agar memakai HTTP.",
        "Ganti AI dummy random(0, 2) dengan model klasifikasi yang sebenarnya saat dataset dan model sudah siap.",
        "Tambahkan script schema SQL resmi di repo, misalnya api-backend/neon_schema.sql.",
    ])
    story.append(p("Dengan checklist di atas, project dapat diselesaikan secara bertahap: alat fisik stabil dulu, data masuk ke database, dashboard membaca data, lalu aplikasi mobile diuji pada HP Android.", "Body"))

    doc.build(story, onFirstPage=page_num, onLaterPages=page_num)


if __name__ == "__main__":
    build()
    print(OUT)
