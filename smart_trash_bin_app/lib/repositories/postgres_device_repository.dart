import 'dart:async';
import 'package:postgres/postgres.dart';
import '../config/database_config.dart';
import '../models/device_model.dart';
import 'device_repository.dart';
import '../services/notification_service.dart';

class PostgresDeviceRepository implements DeviceRepository {
  final _devicesController = StreamController<List<DeviceModel>>.broadcast();
  final _historyController = StreamController<List<Map<String, dynamic>>>.broadcast();
  final Set<String> _notifiedDevices = {};
  Timer? _pollingTimer;

  PostgresDeviceRepository() {
    // Polling setiap 5 detik ke server Neon
    _pollingTimer = Timer.periodic(const Duration(seconds: 5), (_) {
      _fetchDevices();
      _fetchHistory();
    });
    // Panggilan pertama
    _fetchDevices();
    _fetchHistory();
  }

  Future<Connection> _getConnection() async {
    return await Connection.open(
      Endpoint(
        host: DatabaseConfig.host,
        port: DatabaseConfig.port,
        database: DatabaseConfig.databaseName,
        username: DatabaseConfig.username,
        password: DatabaseConfig.password,
      ),
      settings: const ConnectionSettings(sslMode: SslMode.require),
    );
  }

  Future<void> _fetchDevices() async {
    Connection? conn;
    try {
      conn = await _getConnection();
      final result = await conn.execute('SELECT * FROM devices ORDER BY device_id ASC');
      
      List<DeviceModel> devices = [];
      for (final row in result) {
        final map = row.toColumnMap();
        devices.add(DeviceModel(
          deviceId: map['device_id']?.toString() ?? '',
          status: map['status']?.toString() ?? 'offline',
          aiResult: map['ai_result']?.toString() ?? '-',
          fillLevel: (map['fill_level'] as int?) ?? 0,
          latitude: (map['latitude'] as double?) ?? 0.0,
          longitude: (map['longitude'] as double?) ?? 0.0,
          servo: map['servo']?.toString() ?? 'unknown',
          sensor: map['sensor']?.toString() ?? 'unknown',
          wifi: map['wifi']?.toString() ?? 'unknown',
          gps: map['gps']?.toString() ?? 'unknown',
          battery: (map['battery'] as int?) ?? 0,
          timestamp: map['last_update'] as DateTime? ?? DateTime.now(),
          scanMode: map['scan_mode']?.toString() ?? 'auto',
          fillLevelOrganik: (map['fill_level_organik'] as int?) ?? 0,
          fillLevelNonOrganik: (map['fill_level_non_organik'] as int?) ?? 0,
        ));
      }
      
      if (!_devicesController.isClosed) {
        _devicesController.add(devices);
      }

      // Check for notifications
      for (var device in devices) {
        if (device.isFull && !_notifiedDevices.contains(device.deviceId)) {
          _notifiedDevices.add(device.deviceId);
          NotificationService.showNotification(
            id: device.deviceId.hashCode, 
            title: 'Peringatan: Tong Penuh!', 
            body: 'Smart Bin ${device.deviceId} sudah penuh (${device.fillLevel}%). Harap segera dikosongkan.',
          );
        } else if (!device.isFull && _notifiedDevices.contains(device.deviceId)) {
          // Remove from notified list if it's emptied
          _notifiedDevices.remove(device.deviceId);
        }
      }
    } catch (e) {
      print('Fetch Devices Error: \$e');
    } finally {
      await conn?.close();
    }
  }

  Future<void> _fetchHistory() async {
    Connection? conn;
    try {
      conn = await _getConnection();
      final result = await conn.execute('SELECT event_description, event_type, created_at FROM history ORDER BY created_at DESC LIMIT 50');
      
      List<Map<String, dynamic>> history = [];
      for (final row in result) {
        history.add({
          'event': row[0].toString(),
          'type': row[1].toString(),
          'date': (row[2] as DateTime).toIso8601String(),
        });
      }
      
      if (!_historyController.isClosed) {
        _historyController.add(history);
      }
    } catch (e) {
      print('Fetch History Error: \$e');
    } finally {
      await conn?.close();
    }
  }

  @override
  Stream<List<DeviceModel>> streamDevices() {
    return _devicesController.stream;
  }

  @override
  Stream<DeviceModel?> streamDeviceDetail(String deviceId) async* {
    yield* _devicesController.stream.map((devices) {
      try {
        return devices.firstWhere((d) => d.deviceId == deviceId);
      } catch (_) {
        return null;
      }
    });
  }

  @override
  Stream<List<Map<String, dynamic>>> streamHistory() {
    return _historyController.stream;
  }

  @override
  Future<void> setScanMode(String deviceId, String mode) async {
    Connection? conn;
    try {
      conn = await _getConnection();
      final baseId = deviceId.replaceAll('_organik', '').replaceAll('_non_organik', '');
      await conn.execute(
        Sql.named('UPDATE devices SET scan_mode = @mode WHERE device_id LIKE @likeId'),
        parameters: {'mode': mode, 'likeId': '$baseId%'}
      );
      final cmd = mode == 'manual' ? 'SET_MODE_MANUAL' : 'SET_MODE_AUTO';
      await conn.execute(
        Sql.named("INSERT INTO device_commands (device_id, command, payload, status) VALUES (@id, @cmd, '{}', 'pending')"),
        parameters: {'id': baseId, 'cmd': cmd}
      );
      _fetchDevices();
    } catch (e) {
      print('setScanMode error: $e');
    } finally {
      await conn?.close();
    }
  }

  @override
  Future<void> scanNow(String deviceId) async {
    Connection? conn;
    try {
      conn = await _getConnection();
      final baseId = deviceId.replaceAll('_organik', '').replaceAll('_non_organik', '');
      await conn.execute(
        Sql.named("INSERT INTO device_commands (device_id, command, payload, status) VALUES (@id, 'SCAN_NOW', '{}', 'pending')"),
        parameters: {'id': baseId}
      );
    } catch (e) {
      print('scanNow error: $e');
    } finally {
      await conn?.close();
    }
  }

  void dispose() {
    _pollingTimer?.cancel();
    _devicesController.close();
    _historyController.close();
  }
}
