class DeviceModel {
  final String deviceId;
  final String status; // online, offline, error
  final String aiResult; // organik, non-organik
  final int fillLevel; // 0 - 100
  final double latitude;
  final double longitude;
  final String servo;
  final String sensor;
  final String wifi;
  final String gps;
  final int battery;
  final DateTime timestamp;
  final String scanMode;
  final int fillLevelOrganik;
  final int fillLevelNonOrganik;

  DeviceModel({
    required this.deviceId,
    required this.status,
    required this.aiResult,
    required this.fillLevel,
    required this.latitude,
    required this.longitude,
    required this.servo,
    required this.sensor,
    required this.wifi,
    required this.gps,
    required this.battery,
    required this.timestamp,
    this.scanMode = 'auto',
    this.fillLevelOrganik = 0,
    this.fillLevelNonOrganik = 0,
  });

  factory DeviceModel.fromJson(Map<String, dynamic> json) {
    return DeviceModel(
      deviceId: json['device_id'] ?? '',
      status: json['status'] ?? 'offline',
      aiResult: json['ai_result'] ?? '-',
      fillLevel: json['fill_level'] ?? 0,
      latitude: (json['latitude'] ?? 0.0).toDouble(),
      longitude: (json['longitude'] ?? 0.0).toDouble(),
      servo: json['servo'] ?? 'unknown',
      sensor: json['sensor'] ?? 'unknown',
      wifi: json['wifi'] ?? 'unknown',
      gps: json['gps'] ?? 'unknown',
      battery: json['battery'] ?? 0,
      timestamp: json['timestamp'] != null 
          ? DateTime.tryParse(json['timestamp']) ?? DateTime.now()
          : DateTime.now(),
      scanMode: json['scan_mode'] ?? 'auto',
      fillLevelOrganik: json['fill_level_organik'] ?? 0,
      fillLevelNonOrganik: json['fill_level_non_organik'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'device_id': deviceId,
      'status': status,
      'ai_result': aiResult,
      'fill_level': fillLevel,
      'latitude': latitude,
      'longitude': longitude,
      'servo': servo,
      'sensor': sensor,
      'wifi': wifi,
      'gps': gps,
      'battery': battery,
      'timestamp': timestamp.toIso8601String(),
      'scan_mode': scanMode,
      'fill_level_organik': fillLevelOrganik,
      'fill_level_non_organik': fillLevelNonOrganik,
    };
  }

  // Helper method to determine if the bin is full based on Organik or Non-Organik
  bool get isFull => fillLevelOrganik >= 90 || fillLevelNonOrganik >= 90;
  bool get isAlmostFull => (fillLevelOrganik >= 75 && fillLevelOrganik < 90) || (fillLevelNonOrganik >= 75 && fillLevelNonOrganik < 90);
  
  // Helper to determine condition
  String get conditionText {
    if (status == 'offline') return 'Offline';
    if (status == 'error') return 'Error';
    if (isFull) return 'Penuh';
    if (isAlmostFull) return 'Hampir Penuh';
    return 'Normal';
  }
}
