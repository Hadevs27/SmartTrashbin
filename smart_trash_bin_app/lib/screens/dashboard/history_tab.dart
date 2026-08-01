import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../theme/app_theme.dart';
import '../../repositories/device_repository.dart';

class HistoryTab extends StatelessWidget {
  const HistoryTab({super.key});

  @override
  Widget build(BuildContext context) {
    final repo = Provider.of<DeviceRepository>(context, listen: false);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Riwayat Aktivitas'),
      ),
      body: StreamBuilder<List<Map<String, dynamic>>>(
        stream: repo.streamHistory(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }

          final historyData = snapshot.data ?? [];
          if (historyData.isEmpty) {
            return const Center(child: Text('Belum ada riwayat aktivitas'));
          }

          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: historyData.length,
            separatorBuilder: (context, index) => const Divider(),
            itemBuilder: (context, index) {
              final item = historyData[index];
              IconData icon;
              Color color;

              switch (item['type']) {
                case 'ai':
                  icon = Icons.memory_rounded;
                  color = AppTheme.infoColor;
                  break;
                case 'action':
                  icon = Icons.delete_outline_rounded;
                  color = AppTheme.successColor;
                  break;
                case 'warning':
                  icon = Icons.warning_amber_rounded;
                  color = AppTheme.warningColor;
                  break;
                case 'error':
                  icon = Icons.error_outline_rounded;
                  color = AppTheme.errorColor;
                  break;
                default:
                  icon = Icons.info_outline_rounded;
                  color = AppTheme.textSecondaryColor;
              }

              // Parse date
              DateTime date = DateTime.tryParse(item['date'] ?? '') ?? DateTime.now();
              String formattedDate = '${date.day}/${date.month}/${date.year} ${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';

              return ListTile(
                contentPadding: EdgeInsets.zero,
                leading: Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(icon, color: color),
                ),
                title: Text(
                  item['event'] ?? 'Unknown Event',
                  style: GoogleFonts.inter(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: AppTheme.textPrimaryColor,
                  ),
                ),
                subtitle: Text(
                  formattedDate,
                  style: GoogleFonts.inter(
                    fontSize: 12,
                    color: AppTheme.textSecondaryColor,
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
