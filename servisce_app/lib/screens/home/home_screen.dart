import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_text_styles.dart';
import '../../core/constants/app_strings.dart';
import '../../providers/auth_provider.dart';
import '../../providers/route_provider.dart';
import '../../widgets/common/custom_button.dart';
import '../../widgets/common/loading_indicator.dart';
import '../route/create_route_screen.dart';
import '../route/route_list_screen.dart';
import '../live_tracking/start_service_screen.dart';
import '../settings/settings_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final user = Provider.of<AuthProvider>(context, listen: false).userModel;
      if (user != null) {
        Provider.of<RouteProvider>(
          context,
          listen: false,
        ).listenToRoutes(user.id);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_currentIndex == 1) {
      return const SettingsScreen();
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text(AppStrings.appName),
        backgroundColor: Colors.white,
        elevation: 0,
        foregroundColor: AppColors.textPrimary,
        actions: [
          IconButton(
            icon: const Icon(Icons.person),
            onPressed: () {
              setState(() {
                _currentIndex = 1;
              });
            },
          ),
        ],
      ),
      body: Consumer<RouteProvider>(
        builder: (context, routeProvider, child) {
          if (routeProvider.isLoading && routeProvider.routes.isEmpty) {
            return const LoadingIndicator();
          }

          final defaultRoute = routeProvider.defaultRoute;

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (defaultRoute != null) ...[
                  Text('Varsayılan Güzergah', style: AppTextStyles.h3),
                  const SizedBox(height: 12),
                  Card(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    elevation: 2,
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(
                                defaultRoute.type.name == 'morning'
                                    ? Icons.wb_sunny
                                    : Icons.nights_stay,
                                color: AppColors.primary,
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  defaultRoute.name,
                                  style: AppTextStyles.h3,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Text(
                            '${(defaultRoute.totalDistanceMeters / 1000).toStringAsFixed(1)} km - ~${defaultRoute.estimatedDurationMinutes} dk',
                            style: AppTextStyles.bodyMedium,
                          ),
                          const SizedBox(height: 20),
                          CustomButton(
                            text: AppStrings.startService,
                            onPressed: () {
                              Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (_) =>
                                      StartServiceScreen(route: defaultRoute),
                                ),
                              );
                            },
                          ),
                        ],
                      ),
                    ),
                  ),
                ] else ...[
                  Center(
                    child: Padding(
                      padding: const EdgeInsets.all(32.0),
                      child: Text(
                        'Henüz bir güzergahınız yok. Lütfen yeni bir güzergah oluşturun.',
                        textAlign: TextAlign.center,
                        style: AppTextStyles.bodyMedium.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ),
                  ),
                ],

                const SizedBox(height: 24),
                const Divider(),
                const SizedBox(height: 16),

                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(AppStrings.routes, style: AppTextStyles.h3),
                    TextButton(
                      onPressed: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => const RouteListScreen(),
                          ),
                        );
                      },
                      child: const Text('Tümünü Gör'),
                    ),
                  ],
                ),

                const SizedBox(height: 8),

                ...routeProvider.routes
                    .take(3)
                    .map(
                      (route) => Card(
                        margin: const EdgeInsets.only(bottom: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: ListTile(
                          leading: CircleAvatar(
                            backgroundColor: AppColors.primary.withValues(
                              alpha: 0.1,
                            ),
                            child: Icon(
                              route.type.name == 'morning'
                                  ? Icons.wb_sunny
                                  : Icons.nights_stay,
                              color: AppColors.primary,
                              size: 20,
                            ),
                          ),
                          title: Text(
                            route.name,
                            style: AppTextStyles.bodyLarge,
                          ),
                          subtitle: Text(
                            '${(route.totalDistanceMeters / 1000).toStringAsFixed(1)} km',
                          ),
                          trailing: route.isDefault
                              ? const Icon(Icons.star, color: AppColors.warning)
                              : null,
                          onTap: () {
                            // TODO: Navigate to route detail/edit
                          },
                        ),
                      ),
                    ),
              ],
            ),
          );
        },
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.map),
            label: AppStrings.routes,
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.settings),
            label: AppStrings.settings,
          ),
        ],
      ),
      floatingActionButton: _currentIndex == 0
          ? FloatingActionButton(
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const CreateRouteScreen()),
                );
              },
              backgroundColor: AppColors.primary,
              child: const Icon(Icons.add),
            )
          : null,
    );
  }
}
