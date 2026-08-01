import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../theme/app_theme.dart';
import '../../models/device_model.dart';
import '../../repositories/device_repository.dart';
import '../monitoring/device_detail_screen.dart';

class MonitoringListScreen extends StatelessWidget {
  const MonitoringListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final repo = Provider.of<DeviceRepository>(context, listen: false);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Monitoring Bins'),
      ),
      body: StreamBuilder<List<DeviceModel>>(
        stream: repo.streamDevices(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }

          final devices = snapshot.data ?? [];
          if (devices.isEmpty) {
            return const Center(child: Text('Belum ada perangkat'));
          }

          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: devices.length,
            separatorBuilder: (context, index) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              final device = devices[index];
              bool isOffline = device.status == 'offline';
              bool isError = device.status == 'error';
              bool isAlmostFull = device.isAlmostFull;
              bool isFull = device.isFull;
              
              Color statusColor = AppTheme.primaryColor;
              if (isOffline || isError || isFull) statusColor = AppTheme.errorColor;
              else if (isAlmostFull) statusColor = AppTheme.warningColor;

              return InkWell(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => DeviceDetailScreen(deviceId: device.deviceId)),
                  );
                },
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.05),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 60,
                        height: 60,
                        decoration: BoxDecoration(
                          color: statusColor.withOpacity(0.1),
                          shape: BoxShape.circle,
                        ),
                        child: Center(
                          child: Text(
                            isOffline ? 'Off' : '${device.fillLevelOrganik > device.fillLevelNonOrganik ? device.fillLevelOrganik : device.fillLevelNonOrganik}%',
                            style: GoogleFonts.inter(
                              fontWeight: FontWeight.bold,
                              color: statusColor,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              device.deviceId.contains('non_organik') ? '♻️ Unit Sensor (Non-Organik)' : '🌿 Unit Utama (Organik)',
                              style: GoogleFonts.inter(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: AppTheme.textPrimaryColor,
                              ),
                            ),
                            Text(
                              device.deviceId,
                              style: GoogleFonts.inter(
                                fontSize: 10,
                                color: AppTheme.textSecondaryColor,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Row(
                              children: [
                                Container(
                                  width: 8,
                                  height: 8,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: isOffline ? AppTheme.errorColor : AppTheme.successColor,
                                  ),
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  isOffline ? 'Offline' : 'Online',
                                  style: GoogleFonts.inter(
                                    fontSize: 12,
                                    color: AppTheme.textSecondaryColor,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Icon(Icons.location_on_outlined, size: 14, color: AppTheme.textSecondaryColor),
                                const SizedBox(width: 4),
                                Expanded(
                                  child: Text(
                                    'Disnaker',
                                    style: GoogleFonts.inter(
                                      fontSize: 12,
                                      color: AppTheme.textSecondaryColor,
                                    ),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const Icon(Icons.chevron_right, color: AppTheme.textSecondaryColor),
                    ],
                  ),
                ),
              );
            },
          );
        }
      ),
    );
  }
}
