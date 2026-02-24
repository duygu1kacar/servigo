import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_text_styles.dart';
import '../../core/constants/app_strings.dart';
import '../../providers/auth_provider.dart';
import '../auth/login_screen.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final user = authProvider.userModel;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text(AppStrings.settings),
        backgroundColor: Colors.white,
        elevation: 0,
        foregroundColor: AppColors.textPrimary,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16.0),
        children: [
          _buildSectionHeader('Profil'),
          Card(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.person, color: AppColors.primary),
                  title: Text(user?.name ?? 'Kullanıcı Adı'),
                  subtitle: const Text('İsim Soyisim'),
                  trailing: const Icon(Icons.edit, size: 20),
                  onTap: () {},
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.email, color: AppColors.primary),
                  title: Text(user?.email ?? 'email@example.com'),
                  subtitle: const Text('E-posta'),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.phone, color: AppColors.primary),
                  title: Text(user?.phone ?? '+90 5XX XXX XX XX'),
                  subtitle: const Text('Telefon'),
                  trailing: const Icon(Icons.edit, size: 20),
                  onTap: () {},
                ),
              ],
            ),
          ),

          const SizedBox(height: 24),
          _buildSectionHeader('Navigasyon Ayarları'),
          Card(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              children: [
                SwitchListTile(
                  title: const Text('Sesli Yönlendirme'),
                  subtitle: const Text('Navigasyon sırasında sesli uyarılar'),
                  value: true,
                  activeTrackColor: AppColors.primary,
                  onChanged: (val) {},
                ),
                const Divider(height: 1),
                SwitchListTile(
                  title: const Text('Otoyol Kullan'),
                  subtitle: const Text('Rota hesaplarken otoyolları tercih et'),
                  value: true,
                  activeTrackColor: AppColors.primary,
                  onChanged: (val) {},
                ),
              ],
            ),
          ),

          const SizedBox(height: 24),
          Card(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(
                    Icons.lock,
                    color: AppColors.textSecondary,
                  ),
                  title: const Text('Şifre Değiştir'),
                  trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                  onTap: () {},
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.logout, color: AppColors.error),
                  title: const Text(
                    'Çıkış Yap',
                    style: TextStyle(color: AppColors.error),
                  ),
                  onTap: () async {
                    await authProvider.signOut();
                    if (context.mounted) {
                      Navigator.of(context).pushAndRemoveUntil(
                        MaterialPageRoute(builder: (_) => const LoginScreen()),
                        (route) => false,
                      );
                    }
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 8),
      child: Text(
        title,
        style: AppTextStyles.bodyMedium.copyWith(
          color: AppColors.textSecondary,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}
