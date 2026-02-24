import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_text_styles.dart';
import '../../core/constants/app_strings.dart';
import '../../providers/route_provider.dart';
import 'create_route_screen.dart';

class RouteListScreen extends StatelessWidget {
  const RouteListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text(AppStrings.routes),
        backgroundColor: Colors.white,
        elevation: 0,
        foregroundColor: AppColors.textPrimary,
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.of(
            context,
          ).push(MaterialPageRoute(builder: (_) => const CreateRouteScreen()));
        },
        backgroundColor: AppColors.primary,
        child: const Icon(Icons.add),
      ),
      body: Consumer<RouteProvider>(
        builder: (context, routeProvider, child) {
          final routes = routeProvider.routes;

          if (routes.isEmpty) {
            return Center(
              child: Text(
                'Henüz kayıtlı güzergah yok',
                style: AppTextStyles.bodyMedium.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: routes.length,
            itemBuilder: (context, index) {
              final route = routes[index];
              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: AppColors.primary.withValues(alpha: 0.1),
                    child: Icon(
                      route.type.name == 'morning'
                          ? Icons.wb_sunny
                          : Icons.nights_stay,
                      color: AppColors.primary,
                      size: 20,
                    ),
                  ),
                  title: Text(route.name, style: AppTextStyles.bodyLarge),
                  subtitle: Text(
                    '${(route.totalDistanceMeters / 1000).toStringAsFixed(1)} km - ${route.estimatedDurationMinutes} dk',
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (route.isDefault)
                        const Icon(Icons.star, color: AppColors.warning),
                      PopupMenuButton(
                        itemBuilder: (context) => [
                          const PopupMenuItem(
                            value: 'edit',
                            child: Text(AppStrings.edit),
                          ),
                          const PopupMenuItem(
                            value: 'delete',
                            child: Text(AppStrings.delete),
                          ),
                        ],
                        onSelected: (value) {
                          // TODO: Implement Edit/Delete
                        },
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
