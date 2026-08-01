#include <esp_now.h>
#include <WiFi.h>
#include <esp_wifi.h>
#include <ESP32Servo.h>

// --- PINOUT ESP32-CAM 2 (SLAVE) ---
#define SERVO_PIN      14
#define TRIG_PIN       15
#define ECHO_PIN       12
#define BUZZER_PIN     13
#define LED_RED_PIN    2
#define LED_GREEN_PIN  4

// --- OBJEK ---
Servo servoNonOrganik;

// --- STRUKTUR PESAN ESP-NOW ---
typedef struct struct_message {
    char cmd[20];
    int slave_fill_level;
    bool is_full;
} struct_message;

struct_message myData;
uint8_t masterAddress[] = {0xFF, 0xFF, 0xFF, 0xFF, 0xFF, 0xFF}; // MAC ADDRESS MASTER

volatile bool reqOpenNonOrg = false;
volatile bool reqAlarm = false;

void setLED(bool red, bool green) {
    digitalWrite(LED_RED_PIN, red ? HIGH : LOW);
    digitalWrite(LED_GREEN_PIN, green ? HIGH : LOW);
}

int getDistance() {
    digitalWrite(TRIG_PIN, LOW);
    delayMicroseconds(2);
    digitalWrite(TRIG_PIN, HIGH);
    delayMicroseconds(10);
    digitalWrite(TRIG_PIN, LOW);
    long duration = pulseIn(ECHO_PIN, HIGH, 30000); // Tambahkan timeout 30ms agar tidak hang
    if (duration == 0) return -1;
    return duration * 0.034 / 2;
}

// --- CALLBACK ESP-NOW TERIMA ---
void OnDataRecv(const esp_now_recv_info_t * esp_now_info, const uint8_t *incomingData, int len) {
    memcpy(&myData, incomingData, sizeof(myData));
    Serial.print("Perintah dari Master: ");
    Serial.println(myData.cmd);
    
    if (strcmp(myData.cmd, "OPEN_NONORG") == 0) {
        reqOpenNonOrg = true;
    } else if (strcmp(myData.cmd, "ALARM_BUZZER") == 0) {
        reqAlarm = true;
    }
}

void setup() {
    Serial.begin(115200);
    
    WiFi.mode(WIFI_STA);
    
    // SINKRONISASI CHANNEL DENGAN ROUTER MASTER
    Serial.println("Mencari channel WiFi 'iotasep' untuk sinkronisasi ESP-NOW...");
    int channel = 0;
    while (channel == 0) {
        int n = WiFi.scanNetworks(false, true);
        for (int i = 0; i < n; i++) {
            if (WiFi.SSID(i) == "iotasep") {
                channel = WiFi.channel(i);
                break;
            }
        }
        if (channel == 0) {
            Serial.println("Router 'iotasep' belum ditemukan, mencari ulang...");
            delay(1000);
        }
    }
    
    Serial.print("Sinkronisasi ke Channel: ");
    Serial.println(channel);
    
    WiFi.scanDelete();
    WiFi.disconnect(); // Reset interface state setelah scan
    delay(100);
    
    esp_wifi_set_channel(channel, WIFI_SECOND_CHAN_NONE);

    if (esp_now_init() != ESP_OK) {
        Serial.println("Error initializing ESP-NOW");
        return;
    }
    
    esp_now_register_recv_cb(OnDataRecv);
    
    esp_now_peer_info_t peerInfo;
    memset(&peerInfo, 0, sizeof(peerInfo)); // Wajib di-nolkan agar tidak ada data sampah di memori
    memcpy(peerInfo.peer_addr, masterAddress, 6);
    peerInfo.channel = 0;
    peerInfo.encrypt = false;
    peerInfo.ifidx = WIFI_IF_STA; // Khusus untuk ESP32 Core baru agar interface valid
    
    if (esp_now_add_peer(&peerInfo) != ESP_OK){
        Serial.println("Failed to add peer");
        return;
    }

    // Inisialisasi Pin
    servoNonOrganik.setPeriodHertz(50);
    servoNonOrganik.attach(SERVO_PIN, 500, 2400);
    servoNonOrganik.write(0); // Tutup
    
    pinMode(TRIG_PIN, OUTPUT);
    pinMode(ECHO_PIN, INPUT);
    pinMode(LED_RED_PIN, OUTPUT);
    pinMode(LED_GREEN_PIN, OUTPUT);
    pinMode(BUZZER_PIN, OUTPUT);
    
    // MATIKAN LAMPU SECARA PAKSA SAAT BOOT
    setLED(false, false);
    
    Serial.println("Sistem Slave Siap Menerima Perintah!");
}


void loop() {
    if (reqOpenNonOrg) {
        reqOpenNonOrg = false;
        Serial.println("Membuka Servo Non-Organik...");
        servoNonOrganik.write(90); // Buka
        
        unsigned long startWait = millis();
        while (millis() - startWait < 6000) {
            delay(10);
        }
        
        servoNonOrganik.write(0);  // Tutup
        
        // Cek Kapasitas
        int distance = getDistance();
        
        bool isFull = false;
        int persentase = 0;
        
        if (distance == -1) {
            Serial.println("[SENSOR] Jarak -1 (Timeout). Asumsikan kosong/aman.");
            setLED(false, true); // Hijau (Aman) Nyala Terus
            persentase = 0;
        } else {
            persentase = map(distance, 4, 22, 100, 0); // Margin penuh: 4cm, Kosong: 22cm
            persentase = constrain(persentase, 0, 100);
            
            if (persentase >= 90) {
                setLED(true, false); // Alarm Merah Nyala Terus
                isFull = true;
                tone(BUZZER_PIN, 1000, 2000); // Buzzer nyala 2 detik
            } else {
                setLED(false, true); // Hijau (Aman) Nyala Terus
            }
        }
        
        // Kirim status kembali ke Master
        strcpy(myData.cmd, "STATUS_UPDATE");
        myData.slave_fill_level = persentase;
        myData.is_full = isFull;
        esp_now_send(masterAddress, (uint8_t *) &myData, sizeof(myData));
    }

    if (reqAlarm) {
        reqAlarm = false;
        Serial.println("Perintah Alarm dari Master: Organik Penuh!");
        tone(BUZZER_PIN, 1000, 2000); // Buzzer nyala 2 detik
    }
    
    delay(10);
}
