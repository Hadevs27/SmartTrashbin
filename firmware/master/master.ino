// ==========================================
// SMART TRASH BIN - MASTER FIRMWARE (ESP32-CAM)
// ==========================================
#include <WiFi.h>
#include <esp_now.h>        
#include <HTTPClient.h>
#include <HTTPUpdate.h>
#include <WiFiClientSecure.h>
#include <ArduinoJson.h>
#include <ESP32Servo.h>
#include <TinyGPSPlus.h>
#include "esp_camera.h"
#include <Preferences.h>

Preferences preferences;

// --- KONFIGURASI WIFI & API ---
char WIFI_SSID[64] = "iotasep";
char WIFI_PASS[64] = "12345678";
constexpr char API_BASE[]  = "https://backend-iot-asep.vercel.app";
constexpr char DEVICE_ID[] = "smartbin_01";

// --- MAC ADDRESS SLAVE ---
constexpr uint8_t SLAVE_MAC[] = {0xFF, 0xFF, 0xFF, 0xFF, 0xFF, 0xFF};

// --- PINOUT ESP32-CAM AI THINKER ---
constexpr int SERVO_PIN      = 14;
constexpr int TRIG_PIN       = 15;
constexpr int ECHO_PIN       = 12;
constexpr int GPS_RX_PIN     = 13;
constexpr int LED_RED_PIN    = 2;
constexpr int LED_GREEN_PIN  = 4;

// PINOUT CAMERA AI THINKER
#define PWDN_GPIO_NUM     32
#define RESET_GPIO_NUM    -1
#define XCLK_GPIO_NUM      0
#define SIOD_GPIO_NUM     26
#define SIOC_GPIO_NUM     27
#define Y9_GPIO_NUM       35
#define Y8_GPIO_NUM       34
#define Y7_GPIO_NUM       39
#define Y6_GPIO_NUM       36
#define Y5_GPIO_NUM       21
#define Y4_GPIO_NUM       19
#define Y3_GPIO_NUM       18
#define Y2_GPIO_NUM        5
#define VSYNC_GPIO_NUM    25
#define HREF_GPIO_NUM     23
#define PCLK_GPIO_NUM     22

// --- OBJEK GLOBAL ---
Servo servoOrganik;
TinyGPSPlus gps;
HardwareSerial gpsSerial(2);

// --- STATE VARIABEL ---
typedef struct struct_message {
    char cmd[20];
    int slave_fill_level;
    bool is_full;
} struct_message;

struct_message myData;
bool slaveFull = false;
int slaveFillLevel = 0;
volatile bool slaveReplied = false;
String pendingAction = ""; // <--- Variabel penyimpan tugas GPS

constexpr float BIN_HEIGHT = 22.0; // Tinggi maksimal (kosong)
constexpr float BIN_FULL_MARGIN = 4.0; // Jarak sensor ke sampah saat 100% penuh (jangan sampai mentok sensor)

unsigned long previousMillis = 0;
constexpr unsigned long INTERVAL_MS = 12000; // Siklus AI 12 detik agar stabil
unsigned long previousCommandPoll = 0;
bool isAutoMode = true; // Mode otomatis atau manual
constexpr unsigned long COMMAND_POLL_INTERVAL = 3000; // Poll command setiap 3 detik (SANGAT RESPONSIF & AMAN)

// ==========================================
// DEKLARASI FUNGSI
// ==========================================
void initWiFi();
bool connectWiFi();
void reconnectWiFi();
void initCamera();
void initESPNow();
void initGPS();
void initServo();
void initSensor();
void sendHTTP(const String& jenis, const String& status_kap, int persentase);
void readGPS();
int readUltrasonic();
void classifyTrashWithGemini();
void processOrganik();
void processNonOrganik();
bool checkInternet();
void setLED(bool red, bool green);
void pollAndExecuteCommand();
void scanAndSendWifi();
void switchWifi(const char* newSsid, const char* newPass);

// ==========================================
// CALLBACK ESP-NOW
// ==========================================
void OnDataRecv(const esp_now_recv_info_t * esp_now_info, const uint8_t *incomingData, int len) {
    memcpy(&myData, incomingData, sizeof(myData));
    Serial.printf("[ESP-NOW] Pesan dari Slave: %s\n", myData.cmd);
    
    if (strcmp(myData.cmd, "STATUS_UPDATE") == 0) {
        slaveFillLevel = myData.slave_fill_level;
        slaveFull = myData.is_full;
        slaveReplied = true;
        Serial.printf("[ESP-NOW] Non-Organik Kapasitas: %d%% | Status: %s\n", 
                      slaveFillLevel, slaveFull ? "Penuh" : "Aman");
    }
}

// ==========================================
// SETUP
// ==========================================
void setup() {
    Serial.begin(115200);
    Serial.println("\n[MASTER] Memulai Sistem SmartBin...");

    // Inisialisasi Memori Permanen (NVM) untuk menyimpan mode
    preferences.begin("smartbin", false);
    isAutoMode = preferences.getBool("isAutoMode", true); // Default ke true jika belum pernah diset
    Serial.printf("[INIT] Mode tersimpan: %s\n", isAutoMode ? "AUTO" : "MANUAL");
    Serial.println("=====================");
    Serial.println("SMART BIN MASTER");
    Serial.println("=====================");

    initSensor();
    initServo();
    initGPS();
    
    // Inisialisasi WiFi terlebih dahulu agar channel diset oleh Router
    initWiFi();
    checkInternet();
    
    // Inisialisasi Camera
    initCamera();

    // Inisialisasi ESP-NOW setelah WiFi
    initESPNow();

    Serial.println("[SYSTEM] Sistem Master Siap Beroperasi!");
}

// ==========================================
// LOOP
// ==========================================
void loop() {
    // 1. Baca GPS secara terus menerus (Non-Blocking)
    readGPS();
    
    // 2. Pantau koneksi WiFi
    reconnectWiFi();

    unsigned long currentMillis = millis();

    // 3. Poll perintah dari server setiap 10 detik
    if (currentMillis - previousCommandPoll >= COMMAND_POLL_INTERVAL) {
        previousCommandPoll = currentMillis;
        pollAndExecuteCommand();
    }

    // 4. Logika Utama (Eksekusi tiap interval JIKA mode Auto)
    if (isAutoMode) {
        if (currentMillis - previousMillis >= INTERVAL_MS) {
            previousMillis = currentMillis;
            
            // Eksekusi klasifikasi AI Gemini via Vercel menggunakan jepretan kamera real-time
            classifyTrashWithGemini();
            
            // GARANSI 100% GPS: Eksekusi pengiriman kapasitas/GPS hanya setelah 
            // fungsi AI selesai total dan memori RAM dibilas bersih!
            if (pendingAction != "") {
                delay(800); // Beri jeda 800ms agar LwIP benar-benar membuang sisa cache socket
                if (pendingAction == "ORGANIK") {
                    processOrganik();
                } else if (pendingAction == "NON-ORGANIK") {
                    processNonOrganik();
                }
                pendingAction = ""; // Reset setelah eksekusi selesai
            }
        }
    }
}

// ==========================================
// IMPLEMENTASI FUNGSI
// ==========================================

void initWiFi() {
    WiFi.mode(WIFI_STA);
    connectWiFi();
}

bool connectWiFi() {
    Serial.println("[WIFI] Connecting WiFi...");
    Serial.printf("[WIFI] SSID : %s\n", WIFI_SSID);
    
    WiFi.disconnect();
    WiFi.begin(WIFI_SSID, WIFI_PASS);
    
    unsigned long startAttemptTime = millis();
    int attempt = 1;
    
    // Timeout 30 detik
    while (WiFi.status() != WL_CONNECTED && millis() - startAttemptTime < 30000) {
        Serial.printf("[WIFI] Attempt %d...\n", attempt++);
        delay(1000); // Aman menggunakan delay disini karena masih di fase setup/reconnect (belum masuk loop utama)
    }

    if (WiFi.status() == WL_CONNECTED) {
        Serial.println("[WIFI] WiFi Connected!");
        Serial.print("[WIFI] IP   : "); Serial.println(WiFi.localIP());
        Serial.print("[WIFI] RSSI : "); Serial.println(WiFi.RSSI());
        Serial.print("[WIFI] MAC  : "); Serial.println(WiFi.macAddress());
        return true;
    } else {
        Serial.println("[WIFI] WiFi Failed! Alasan: Timeout 30 detik tercapai.");
        return false;
    }
}

void reconnectWiFi() {
    static unsigned long lastReconnectAttempt = 0;
    if (WiFi.status() != WL_CONNECTED) {
        unsigned long currentMillis = millis();
        // Coba koneksi ulang setiap 30 detik jika terputus
        if (currentMillis - lastReconnectAttempt >= 30000) {
            lastReconnectAttempt = currentMillis;
            Serial.println("[WIFI] Koneksi terputus! Mencoba menyambung kembali...");
            connectWiFi();
        }
    }
}

bool checkInternet() {
    if (WiFi.status() != WL_CONNECTED) return false;
    
    Serial.println("[NET] Memeriksa koneksi internet dengan PING HTTP GET...");
    HTTPClient http;
    // Menggunakan endpoint ringan Google untuk cek internet
    http.begin("http://clients3.google.com/generate_204"); 
    int httpCode = http.GET();
    http.end();
    
    if (httpCode == 204) {
        Serial.println("[NET] Internet Terhubung (OK).");
        return true;
    } else {
        Serial.printf("[NET] Internet Gagal / Bermasalah. Kode HTTP: %d\n", httpCode);
        return false;
    }
}

void initCamera() {
    Serial.println("[CAM] Menginisialisasi Kamera AI Thinker...");
    camera_config_t config;
    config.ledc_channel = LEDC_CHANNEL_0;
    config.ledc_timer = LEDC_TIMER_0;
    config.pin_d0 = Y2_GPIO_NUM;
    config.pin_d1 = Y3_GPIO_NUM;
    config.pin_d2 = Y4_GPIO_NUM;
    config.pin_d3 = Y5_GPIO_NUM;
    config.pin_d4 = Y6_GPIO_NUM;
    config.pin_d5 = Y7_GPIO_NUM;
    config.pin_d6 = Y8_GPIO_NUM;
    config.pin_d7 = Y9_GPIO_NUM;
    config.pin_xclk = XCLK_GPIO_NUM;
    config.pin_pclk = PCLK_GPIO_NUM;
    config.pin_vsync = VSYNC_GPIO_NUM;
    config.pin_href = HREF_GPIO_NUM;
    config.pin_sccb_sda = SIOD_GPIO_NUM;
    config.pin_sccb_scl = SIOC_GPIO_NUM;
    config.pin_pwdn = PWDN_GPIO_NUM;
    config.pin_reset = RESET_GPIO_NUM;
    config.xclk_freq_hz = 20000000;
    config.pixel_format = PIXFORMAT_JPEG;
    
    // Optimasi RAM: Gunakan resolusi lebih rendah jika PSRAM tidak tersedia
    if(psramFound()){
        config.frame_size = FRAMESIZE_SVGA; // Resolusi Tinggi (Lebih Ringan)
        config.jpeg_quality = 10;
        config.fb_count = 2;
        Serial.println("[CAM] PSRAM Terdeteksi. Menggunakan resolusi tinggi.");
    } else {
        config.frame_size = FRAMESIZE_SVGA; // Resolusi Rendah
        config.jpeg_quality = 12;
        config.fb_count = 1;
        Serial.println("[CAM] Peringatan: PSRAM tidak ditemukan! Menggunakan resolusi rendah.");
    }

    esp_err_t err = esp_camera_init(&config);
    if (err != ESP_OK) {
        Serial.printf("[CAM] Gagal inisialisasi kamera! Error Code: 0x%x\n", err);
        return;
    }
    Serial.println("[CAM] Kamera berhasil diinisialisasi.");
}

void initESPNow() {
    Serial.println("[ESPNOW] Menginisialisasi ESP-NOW...");
    if (esp_now_init() != ESP_OK) {
        Serial.println("[ESPNOW] Gagal inisialisasi ESP-NOW!");
        return;
    }
    esp_now_register_recv_cb(OnDataRecv);
    
    esp_now_peer_info_t peerInfo = {};
    memcpy(peerInfo.peer_addr, SLAVE_MAC, 6);
    peerInfo.channel = 0; // 0 = gunakan kanal WiFi saat ini (penting agar ESP-NOW tidak bentrok dengan WiFi STA)
    peerInfo.encrypt = false;
    
    if (esp_now_add_peer(&peerInfo) != ESP_OK) {
        Serial.println("[ESPNOW] Gagal menambahkan perangkat Slave!");
        return;
    }
    Serial.println("[ESPNOW] ESP-NOW Siap!");
}

void initSensor() {
    pinMode(TRIG_PIN, OUTPUT);
    pinMode(ECHO_PIN, INPUT);
    pinMode(LED_RED_PIN, OUTPUT);
    pinMode(LED_GREEN_PIN, OUTPUT);
    setLED(false, false);
    Serial.println("[SENSOR] Sensor Jarak & LED siap.");
}

void initServo() {
    servoOrganik.setPeriodHertz(50);
    servoOrganik.attach(SERVO_PIN, 500, 2400);
    servoOrganik.write(0); // Posisi tertutup
    Serial.println("[SERVO] Servo Organik siap.");
}

void initGPS() {
    gpsSerial.begin(9600, SERIAL_8N1, GPS_RX_PIN, -1);
    Serial.println("[GPS] Modul GPS NEO-6M siap pada port Serial2.");
}

void readGPS() {
    while (gpsSerial.available() > 0) {
        gps.encode(gpsSerial.read());
    }
}

int readUltrasonic() {
    digitalWrite(TRIG_PIN, LOW);
    delayMicroseconds(2);
    digitalWrite(TRIG_PIN, HIGH);
    delayMicroseconds(10);
    digitalWrite(TRIG_PIN, LOW);
    // Timeout 30ms agar tidak memblokir sistem (terutama GPS) terlalu lama saat tidak ada objek
    long duration = pulseIn(ECHO_PIN, HIGH, 30000); 
    if (duration == 0) return -1; // Timeout / Error
    return (duration * 0.034) / 2;
}

void setLED(bool red, bool green) {
    // FUNGSI LAMPU LED DIMATIKAN TOTAL UNTUK MENGHEMAT ARUS LISTRIK
    digitalWrite(LED_RED_PIN, LOW);
    digitalWrite(LED_GREEN_PIN, LOW);
}

void sendHTTP(const String& jenis, const String& status_kap, int persentase) {
    if (WiFi.status() != WL_CONNECTED) {
        Serial.println("[HTTP] Batal mengirim data. WiFi tidak terhubung.");
        return;
    }
    
    Serial.println("[HTTP] Menyiapkan pengiriman data ke server API...");

    delay(500); // <---- TAMBAHKAN BARIS INI DI SINI

    HTTPClient http;
    http.begin(String(API_BASE) + "/update-sampah");
    http.addHeader("Content-Type", "application/json");

    StaticJsonDocument<512> doc;
    
    // PISAHKAN IDENTITAS TONG DI DASHBOARD
    if (jenis == "organik") {
        doc["device_id"] = String(DEVICE_ID) + "_organik";
    } else if (jenis == "non-organik") {
        doc["device_id"] = String(DEVICE_ID) + "_non_organik";
    } else {
        doc["device_id"] = DEVICE_ID;
    }
    
    doc["jenis_tong"] = jenis;
    doc["status_kapasitas"] = status_kap;
    doc["persentase_isi"] = persentase;
    
    JsonObject loc = doc.createNestedObject("lokasi_gps");
    
    if (gps.location.isValid()) {
        loc["lat"] = gps.location.lat();
        loc["lng"] = gps.location.lng();
        Serial.printf("[GPS] Terkunci! Koordinat (Lat: %f, Lng: %f)\n", gps.location.lat(), gps.location.lng());
    } else {
        // Fallback GPS Sidang (Dalam Ruangan)
        loc["lat"] = -6.259889;
        loc["lng"] = 106.468972;
        Serial.println("[GPS] Menggunakan koordinat cadangan (Dalam Ruangan).");
    }

    String requestBody;
    serializeJson(doc, requestBody);
    Serial.printf("[HTTP] Payload JSON: %s\n", requestBody.c_str());
    
    int httpResponseCode = http.POST(requestBody);
    
    if (httpResponseCode > 0) {
        Serial.printf("[HTTP] Sukses mengirim! Respons Kode: %d\n", httpResponseCode);
        String responseStr = http.getString();
        Serial.printf("[HTTP] Respons Server: %s\n", responseStr.c_str());
    } else {
        Serial.printf("[HTTP] Error pengiriman POST: %s\n", http.errorToString(httpResponseCode).c_str());
    }
    
    http.end();
}

// ==========================================
// WIFI COMMAND POLLING
// ==========================================
void pollAndExecuteCommand() {
    if (WiFi.status() != WL_CONNECTED) return;

    HTTPClient http;
    String url = String(API_BASE) + "/pending-command/" + DEVICE_ID;
    http.begin(url);
    int code = http.GET();

    if (code == 200) {
        String body = http.getString();
        StaticJsonDocument<256> doc;
        DeserializationError err = deserializeJson(doc, body);
        if (err) { http.end(); return; }

        const char* command = doc["command"];
        if (strcmp(command, "SCAN_WIFI") == 0) {
            Serial.println("[CMD] Menerima perintah SCAN_WIFI.");
            scanAndSendWifi();
        } else if (strcmp(command, "CONNECT_WIFI") == 0) {
            const char* newSsid = doc["payload"]["ssid"];
            const char* newPass = doc["payload"]["password"];
            Serial.printf("[CMD] Menerima perintah CONNECT_WIFI ke SSID: %s\n", newSsid);
            switchWifi(newSsid, newPass);
        } else if (strcmp(command, "UPDATE_FIRMWARE") == 0) {
            int fw_id = doc["payload"]["firmware_id"];
            const char* ver = doc["payload"]["version"];
            Serial.printf("[CMD] Menerima perintah UPDATE_FIRMWARE ke versi: %s\n", ver);
            performOTAUpdate(fw_id);
        } else if (strcmp(command, "SET_MODE_AUTO") == 0) {
            Serial.println("[CMD] Mode diubah ke OTOMATIS (Auto).");
            isAutoMode = true;
            preferences.putBool("isAutoMode", true); // Simpan permanen
            previousMillis = millis(); // Reset timer
        } else if (strcmp(command, "SET_MODE_MANUAL") == 0) {
            Serial.println("[CMD] Mode diubah ke MANUAL.");
            isAutoMode = false;
            preferences.putBool("isAutoMode", false); // Simpan permanen
        } else if (strcmp(command, "SCAN_NOW") == 0) {
            Serial.println("[CMD] Menerima perintah PINDAI SEKARANG (Scan Now).");
            classifyTrashWithGemini();
            
            // GARANSI 100% UNTUK MODE MANUAL SCAN!
            if (pendingAction != "") {
                delay(800);
                if (pendingAction == "ORGANIK") processOrganik();
                else if (pendingAction == "NON-ORGANIK") processNonOrganik();
                pendingAction = "";
            }
        }
    }
    http.end();
}

void scanAndSendWifi() {
    Serial.println("[WIFI-SCAN] Memulai scan jaringan WiFi...");
    int n = WiFi.scanNetworks();
    Serial.printf("[WIFI-SCAN] Ditemukan %d jaringan.\n", n);

    if (n <= 0) return;

    HTTPClient http;
    String url = String(API_BASE) + "/wifi-scan-result";
    http.begin(url);
    http.addHeader("Content-Type", "application/json");

    DynamicJsonDocument doc(2048);
    doc["device_id"] = DEVICE_ID;
    JsonArray networks = doc.createNestedArray("networks");

    for (int i = 0; i < n; i++) {
        JsonObject net = networks.createNestedObject();
        net["ssid"]      = WiFi.SSID(i);
        net["rssi"]      = WiFi.RSSI(i);
        net["encrypted"] = (WiFi.encryptionType(i) != WIFI_AUTH_OPEN);
        Serial.printf("[WIFI-SCAN] %s (%d dBm)\n", WiFi.SSID(i).c_str(), WiFi.RSSI(i));
    }

    WiFi.scanDelete();

    String body;
    serializeJson(doc, body);
    int code = http.POST(body);
    Serial.printf("[WIFI-SCAN] Hasil terkirim. Respons: %d\n", code);
    http.end();
}

void switchWifi(const char* newSsid, const char* newPass) {
    Serial.printf("[WIFI-SWITCH] Berpindah ke WiFi: %s\n", newSsid);
    strncpy(WIFI_SSID, newSsid, sizeof(WIFI_SSID) - 1);
    strncpy(WIFI_PASS, newPass, sizeof(WIFI_PASS) - 1);
    WiFi.disconnect();
    delay(500);
    connectWiFi();
}

void performOTAUpdate(int firmware_id) {
    String url = String(API_BASE) + "/firmware/download/" + String(firmware_id);
    Serial.printf("[OTA] Memulai download firmware dari: %s\n", url.c_str());
    
    WiFiClientSecure client;
    client.setInsecure(); // Wajib untuk HTTPS tanpa Root CA
    t_httpUpdate_return ret = httpUpdate.update(client, url);

    switch (ret) {
        case HTTP_UPDATE_FAILED:
            Serial.printf("[OTA] Update Gagal! Error (%d): %s\n", httpUpdate.getLastError(), httpUpdate.getLastErrorString().c_str());
            break;
        case HTTP_UPDATE_NO_UPDATES:
            Serial.println("[OTA] Tidak ada update baru.");
            break;
        case HTTP_UPDATE_OK:
            Serial.println("[OTA] Update Sukses! Mengulang sistem (Restart)...");
            break;
    }
}

void classifyTrashWithGemini() {
    Serial.println("\n==========================================");
    Serial.println("[AI-GEMINI] Memulai Klasifikasi Foto Real...");
    Serial.println("==========================================");
    
    if (WiFi.status() != WL_CONNECTED) {
        Serial.println("[AI] Batal: WiFi tidak terhubung! Pastikan terhubung ke internet.");
        return;
    }

    // NYALAKAN SENTER (FLASH LED) SEBAGAI TANDA KAMERA BEKERJA
    digitalWrite(LED_GREEN_PIN, HIGH);
    delay(200); // Beri waktu lampu terang optimal

    camera_fb_t * fb = esp_camera_fb_get();

    // MATIKAN SENTER SETELAH JEPRET
    digitalWrite(LED_GREEN_PIN, LOW);

    if (!fb) {
        Serial.println("[CAM] Error: Gagal mengambil foto dari kamera (capture failed)!");
        return;
    }
    Serial.printf("[CAM] Sukses jepret foto! Ukuran frame: %u bytes\n", fb->len);

    HTTPClient http;
    String url = String(API_BASE) + "/classify-image?device_id=" + DEVICE_ID;
    Serial.printf("[AI] Mengirim foto ke server Vercel: %s\n", url.c_str());
    
    http.begin(url);
    http.addHeader("Content-Type", "image/jpeg");
    http.setTimeout(20000); // Timeout 20 detik untuk AI Gemini processing

    int httpCode = http.POST(fb->buf, fb->len);
    
    // Sangat penting: kembalikan buffer kamera ke memori agar tidak bocor (RAM leak)
    esp_camera_fb_return(fb);

    if (httpCode > 0) {
        Serial.printf("[AI] Respons Kode HTTP: %d\n", httpCode);
        String response = http.getString();
        Serial.printf("[AI] Balasan dari Server: %s\n", response.c_str());
        
        // TUTUP KONEKSI SEKARANG! Agar ESP32 punya memori untuk membuka koneksi baru di sendHTTP()
        http.end();
        
        StaticJsonDocument<512> doc;
        DeserializationError err = deserializeJson(doc, response);
        if (!err && doc["status"] == "success") {
            const char* result = doc["result"];
            if (strcmp(result, "ORGANIK") == 0) {
                Serial.println("🎯 [AI RESULT] Sampah Terklasifikasi: ORGANIK!");
                pendingAction = "ORGANIK";
            } else {
                Serial.println("🎯 [AI RESULT] Sampah Terklasifikasi: NON-ORGANIK!");
                pendingAction = "NON-ORGANIK";
            }
        } else {
            Serial.println("[AI] Error parsing respons JSON atau status bukan success.");
        }
    } else {
        Serial.printf("[AI] Error pengiriman HTTP POST: %s\n", http.errorToString(httpCode).c_str());
        http.end();
    }
}

void processOrganik() {
    Serial.println("[AI] Hasil Klasifikasi: ORGANIK");
    
    Serial.println("[SERVO] Membuka pintu Organik...");
    servoOrganik.write(90); 
    
    // Tunda 6 detik namun tetap mengeksekusi pembacaan GPS secara Non-Blocking
    unsigned long servoWaitStart = millis();
    while (millis() - servoWaitStart < 6000) {
        readGPS(); // Pastikan GPS tidak "kelaparan" (buffer overflow) selama pintu terbuka
    }
    
    Serial.println("[SERVO] Menutup kembali pintu Organik...");
    servoOrganik.write(0);  
    
    int distance = readUltrasonic();
    int persentase = 0;
    String status_kap = "kosong";

    if (distance == -1) {
        Serial.println("[SENSOR] Peringatan: Gagal membaca ultrasonik organik. Tetap mengirim data GPS.");
        status_kap = "error";
    } else {
        Serial.printf("[SENSOR] Jarak aktual sampah Organik: %d cm\n", distance);
        persentase = map(distance, BIN_FULL_MARGIN, BIN_HEIGHT, 100, 0); 
        persentase = constrain(persentase, 0, 100);
    }
    
    if (status_kap != "error") {
        if (persentase >= 90) {
            digitalWrite(LED_RED_PIN, HIGH); // Alarm Penuh
            status_kap = "penuh";
            
            // --- FITUR REMOT BUZZER ---
            // Beri tahu Slave untuk membunyikan buzzernjya karena Organik penuh
            strcpy(myData.cmd, "ALARM_BUZZER");
            esp_now_send(SLAVE_MAC, (uint8_t *) &myData, sizeof(myData));
            
        } else if (persentase >= 50) {
            digitalWrite(LED_RED_PIN, LOW); // Aman
            status_kap = "setengah penuh";
        } else {
            digitalWrite(LED_RED_PIN, LOW); // Aman
        }
    }
    
    Serial.printf("[SENSOR] Indikator: Tong Organik %d%% Terisi (%s)\n", persentase, status_kap.c_str());
    sendHTTP("organik", status_kap, persentase);
}

void processNonOrganik() {
    Serial.println("[AI] Hasil Klasifikasi: NON-ORGANIK");
    Serial.println("[ESPNOW] Mengirim perintah buka servo (OPEN_NONORG) ke Slave...");
    
    // Reset flag sebelum mengirim
    slaveFull = false;
    slaveFillLevel = 0;
    slaveReplied = false;
    
    strcpy(myData.cmd, "OPEN_NONORG");
    esp_err_t result = esp_now_send(SLAVE_MAC, (uint8_t *) &myData, sizeof(myData));
    
    if (result == ESP_OK) {
        Serial.println("[ESPNOW] Sukses mengirim perintah. Menunggu balasan Slave (Maksimal 10 detik)...");
        
        // Tunggu balasan dari Slave maksimal 10 detik
        unsigned long startWait = millis();
        while (millis() - startWait < 10000) {
            readGPS(); // Tetap baca GPS agar tidak macet
            if (slaveReplied) {
                Serial.println("[ESPNOW] Balasan dari Slave diterima!");
                break;
            }
            delay(10); // Jeda kecil agar RTOS bisa bernafas
        }
    } else {
        Serial.printf("[ESPNOW] Gagal mengirim perintah ke Slave! Error Code: 0x%x\n", result);
    }
    
    Serial.println("[HTTP] Mengirim data Non-Organik ke server...");
    String status_kap = "normal";
    
    if (result != ESP_OK || (!slaveReplied && result == ESP_OK)) {
        status_kap = "error_slave_mati";
        if (!slaveReplied && result == ESP_OK) {
            Serial.println("[HTTP] Peringatan: Slave tidak merespons dalam 10 detik!");
        }
    } else {
        if (slaveFull) {
            status_kap = "penuh";
        } else if (slaveFillLevel >= 50) {
            status_kap = "setengah penuh";
        }
    }
    
    sendHTTP("non-organik", status_kap, slaveFillLevel);
}
