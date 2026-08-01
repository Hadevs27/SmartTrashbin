import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'theme/app_theme.dart';
import 'screens/splash_screen.dart';
import 'repositories/auth_repository.dart';
import 'repositories/postgres_auth_repository.dart';
import 'repositories/device_repository.dart';
import 'repositories/postgres_device_repository.dart';
import 'services/notification_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await NotificationService.initialize();
  runApp(const SmartTrashBinApp());
}

class SmartTrashBinApp extends StatelessWidget {
  const SmartTrashBinApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider<AuthRepository>(create: (_) => PostgresAuthRepository()),
        Provider<DeviceRepository>(create: (_) => PostgresDeviceRepository()),
      ],
      child: MaterialApp(
        title: 'Smart Trash Bin',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        home: const SplashScreen(),
      ),
    );
  }
}


