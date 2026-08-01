import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import '../../theme/app_theme.dart';
import '../../models/device_model.dart';
import '../../repositories/device_repository.dart';

class MapsTab extends StatefulWidget {
  const MapsTab({super.key});

  @override
  State<MapsTab> createState() => _MapsTabState();
}

class _MapsTabState extends State<MapsTab> {
  final MapController _mapController = MapController();
  DeviceModel? _selectedDevice;

  static const LatLng _initialPosition = LatLng(-6.178, 106.63); // Disnaker Tangerang

  @override
  Widget build(BuildContext context) {
    final repo = Provider.of<DeviceRepository>(context, listen: false);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Peta Lokasi Smart Bin'),
      ),
      body: StreamBuilder<List<DeviceModel>>(
        stream: repo.streamDevices(),
        builder: (context, snapshot) {
          final devices = snapshot.data ?? [];
          
          List<Marker> markers = devices.where((d) => d.latitude != 0.0 && d.longitude != 0.0).map((d) {
            final color = d.status == 'offline' 
                  ? AppTheme.errorColor 
                  : (d.isFull ? AppTheme.warningColor : AppTheme.successColor);

            return Marker(
              point: LatLng(d.latitude, d.longitude),
              width: 40,
              height: 40,
              child: GestureDetector(
                onTap: () {
                  setState(() {
                    _selectedDevice = d;
                  });
                  _mapController.move(LatLng(d.latitude, d.longitude), 16.0);
                },
                child: Container(
                  decoration: BoxDecoration(
                    color: color,
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 2),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.3),
                        blurRadius: 6,
                        offset: const Offset(0, 3),
                      )
                    ]
                  ),
                  child: const Icon(Icons.delete_outline, color: Colors.white, size: 20),
                ),
              )
            );
          }).toList();

          return Stack(
            children: [
              FlutterMap(
                mapController: _mapController,
                options: MapOptions(
                  initialCenter: _initialPosition,
                  initialZoom: 14.0,
                  onTap: (tapPosition, point) {
                    setState(() => _selectedDevice = null);
                  },
                ),
                children: [
                  TileLayer(
                    urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                    userAgentPackageName: 'com.asephermawan.smartbin', // Unique ID for OSM
                  ),
                  MarkerLayer(
                    markers: markers,
                  ),
                ],
              ),
              
              if (_selectedDevice != null)
                Positioned(
                  bottom: 24,
                  left: 24,
                  right: 24,
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.1),
                          blurRadius: 20,
                          offset: const Offset(0, 10),
                        )
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              _selectedDevice!.deviceId,
                              style: GoogleFonts.inter(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: AppTheme.textPrimaryColor,
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                              decoration: BoxDecoration(
                                color: _selectedDevice!.status == 'online' ? AppTheme.successColor.withOpacity(0.1) : AppTheme.errorColor.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                _selectedDevice!.status.toUpperCase(),
                                style: GoogleFonts.inter(
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                  color: _selectedDevice!.status == 'online' ? AppTheme.successColor : AppTheme.errorColor,
                                ),
                              ),
                            )
                          ],
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            const Icon(Icons.recycling_outlined, size: 16, color: AppTheme.textSecondaryColor),
                            const SizedBox(width: 8),
                            Text(
                              'Kepenuhan: ${_selectedDevice!.fillLevel}% | AI: ${_selectedDevice!.aiResult}',
                              style: GoogleFonts.inter(
                                fontSize: 12,
                                color: AppTheme.textSecondaryColor,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                )
            ],
          );
        }
      ),
    );
  }
}
