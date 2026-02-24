import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_text_styles.dart';
import '../../core/constants/app_strings.dart';
import '../../core/utils/route_optimizer.dart';
import '../../core/services/maps_service.dart';
import '../../models/route_model.dart';
import '../../models/stop_model.dart';
import '../../models/student_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/route_provider.dart';
import '../../widgets/common/custom_button.dart';
import '../../widgets/common/custom_text_field.dart';
import '../../widgets/common/loading_indicator.dart';

class CreateRouteScreen extends StatefulWidget {
  const CreateRouteScreen({super.key});

  @override
  State<CreateRouteScreen> createState() => _CreateRouteScreenState();
}

class _CreateRouteScreenState extends State<CreateRouteScreen> {
  int _currentStep = 0;
  final _titleController = TextEditingController();
  RouteType _selectedType = RouteType.morning;

  LatLng? _startLocation;
  String _startAddress = '';
  LatLng? _endLocation;
  String _endAddress = '';

  final List<StopModel> _stops = [];
  OptimizedRoute? _optimizedRoute;

  final _mapsService = MapsService();

  // Step 1: Basic Info
  Widget _buildStep1() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CustomTextField(
            label: AppStrings.routeName,
            controller: _titleController,
            hint: 'Örn: Sabah - X Okulu',
          ),
          const SizedBox(height: 16),
          DropdownButtonFormField<RouteType>(
            value: _selectedType,
            decoration: InputDecoration(
              labelText: 'Tip',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            items: const [
              DropdownMenuItem(
                value: RouteType.morning,
                child: Text(AppStrings.morning),
              ),
              DropdownMenuItem(
                value: RouteType.evening,
                child: Text(AppStrings.evening),
              ),
            ],
            onChanged: (val) {
              setState(() => _selectedType = val!);
            },
          ),
          const SizedBox(height: 16),
          _buildLocationTile(
            title: AppStrings.startLocation,
            address: _startAddress,
            onTap: () => _pickLocation(isStart: true),
          ),
          const SizedBox(height: 16),
          _buildLocationTile(
            title: AppStrings.endLocation,
            address: _endAddress,
            onTap: () => _pickLocation(isStart: false),
          ),
          const SizedBox(height: 32),
          CustomButton(
            text: 'İleri',
            onPressed:
                (_titleController.text.isNotEmpty &&
                    _startLocation != null &&
                    _endLocation != null)
                ? () => setState(() => _currentStep = 1)
                : null,
          ),
        ],
      ),
    );
  }

  Widget _buildLocationTile({
    required String title,
    required String address,
    required VoidCallback onTap,
  }) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      title: Text(
        title,
        style: AppTextStyles.bodyMedium.copyWith(fontWeight: FontWeight.w500),
      ),
      subtitle: Container(
        padding: const EdgeInsets.all(12),
        margin: const EdgeInsets.only(top: 8),
        decoration: BoxDecoration(
          border: Border.all(color: AppColors.divider),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            const Icon(Icons.location_on, color: AppColors.primary),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                address.isEmpty ? 'Konum seçiniz' : address,
                style: AppTextStyles.bodyMedium,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            TextButton(
              onPressed: onTap,
              child: const Text(AppStrings.selectLocation),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _pickLocation({required bool isStart}) async {
    // TODO: Gerçek bir harita picker implemente edilmeli
    // Mocking location selection for now
    final mockLocation = isStart
        ? const LatLng(41.0082, 28.9784)
        : const LatLng(41.0150, 28.9800);
    final mockAddress = isStart ? 'Başlangıç Noktası (Mock)' : 'Okul (Mock)';

    setState(() {
      if (isStart) {
        _startLocation = mockLocation;
        _startAddress = mockAddress;
      } else {
        _endLocation = mockLocation;
        _endAddress = mockAddress;
      }
    });
  }

  // Step 2: Add Stops
  Widget _buildStep2() {
    return Column(
      children: [
        Expanded(
          child: ListView.builder(
            itemCount: _stops.length,
            itemBuilder: (context, index) {
              final stop = _stops[index];
              return ListTile(
                leading: CircleAvatar(child: Text('${index + 1}')),
                title: Text(stop.locationName),
                subtitle: Text('${stop.students.length} öğrenci'),
                trailing: IconButton(
                  icon: const Icon(Icons.delete, color: AppColors.error),
                  onPressed: () {
                    setState(() {
                      _stops.removeAt(index);
                    });
                  },
                ),
              );
            },
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              CustomButton(
                text: AppStrings.addStop,
                isOutlined: true,
                onPressed: _showAddStopDialog,
              ),
              const SizedBox(height: 16),
              CustomButton(
                text: 'Rotayı Oluştur',
                onPressed: _stops.length >= 2 ? _calculateRoute : null,
              ),
            ],
          ),
        ),
      ],
    );
  }

  void _showAddStopDialog() {
    // TODO: Durak ekleme dialogu (Harita + Form)
    // Mock stop adding
    setState(() {
      _stops.add(
        StopModel(
          id: const Uuid().v4(),
          routeId: '', // Sonra set edilecek
          order: _stops.length + 1,
          location: const LatLng(41.0100, 28.9790),
          locationName: 'Yeni Durak ${_stops.length + 1}',
          students: [
            StudentModel(
              id: 's${_stops.length}',
              name: 'Öğrenci ${_stops.length}',
              phone: '555',
            ),
          ],
        ),
      );
    });
  }

  Future<void> _calculateRoute() async {
    // Rota optimizasyonu simülasyonu
    final optimizer = RouteOptimizer(_mapsService);
    try {
      final route = await optimizer.optimizeRoute(
        start: _startLocation!,
        end: _endLocation!,
        stops: _stops,
      );

      setState(() {
        _optimizedRoute = route;
        _currentStep = 2;
      });
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Hata: $e')));
    }
  }

  // Step 3: Optimization & Save
  Widget _buildStep3() {
    if (_optimizedRoute == null) return const Center(child: LoadingIndicator());

    return Column(
      children: [
        Expanded(
          child: Column(
            children: [
              Container(
                height: 200,
                color: Colors.grey[200],
                child: const Center(child: Text('Harita Önizleme (TODO)')),
              ),
              Expanded(
                child: ReorderableListView(
                  onReorder: (oldIndex, newIndex) {
                    setState(() {
                      if (oldIndex < newIndex) {
                        newIndex -= 1;
                      }
                      final item = _optimizedRoute!.stops.removeAt(oldIndex);
                      _optimizedRoute!.stops.insert(newIndex, item);
                    });
                  },
                  children: List.generate(_optimizedRoute!.stops.length, (
                    index,
                  ) {
                    final stop = _optimizedRoute!.stops[index];
                    return ListTile(
                      key: ValueKey(stop.id),
                      leading: CircleAvatar(child: Text('${index + 1}')),
                      title: Text(stop.locationName),
                      subtitle: Text('${stop.students.length} öğrenci'),
                      trailing: const Icon(Icons.drag_handle),
                    );
                  }),
                ),
              ),
            ],
          ),
        ),
        Container(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Toplam: ${_optimizedRoute!.totalDistance} km - ~${_optimizedRoute!.estimatedDuration} dk',
                style: AppTextStyles.h3,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              CustomButton(text: AppStrings.saveRoute, onPressed: _saveRoute),
            ],
          ),
        ),
      ],
    );
  }

  Future<void> _saveRoute() async {
    final user = Provider.of<AuthProvider>(context, listen: false).userModel;
    if (user == null) return;

    final routeProvider = Provider.of<RouteProvider>(context, listen: false);

    final newRoute = RouteModel(
      id: '', // Firebase generate edecek
      userId: user.id,
      name: _titleController.text,
      type: _selectedType,
      startLocation: _startLocation!,
      startLocationAddress: _startAddress,
      endLocation: _endLocation!,
      endLocationAddress: _endAddress,
      order: routeProvider.routes.length + 1,
      totalDistanceMeters: (_optimizedRoute!.totalDistance * 1000).toInt(),
      estimatedDurationMinutes: _optimizedRoute!.estimatedDuration,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );

    await routeProvider.saveRouteWithStops(newRoute, _optimizedRoute!.stops);

    if (mounted) {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(AppStrings.createRoute),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            if (_currentStep > 0) {
              setState(() => _currentStep--);
            } else {
              Navigator.of(context).pop();
            }
          },
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Stepper Header
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _buildStepIndicator(0, 'Bilgiler'),
                  _buildStepIndicator(1, 'Duraklar'),
                  _buildStepIndicator(2, 'İncele'),
                ],
              ),
            ),
            const Divider(),
            Expanded(
              child: IndexedStack(
                index: _currentStep,
                children: [_buildStep1(), _buildStep2(), _buildStep3()],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStepIndicator(int step, String label) {
    final isActive = _currentStep >= step;
    return Column(
      children: [
        CircleAvatar(
          radius: 12,
          backgroundColor: isActive ? AppColors.primary : AppColors.divider,
          child: Text(
            '${step + 1}',
            style: const TextStyle(color: Colors.white, fontSize: 12),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: TextStyle(
            color: isActive ? AppColors.primary : AppColors.textSecondary,
            fontSize: 12,
            fontWeight: isActive ? FontWeight.bold : FontWeight.normal,
          ),
        ),
      ],
    );
  }
}
