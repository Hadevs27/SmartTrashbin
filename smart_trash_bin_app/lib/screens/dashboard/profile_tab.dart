import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../theme/app_theme.dart';
import '../../repositories/auth_repository.dart';
import '../login_screen.dart';

class ProfileTab extends StatelessWidget {
  const ProfileTab({super.key});

  void _logout(BuildContext context) async {
    final authRepo = Provider.of<AuthRepository>(context, listen: false);
    await authRepo.logout();
    if (context.mounted) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const LoginScreen()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final authRepo = Provider.of<AuthRepository>(context, listen: false);
    final role = authRepo.currentUserRole ?? 'admin';
    final isPetugas = role == 'petugas';

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          children: [
            const SizedBox(height: 40),
            Container(
              width: 100,
              height: 100,
              decoration: BoxDecoration(
                color: AppTheme.primaryColor.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.person_rounded,
                size: 60,
                color: AppTheme.primaryColor,
              ),
            ),
            const SizedBox(height: 24),
            Text(
              isPetugas ? 'Petugas Kebersihan' : 'Admin DISNAKER',
              style: GoogleFonts.inter(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: AppTheme.textPrimaryColor,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              isPetugas ? 'petugas@tangerangkab.go.id' : 'admin@disnaker.tangerangkab.go.id',
              style: GoogleFonts.inter(
                fontSize: 14,
                color: AppTheme.textSecondaryColor,
              ),
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: AppTheme.primaryColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                'Role: ${isPetugas ? 'Petugas' : 'Administrator'}',
                style: GoogleFonts.inter(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: AppTheme.primaryColor,
                ),
              ),
            ),
            const SizedBox(height: 48),
            const Divider(),
            if (!isPetugas)
              ListTile(
                leading: const Icon(Icons.settings_outlined),
                title: Text('Pengaturan', style: GoogleFonts.inter()),
                trailing: const Icon(Icons.chevron_right),
                onTap: () {
                  showDialog(
                    context: context,
                    builder: (ctx) => AlertDialog(
                      title: Text('Pengaturan', style: GoogleFonts.inter(fontWeight: FontWeight.bold)),
                      content: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          ListTile(
                            leading: const Icon(Icons.notifications_active_outlined),
                            title: const Text('Notifikasi'),
                            trailing: Switch(value: true, onChanged: (v) {}),
                          ),
                          ListTile(
                            leading: const Icon(Icons.language_outlined),
                            title: const Text('Bahasa'),
                            trailing: const Text('Indonesia'),
                          ),
                        ],
                      ),
                      actions: [
                        TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Tutup'))
                      ],
                    ),
                  );
                },
              ),
            ListTile(
              leading: const Icon(Icons.info_outline),
              title: Text('Tentang Aplikasi', style: GoogleFonts.inter()),
              trailing: const Icon(Icons.chevron_right),
              onTap: () {
                showDialog(
                  context: context,
                  builder: (ctx) => AlertDialog(
                    title: Text('Tentang Aplikasi', style: GoogleFonts.inter(fontWeight: FontWeight.bold)),
                    content: Text(
                      'Smart Trash Bin App v1.0.0\n\nAplikasi monitoring dan kontrol Smart Trash Bin berbasis IoT untuk Dinas Tenaga Kerja Kabupaten Tangerang.',
                      style: GoogleFonts.inter(height: 1.5),
                    ),
                    actions: [
                      TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Tutup'))
                    ],
                  ),
                );
              },
            ),
            const Divider(),
            const Spacer(),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () => _logout(context),
                icon: const Icon(Icons.logout_rounded),
                label: const Text('Logout'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.errorColor,
                ),
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}
