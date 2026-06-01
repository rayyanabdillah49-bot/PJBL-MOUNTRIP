import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:geolocator/geolocator.dart';

class MapPage extends StatefulWidget {
  final double? latitude;
  final double? longitude;
  final String? mountainName;

  const MapPage({super.key, this.latitude, this.longitude, this.mountainName});

  @override
  State<MapPage> createState() => _MapPageState();
}

class _MapPageState extends State<MapPage> {
  final MapController _mapController = MapController();
  LatLng? _userLocation;
  bool _loadingLocation = false;

  @override
  void initState() {
    super.initState();
    _getUserLocation();
  }

  Future<void> _getUserLocation() async {
    setState(() => _loadingLocation = true);
    try {
      LocationPermission perm = await Geolocator.checkPermission();
      if (perm == LocationPermission.denied) {
        perm = await Geolocator.requestPermission();
      }
      if (perm == LocationPermission.whileInUse || perm == LocationPermission.always) {
        final pos = await Geolocator.getCurrentPosition(
          desiredAccuracy: LocationAccuracy.medium,
        );
        if (mounted) setState(() => _userLocation = LatLng(pos.latitude, pos.longitude));
      }
    } catch (_) {}
    if (mounted) setState(() => _loadingLocation = false);
  }

  @override
  Widget build(BuildContext context) {
    final centerLat = widget.latitude ?? -7.9425;
    final centerLng = widget.longitude ?? 112.9530;
    final center = LatLng(centerLat, centerLng);

    return Scaffold(
      backgroundColor: const Color(0xFFF9F7F7),
      body: SafeArea(
        child: Column(
          children: [
            // HEADER
            Container(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
              decoration: const BoxDecoration(
                color: Color(0xFF112D4E),
                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(22),
                  bottomRight: Radius.circular(22),
                ),
              ),
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white),
                    onPressed: () => Navigator.pop(context),
                    splashRadius: 24,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    widget.mountainName != null ? "Peta ${widget.mountainName}" : "Peta Pendakian",
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                    ),
                  ),
                  const Spacer(),
                  if (_loadingLocation)
                    const SizedBox(
                      width: 20, height: 20,
                      child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                    )
                  else
                    IconButton(
                      icon: const Icon(Icons.my_location, color: Colors.white, size: 26),
                      tooltip: 'Lokasi Saya',
                      splashRadius: 24,
                      onPressed: () {
                        if (_userLocation != null) {
                          _mapController.move(_userLocation!, 14);
                        } else {
                          _getUserLocation();
                        }
                      },
                    ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            // PETA
            Expanded(
              child: Container(
                margin: const EdgeInsets.symmetric(horizontal: 16),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.12),
                      blurRadius: 16,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(20),
                  child: FlutterMap(
                    mapController: _mapController,
                    options: MapOptions(
                      initialCenter: center,
                      initialZoom: 13,
                    ),
                    children: [
                      TileLayer(
                        urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                        userAgentPackageName: 'com.mountrip.app',
                        additionalOptions: const {'User-Agent': 'MountripApp/1.0'},
                      ),
                      MarkerLayer(
                        markers: [
                          // Marker gunung
                          Marker(
                            point: center,
                            width: 44,
                            height: 44,
                            child: const Icon(Icons.location_pin, color: Color(0xFFF44336), size: 44),
                          ),
                          // Marker user
                          if (_userLocation != null)
                            Marker(
                              point: _userLocation!,
                              width: 36,
                              height: 36,
                              child: Container(
                                decoration: BoxDecoration(
                                  color: Colors.blue,
                                  shape: BoxShape.circle,
                                  border: Border.all(color: Colors.white, width: 2),
                                  boxShadow: [
                                    BoxShadow(color: Colors.blue.withOpacity(0.4), blurRadius: 8),
                                  ],
                                ),
                                child: const Icon(Icons.person, color: Colors.white, size: 18),
                              ),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),

            const SizedBox(height: 12),

            // INFO LOKASI USER
            if (_userLocation != null)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.06), blurRadius: 8)],
                  ),
                  child: Row(children: [
                    const Icon(Icons.my_location, size: 16, color: Color(0xFF3F72AF)),
                    const SizedBox(width: 8),
                    Text(
                      'Posisi kamu: ${_userLocation!.latitude.toStringAsFixed(4)}, ${_userLocation!.longitude.toStringAsFixed(4)}',
                      style: const TextStyle(fontSize: 12, color: Color(0xFF3F72AF), fontWeight: FontWeight.w600),
                    ),
                  ]),
                ),
              ),

            const SizedBox(height: 12),

            // NAVIGASI CEPAT
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.06), blurRadius: 10, offset: const Offset(0, 4))],
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      _buildNavButton(icon: Icons.hiking, label: "Jalur\nPendakian", color: const Color(0xFF3F72AF)),
                      _buildNavButton(icon: Icons.hotel, label: "Penginapan", color: const Color(0xFF1560BD)),
                      _buildNavButton(icon: Icons.restaurant, label: "Warung", color: const Color(0xFF00695C)),
                    ],
                  ),
                ),
              ),
            ),

            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildNavButton({required IconData icon, required String label, required Color color}) {
    return Column(
      children: [
        Container(
          width: 52, height: 52,
          decoration: BoxDecoration(color: color.withOpacity(0.1), shape: BoxShape.circle),
          child: Icon(icon, size: 26, color: color),
        ),
        const SizedBox(height: 8),
        Text(label, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: color, height: 1.3), textAlign: TextAlign.center),
      ],
    );
  }
}