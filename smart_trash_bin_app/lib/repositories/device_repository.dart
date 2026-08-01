import '../models/device_model.dart';

abstract class DeviceRepository {
  /// Mendapatkan data seluruh Smart Trash Bin secara real-time
  Stream<List<DeviceModel>> streamDevices();

  /// Mendapatkan riwayat aktivitas
  Stream<List<Map<String, dynamic>>> streamHistory();

  /// Mendapatkan data detail satu alat secara real-time
  Stream<DeviceModel?> streamDeviceDetail(String deviceId);

  /// Mengubah mode auto/manual
  Future<void> setScanMode(String deviceId, String mode);

  /// Memicu pindaian manual
  Future<void> scanNow(String deviceId);
}
