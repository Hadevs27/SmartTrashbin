import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../../theme/app_theme.dart';
import '../../models/device_model.dart';
import '../../repositories/device_repository.dart';
import '../monitoring/monitoring_list_screen.dart';

class HomeTab extends StatelessWidget {
  const HomeTab({super.key});

  @override
  Widget build(BuildContext context) {
    final repo = Provider.of<DeviceRepository>(context, listen: false);

    return SafeArea(
      child: StreamBuilder<List<DeviceModel>>(
        stream: repo.streamDevices(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }
          final devices = snapshot.data ?? [];
          
          int totalBins = devices.length;
          int onlineBins = devices.where((d) => d.status == 'online').length;
          int offlineBins = devices.where((d) => d.status == 'offline').length;
          int fullBins = devices.where((d) => d.isFull).length;
          
          // Get devices that need attention (error, full, almost full)
          final alertDevices = devices.where((d) => d.isFull || d.isAlmostFull || d.status != 'online').toList();

          return CustomScrollView(
            slivers: [
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Dashboard',
                                style: GoogleFonts.inter(
                                  fontSize: 24,
                                  fontWeight: FontWeight.bold,
                                  color: AppTheme.textPrimaryColor,
                                ),
                              ),
                              Text(
                                'Ringkasan Status Smart Trash Bin',
                                style: GoogleFonts.inter(
                                  fontSize: 14,
                                  color: AppTheme.textSecondaryColor,
                                ),
                              ),
                            ],
                          ),
                          IconButton(
                            onPressed: () {},
                            icon: const Icon(Icons.notifications_outlined),
                            color: AppTheme.textPrimaryColor,
                          )
                        ],
                      ),
                      const SizedBox(height: 24),
                      // Summary Cards
                      GridView.count(
                        crossAxisCount: 2,
                        crossAxisSpacing: 16,
                        mainAxisSpacing: 16,
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        childAspectRatio: 1.5,
                        children: [
                          _buildSummaryCard('Total Bins', totalBins.toString(), Icons.recycling_outlined, AppTheme.infoColor),
                          _buildSummaryCard('Online', onlineBins.toString(), Icons.wifi_rounded, AppTheme.successColor),
                          _buildSummaryCard('Offline', offlineBins.toString(), Icons.wifi_off_rounded, AppTheme.errorColor),
                          _buildSummaryCard('Penuh', fullBins.toString(), Icons.warning_rounded, AppTheme.warningColor),
                        ],
                      ),
                      const SizedBox(height: 32),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Perhatian Khusus',
                            style: GoogleFonts.inter(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: AppTheme.textPrimaryColor,
                            ),
                          ),
                          TextButton(
                            onPressed: () {
                              Navigator.of(context).push(MaterialPageRoute(
                                builder: (_) => const MonitoringListScreen(),
                              ));
                            },
                            child: const Text('Lihat Semua'),
                          )
                        ],
                      ),
                      const SizedBox(height: 16),
                      if (alertDevices.isEmpty)
                        Text('Semua tong sampah dalam kondisi aman.', style: GoogleFonts.inter(color: AppTheme.textSecondaryColor)),
                      ...alertDevices.map((d) {
                        Color c = AppTheme.errorColor;
                        IconData icon = Icons.error_rounded;
                        if (d.status == 'offline') {
                          c = AppTheme.errorColor;
                          icon = Icons.wifi_off_rounded;
                        } else if (d.isFull) {
                          c = AppTheme.errorColor;
                          icon = Icons.warning_rounded;
                        } else if (d.isAlmostFull) {
                          c = AppTheme.warningColor;
                          icon = Icons.warning_amber_rounded;
                        }
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 12.0),
                          child: _buildAlertCard(
                            title: '${d.deviceId} - ${d.conditionText}',
                            subtitle: 'Organik: ${d.fillLevelOrganik}% | Non-Organik: ${d.fillLevelNonOrganik}% | Lokasi: Disnaker',
                            icon: icon,
                            color: c,
                          ),
                        );
                      }),
                    ],
                  ),
                ),
              ),
            ],
          );
        }
      ),
    );
  }

  Widget _buildSummaryCard(String title, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withOpacity(0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                title,
                style: GoogleFonts.inter(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: AppTheme.textSecondaryColor,
                ),
              ),
              Icon(icon, color: color, size: 20),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: GoogleFonts.inter(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAlertCard({required String title, required String subtitle, required IconData icon, required Color color}) {
    return Container(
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
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: color),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: GoogleFonts.inter(
                    fontWeight: FontWeight.bold,
                    color: AppTheme.textPrimaryColor,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: GoogleFonts.inter(
                    fontSize: 12,
                    color: AppTheme.textSecondaryColor,
                  ),
                ),
              ],
            ),
          ),
          Icon(Icons.chevron_right, color: AppTheme.textSecondaryColor),
        ],
      ),
    );
  }
}
