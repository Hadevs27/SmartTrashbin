import 'dart:async';
import '../models/device_model.dart';
import 'device_repository.dart';

class MockDeviceRepository implements DeviceRepository {
  final _devicesController = StreamController<List<DeviceModel>>.broadcast();
  final _historyController = StreamController<List<Map<String, dynamic>>>.broadcast();

  List<DeviceModel> _mockDevices = [
    DeviceModel(
      deviceId: 'smartbin_01',
      status: 'online',
      aiResult: 'Organik',
      fillLevel: 85,
      latitude: -6.178,
      longitude: 106.63,
      servo: 'normal',
      sensor: 'normal',
      wifi: 'connected',
      gps: 'active',
      battery: 90,
      timestamp: DateTime.now().subtract(const Duration(minutes: 5)),
    ),
    DeviceModel(
      deviceId: 'smartbin_02',
      status: 'online',
      aiResult: '-',
      fillLevel: 40,
      latitude: -6.179,
      longitude: 106.635,
      servo: 'normal',
      sensor: 'normal',
      wifi: 'connected',
      gps: 'active',
      battery: 100,
      timestamp: DateTime.now().subtract(const Duration(minutes: 10)),
    ),
    DeviceModel(
      deviceId: 'smartbin_05',
      status: 'offline',
      aiResult: '-',
      fillLevel: 95,
      latitude: -6.180,
      longitude: 106.64,
      servo: 'unknown',
      sensor: 'error',
      wifi: 'disconnected',
      gps: 'inactive',
      battery: 15,
      timestamp: DateTime.now().subtract(const Duration(hours: 2)),
    ),
  ];

  final List<Map<String, dynamic>> _mockHistory = [
    {'date': DateTime.now().subtract(const Duration(minutes: 10)).toIso8601String(), 'event': 'AI mendeteksi Organik (Smart Bin 01)', 'type': 'ai'},
    {'date': DateTime.now().subtract(const Duration(hours: 1)).toIso8601String(), 'event': 'Tong Dikosongkan (Smart Bin 02)', 'type': 'action'},
    {'date': DateTime.now().subtract(const Duration(hours: 2)).toIso8601String(), 'event': 'Koneksi Terputus (Smart Bin 05)', 'type': 'error'},
  ];

  MockDeviceRepository() {
    // Simulate real-time updates every 10 seconds
    Timer.periodic(const Duration(seconds: 10), (timer) {
      if (_devicesController.isClosed) return;
      
      // Randomly update the first device's fill level to simulate IoT activity
      var updatedDevice = _mockDevices[0];
      int newFillLevel = updatedDevice.fillLevel + 1;
      if (newFillLevel > 100) newFillLevel = 0;
      
      _mockDevices[0] = DeviceModel(
        deviceId: updatedDevice.deviceId,
        status: updatedDevice.status,
        aiResult: newFillLevel % 2 == 0 ? 'Organik' : 'Non-Organik',
        fillLevel: newFillLevel,
        latitude: updatedDevice.latitude,
        longitude: updatedDevice.longitude,
        servo: updatedDevice.servo,
        sensor: updatedDevice.sensor,
        wifi: updatedDevice.wifi,
        gps: updatedDevice.gps,
        battery: updatedDevice.battery,
        timestamp: DateTime.now(),
      );

      _devicesController.add(_mockDevices);
    });
  }

  @override
  Stream<List<DeviceModel>> streamDevices() async* {
    yield _mockDevices;
    yield* _devicesController.stream;
  }

  @override
  Stream<DeviceModel?> streamDeviceDetail(String deviceId) async* {
    yield _mockDevices.firstWhere((d) => d.deviceId == deviceId);
    yield* _devicesController.stream.map((list) => list.firstWhere((d) => d.deviceId == deviceId));
  }

  @override
  Stream<List<Map<String, dynamic>>> streamHistory() async* {
    yield _mockHistory;
    yield* _historyController.stream;
  }

  void dispose() {
    _devicesController.close();
    _historyController.close();
  }
}
