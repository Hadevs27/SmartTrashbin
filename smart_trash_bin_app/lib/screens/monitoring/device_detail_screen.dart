import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../theme/app_theme.dart';
import '../../models/device_model.dart';
import '../../repositories/device_repository.dart';
import '../../repositories/auth_repository.dart';

class DeviceDetailScreen extends StatelessWidget {
  final String deviceId;
  const DeviceDetailScreen({super.key, required this.deviceId});

  @override
  Widget build(BuildContext context) {
    final repo = Provider.of<DeviceRepository>(context, listen: false);
    final authRepo = Provider.of<AuthRepository>(context, listen: false);

    return Scaffold(
      appBar: AppBar(
        title: Text('Detail $deviceId'),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings_outlined),
            onPressed: () {},
          )
        ],
      ),
      body: StreamBuilder<DeviceModel?>(
        stream: repo.streamDeviceDetail(deviceId),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }

          final device = snapshot.data;
          if (device == null) {
            return const Center(child: Text('Perangkat tidak ditemukan'));
          }

          bool isOnline = device.status == 'online';
          
          int organic = device.fillLevelOrganik;
          int nonOrganic = device.fillLevelNonOrganik;

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Status Header Card
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [AppTheme.primaryColor, AppTheme.primaryDarkColor],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Status Perangkat',
                            style: GoogleFonts.inter(
                              color: Colors.white.withOpacity(0.8),
                              fontSize: 14,
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: isOnline ? Colors.white.withOpacity(0.2) : AppTheme.errorColor.withOpacity(0.5),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Row(
                              children: [
                                Icon(Icons.circle, color: isOnline ? Colors.white : AppTheme.errorColor, size: 10),
                                const SizedBox(width: 4),
                                Text(
                                  device.status.toUpperCase(),
                                  style: GoogleFonts.inter(
                                    color: Colors.white,
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                          )
                        ],
                      ),
                      const SizedBox(height: 16),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          _buildHeaderStat('Organik', '$organic%'),
                          Container(width: 1, height: 40, color: Colors.white.withOpacity(0.3)),
                          _buildHeaderStat('Non-Organik', '$nonOrganic%'),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                
                if (authRepo.currentUserRole != 'petugas' && !device.deviceId.contains('non_organik')) ...[
                  // Camera Mode Card
                  Text(
                    'Mode Kamera',
                    style: GoogleFonts.inter(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.textPrimaryColor,
                    ),
                  ),
                  const SizedBox(height: 12),
                  _buildInfoCard(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Mode Saat Ini',
                                style: GoogleFonts.inter(
                                  fontSize: 14,
                                  color: AppTheme.textSecondaryColor,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                device.scanMode == 'auto' ? '🔄 Otomatis (12s)' : '✋ Manual',
                                style: GoogleFonts.inter(
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold,
                                  color: device.scanMode == 'auto' ? AppTheme.primaryColor : AppTheme.warningColor,
                                ),
                              ),
                            ],
                          ),
                          Row(
                            children: [
                              if (device.scanMode != 'auto')
                                IconButton(
                                  onPressed: () {
                                    repo.scanNow(device.deviceId);
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(content: Text('Pindai manual sedang diproses...')),
                                    );
                                  },
                                  icon: const Icon(Icons.camera_alt),
                                  color: AppTheme.primaryColor,
                                  tooltip: 'Pindai Sekarang',
                                ),
                              Switch(
                                value: device.scanMode == 'auto',
                                activeColor: AppTheme.primaryColor,
                                onChanged: (val) {
                                  final newMode = val ? 'auto' : 'manual';
                                  repo.setScanMode(device.deviceId, newMode);
                                },
                              ),
                            ],
                          )
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                ],
                
                // Device Information
                Text(
                  'Informasi Perangkat',
                  style: GoogleFonts.inter(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.textPrimaryColor,
                  ),
                ),
                const SizedBox(height: 12),
                _buildInfoCard(
                  children: [
                    _buildInfoRow('ID Perangkat', device.deviceId),
                    const Divider(),
                    _buildInfoRow('Lokasi', 'Disnaker Kab. Tangerang'),
                    const Divider(),
                    _buildInfoRow('Koordinat', '${device.latitude}, ${device.longitude}'),
                    const Divider(),
                    _buildInfoRow('Terakhir Update', '${device.timestamp.hour}:${device.timestamp.minute}:${device.timestamp.second}'),
                  ],
                ),
                
                const SizedBox(height: 24),
                // Hardware Status
                Text(
                  'Status Hardware',
                  style: GoogleFonts.inter(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.textPrimaryColor,
                  ),
                ),
                const SizedBox(height: 12),
                _buildInfoCard(
                  children: [
                    _buildStatusRow('AI Classification', device.aiResult, Icons.memory_rounded, device.aiResult != '-' ? AppTheme.successColor : AppTheme.warningColor),
                    const Divider(),
                    _buildStatusRow('Sensor Ultrasonik', device.sensor, Icons.sensors_rounded, device.sensor == 'normal' ? AppTheme.successColor : AppTheme.errorColor),
                    const Divider(),
                    _buildStatusRow('Motor Servo', device.servo, Icons.settings_input_component_rounded, device.servo == 'normal' ? AppTheme.successColor : AppTheme.errorColor),
                    const Divider(),
                    _buildStatusRow('Koneksi WiFi', device.wifi, Icons.wifi_rounded, device.wifi == 'connected' ? AppTheme.successColor : AppTheme.errorColor),
                    const Divider(),
                    _buildStatusRow('Modul GPS', device.gps, Icons.gps_fixed_rounded, device.gps == 'active' ? AppTheme.successColor : AppTheme.errorColor),
                    const Divider(),
                    _buildStatusRow('Baterai', '${device.battery}%', Icons.battery_full_rounded, device.battery > 20 ? AppTheme.successColor : AppTheme.errorColor),
                  ],
                ),
              ],
            ),
          );
        }
      ),
    );
  }

  Widget _buildHeaderStat(String label, String value) {
    return Column(
      children: [
        Text(
          value,
          style: GoogleFonts.inter(
            color: Colors.white,
            fontSize: 28,
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(
          label,
          style: GoogleFonts.inter(
            color: Colors.white.withOpacity(0.9),
            fontSize: 14,
          ),
        ),
      ],
    );
  }

  Widget _buildInfoCard({required List<Widget> children}) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: children,
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: GoogleFonts.inter(
              color: AppTheme.textSecondaryColor,
              fontSize: 14,
            ),
          ),
          Text(
            value,
            style: GoogleFonts.inter(
              color: AppTheme.textPrimaryColor,
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusRow(String label, String status, IconData icon, Color statusColor) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        children: [
          Icon(icon, size: 20, color: AppTheme.textSecondaryColor),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              label,
              style: GoogleFonts.inter(
                color: AppTheme.textPrimaryColor,
                fontSize: 14,
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: statusColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              status.toUpperCase(),
              style: GoogleFonts.inter(
                color: statusColor,
                fontSize: 12,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
