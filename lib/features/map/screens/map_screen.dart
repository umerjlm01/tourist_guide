import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_colors.dart';

/// Map screen showing a destination's location with a marker.
/// Receives lat/lng/name via route query params.
class MapScreen extends StatefulWidget {
  final double latitude;
  final double longitude;
  final String destinationName;

  const MapScreen({
    super.key,
    required this.latitude,
    required this.longitude,
    required this.destinationName,
  });

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  GoogleMapController? _mapController;
  bool _isMapReady = false;

  late final CameraPosition _initialPosition;
  late final Set<Marker> _markers;

  @override
  void initState() {
    super.initState();
    _initialPosition = CameraPosition(
      target: LatLng(widget.latitude, widget.longitude),
      zoom: 13,
    );
    _markers = {
      Marker(
        markerId: const MarkerId('destination'),
        position: LatLng(widget.latitude, widget.longitude),
        infoWindow: InfoWindow(
          title: widget.destinationName,
          snippet: 'Tap for more info',
        ),
      ),
    };
  }

  @override
  void dispose() {
    _mapController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: Padding(
          padding: const EdgeInsets.all(8),
          child: CircleAvatar(
            backgroundColor: Colors.black.withValues(alpha: 0.5),
            child: IconButton(
              icon: const Icon(Icons.arrow_back_ios_new_rounded,
                  color: Colors.white, size: 16),
              onPressed: () => context.pop(),
            ),
          ),
        ),
        title: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: BoxDecoration(
            color: Colors.black.withValues(alpha: 0.5),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Text(
            widget.destinationName,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 15,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
      body: Stack(
        children: [
          GoogleMap(
            initialCameraPosition: _initialPosition,
            markers: _markers,
            mapType: MapType.normal,
            myLocationButtonEnabled: false,
            zoomControlsEnabled: false,
            onMapCreated: (controller) {
              _mapController = controller;
              setState(() => _isMapReady = true);
              // Show the info window automatically
              Future.delayed(const Duration(milliseconds: 500), () {
                controller.showMarkerInfoWindow(const MarkerId('destination'));
              });
            },
          ),

          // Loading overlay
          if (!_isMapReady)
            const Center(
              child: CircularProgressIndicator(color: AppColors.primary),
            ),

          // Bottom actions panel
          Positioned(
            bottom: 32,
            left: 20,
            right: 20,
            child: Row(
              children: [
                Expanded(
                  child: _MapActionButton(
                    icon: Icons.add_rounded,
                    label: 'Zoom In',
                    onTap: () => _mapController?.animateCamera(
                        CameraUpdate.zoomIn()),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _MapActionButton(
                    icon: Icons.remove_rounded,
                    label: 'Zoom Out',
                    onTap: () => _mapController?.animateCamera(
                        CameraUpdate.zoomOut()),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _MapActionButton(
                    icon: Icons.my_location_rounded,
                    label: 'Center',
                    onTap: () => _mapController?.animateCamera(
                      CameraUpdate.newLatLngZoom(
                        LatLng(widget.latitude, widget.longitude),
                        14,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MapActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _MapActionButton({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.15),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: AppColors.primary, size: 20),
            const SizedBox(height: 4),
            Text(
              label,
              style: const TextStyle(
                color: AppColors.primary,
                fontSize: 11,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
