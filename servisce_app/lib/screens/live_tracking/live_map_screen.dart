import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_text_styles.dart';
import '../../core/constants/app_strings.dart';
import '../../models/stop_model.dart';
import '../../providers/active_session_provider.dart';
import '../../providers/location_provider.dart';

class LiveMapScreen extends StatefulWidget {
  const LiveMapScreen({super.key});

  @override
  State<LiveMapScreen> createState() => _LiveMapScreenState();
}

class _LiveMapScreenState extends State<LiveMapScreen> {
  GoogleMapController? _mapController;
  final Set<Marker> _markers = {};
  final Set<Polyline> _polylines = {};

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final sessionProvider = Provider.of<ActiveSessionProvider>(
        context,
        listen: false,
      );
      final locationProvider = Provider.of<LocationProvider>(
        context,
        listen: false,
      );

      if (sessionProvider.activeSession != null) {
        locationProvider.startTracking(
          sessionId: sessionProvider.activeSession!.id,
        );
        _updateMarkers();
        // TODO: Rota polylines çiz
      }
    });
  }

  void _updateMarkers() {
    final sessionProvider = Provider.of<ActiveSessionProvider>(
      context,
      listen: false,
    );
    final stops = sessionProvider.sessionStops;

    setState(() {
      _markers.clear();
      for (var stop in stops) {
        _markers.add(
          Marker(
            markerId: MarkerId(stop.id),
            position: stop.location,
            icon: BitmapDescriptor.defaultMarkerWithHue(
              stop.status == StopStatus.pickedUp
                  ? BitmapDescriptor.hueGreen
                  : stop.status == StopStatus.skipped
                  ? BitmapDescriptor.hueOrange
                  : stop.status == StopStatus.cancelled
                  ? BitmapDescriptor.hueViolet
                  : BitmapDescriptor.hueRed,
            ),
            infoWindow: InfoWindow(title: stop.locationName),
          ),
        );
      }
    });
  }

  void _onMapCreated(GoogleMapController controller) {
    _mapController = controller;
  }

  // Kamera güncellemesi locationProvider dinleyerek yapılacak (Consumer içinde)

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Consumer2<ActiveSessionProvider, LocationProvider>(
        builder: (context, sessionProvider, locationProvider, child) {
          if (sessionProvider.activeSession == null) {
            return const Center(child: Text('Aktif servis bulunamadı'));
          }

          final stops = sessionProvider.sessionStops;
          final currentIndex = sessionProvider.activeSession!.currentStopIndex;
          StopModel? nextStop;
          if (currentIndex < stops.length) {
            nextStop = stops[currentIndex];
          }

          // Konum güncellendiğinde kamerayı oraya taşı
          if (locationProvider.currentPosition != null &&
              _mapController != null) {
            // Çok sık kamera hareketi kullanıcıyı rahatsız edebilir,
            // sadece ilk açılışta veya kullanıcı "Konumuma Git" derse yapmak daha iyi olabilir.
            // Veya "Follow Me" modu eklenebilir.
            // Şimdilik basitlik için update etmiyoruz sürekli.
          }

          return Stack(
            children: [
              GoogleMap(
                initialCameraPosition: const CameraPosition(
                  target: LatLng(41.0082, 28.9784), // Default Istanbul
                  zoom: 13,
                ),
                onMapCreated: _onMapCreated,
                markers: _markers,
                polylines: _polylines,
                myLocationEnabled: true,
                myLocationButtonEnabled: false,
                trafficEnabled: true,
              ),

              // Üst Bar (Navigasyon Bilgisi)
              if (nextStop != null)
                Positioned(
                  top: 50,
                  left: 16,
                  right: 16,
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: const [
                        BoxShadow(blurRadius: 10, color: Colors.black12),
                      ],
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.navigation, color: AppColors.primary),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                AppStrings.nextStop,
                                style: AppTextStyles.bodyMedium.copyWith(
                                  color: AppColors.textSecondary,
                                ),
                              ),
                              Text(
                                nextStop.locationName,
                                style: AppTextStyles.h3,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),
                        // Mesafe hesaplama eklenebilir
                      ],
                    ),
                  ),
                ),

              // Alt Kart (Draggable)
              DraggableScrollableSheet(
                initialChildSize: 0.35,
                minChildSize: 0.15,
                maxChildSize: 0.8,
                builder: (context, scrollController) {
                  return Container(
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.vertical(
                        top: Radius.circular(20),
                      ),
                      boxShadow: [
                        BoxShadow(blurRadius: 10, color: Colors.black26),
                      ],
                    ),
                    child: ListView(
                      controller: scrollController,
                      padding: const EdgeInsets.all(20),
                      children: [
                        Center(
                          child: Container(
                            width: 40,
                            height: 4,
                            decoration: BoxDecoration(
                              color: AppColors.divider,
                              borderRadius: BorderRadius.circular(2),
                            ),
                          ),
                        ),
                        const SizedBox(height: 20),

                        if (nextStop != null) ...[
                          Text('Sonraki Durak', style: AppTextStyles.h3),
                          const SizedBox(height: 12),
                          // Öğrenci Listesi
                          ...nextStop.students.map(
                            (s) => ListTile(
                              leading: CircleAvatar(child: Text(s.name[0])),
                              title: Text(s.name),
                              subtitle: Text(s.phone),
                            ),
                          ),

                          const SizedBox(height: 24),
                          Row(
                            children: [
                              Expanded(
                                child: ElevatedButton.icon(
                                  onPressed: () {
                                    sessionProvider.markStopAsPickedUp(
                                      nextStop!.id,
                                    );
                                    _updateMarkers();
                                  },
                                  icon: const Icon(Icons.check_circle),
                                  label: const Text(AppStrings.pickedUp),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: AppColors.success,
                                    minimumSize: const Size(0, 56),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: OutlinedButton.icon(
                                  onPressed: () {
                                    sessionProvider.markStopAsSkipped(
                                      nextStop!.id,
                                    );
                                    _updateMarkers();
                                  },
                                  icon: const Icon(Icons.skip_next),
                                  label: const Text(AppStrings.skipped),
                                  style: OutlinedButton.styleFrom(
                                    minimumSize: const Size(0, 56),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          OutlinedButton.icon(
                            onPressed: () {
                              sessionProvider.markStopAsCancelled(nextStop!.id);
                              _updateMarkers();
                            },
                            icon: const Icon(Icons.cancel),
                            label: const Text(AppStrings.cancelled),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: AppColors.error,
                              minimumSize: const Size(double.infinity, 48),
                            ),
                          ),
                        ] else ...[
                          const Center(
                            child: Column(
                              children: [
                                Icon(
                                  Icons.check_circle,
                                  size: 64,
                                  color: AppColors.success,
                                ),
                                SizedBox(height: 16),
                                Text(
                                  'Tüm duraklar tamamlandı!',
                                  style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],

                        const SizedBox(height: 24),
                        const Divider(),
                        const SizedBox(height: 16),

                        ElevatedButton.icon(
                          onPressed: () async {
                            await sessionProvider.endSession();
                            locationProvider.stopTracking();
                            if (mounted) Navigator.of(context).pop();
                          },
                          icon: const Icon(Icons.stop_circle),
                          label: const Text(AppStrings.finishService),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.error,
                            minimumSize: const Size(double.infinity, 56),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ],
          );
        },
      ),
    );
  }
}
