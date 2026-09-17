import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:cropai/core/theme/app_theme.dart';
import 'package:cropai/core/widgets/app_background.dart';
import 'package:cropai/core/widgets/glass_card.dart';
import 'package:cropai/core/widgets/animated_button.dart';
import 'package:cropai/core/l10n/locale_provider.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});
  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  bool _smsAlerts = true;
  bool _pushNotifs = true;
  bool _offlineMode = false;

  String _farmerName = 'Loading...';
  String _farmerPhone = '...';
  String _farmerEmail = '';
  String _farmerInitials = 'GU';
  String _location = 'Searching...';

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  Future<void> _loadUserData() async {
    final prefs = await SharedPreferences.getInstance();
    final name = prefs.getString('user_name') ?? 'Guest User';
    final phone = prefs.getString('user_phone') ?? '+91 00000 00000';
    final email = prefs.getString('user_email') ?? '';
    final state = prefs.getString('user_state') ?? 'Unknown State';
    final district = prefs.getString('user_district') ?? 'Unknown District';

    String initials = 'GU';
    if (name.isNotEmpty && name != 'Guest User') {
      final parts = name.split(' ');
      if (parts.length > 1) {
        initials = '${parts[0][0]}${parts[1][0]}'.toUpperCase();
      } else {
        initials = name.substring(0, name.length >= 2 ? 2 : 1).toUpperCase();
      }
    }

    if (mounted) {
      setState(() {
        _farmerName = name;
        _farmerPhone = phone;
        _farmerEmail = email;
        _farmerInitials = initials;
        _location = '$district, $state';
      });
    }
  }
  void _openEditProfile() {
    final nameCtrl = TextEditingController(text: _farmerName);
    final phoneCtrl = TextEditingController(text: _farmerPhone);
    final emailCtrl = TextEditingController(text: _farmerEmail);
    final passCtrl = TextEditingController();
    final confirmCtrl = TextEditingController();
    bool obscurePass = true;
    bool obscureConfirm = true;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setBS) => Padding(
          padding: EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom),
          child: Container(
            decoration: BoxDecoration(
              color: const Color(0xFF0F2211),
              borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
              border: Border.all(color: AppColors.primary.withOpacity(0.2)),
            ),
            padding: const EdgeInsets.fromLTRB(24, 20, 24, 32),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 40, height: 4,
                      margin: const EdgeInsets.only(bottom: 20),
                      decoration: BoxDecoration(
                        color: Theme.of(context).colorScheme.onSurface.withOpacity(0.24),
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  Text(
                    'Edit Profile'.tr(ctx),
                    style: TextStyle(fontFamily: 'Poppins', fontSize: 20, fontWeight: FontWeight.w700, color: Theme.of(context).colorScheme.onSurface),
                  ),
                  const SizedBox(height: 20),
                  _editField(nameCtrl, 'Full Name'.tr(ctx), Icons.person_rounded),
                  const SizedBox(height: 14),
                  _editField(phoneCtrl, 'Mobile Number'.tr(ctx), Icons.phone_rounded, keyboardType: TextInputType.phone),
                  const SizedBox(height: 14),
                  _editField(emailCtrl, 'Email Address'.tr(ctx), Icons.email_rounded, keyboardType: TextInputType.emailAddress),
                  const SizedBox(height: 14),
                  _passwordField(passCtrl, 'New Password'.tr(ctx), obscurePass, () => setBS(() => obscurePass = !obscurePass)),
                  const SizedBox(height: 14),
                  _passwordField(confirmCtrl, 'Confirm Password'.tr(ctx), obscureConfirm, () => setBS(() => obscureConfirm = !obscureConfirm)),
                  const SizedBox(height: 24),
                  AnimatedGlassButton(
                    label: 'Save Changes'.tr(ctx),
                    icon: Icons.save_rounded,
                    gradient: AppColors.primaryGradient,
                    onPressed: () async {
                      if (passCtrl.text.isNotEmpty && passCtrl.text != confirmCtrl.text) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Passwords do not match'), backgroundColor: AppColors.danger),
                        );
                        return;
                      }
                      final prefs = await SharedPreferences.getInstance();
                      await prefs.setString('user_name', nameCtrl.text.trim());
                      await prefs.setString('user_phone', phoneCtrl.text.trim());
                      await prefs.setString('user_email', emailCtrl.text.trim());
                      if (passCtrl.text.isNotEmpty) {
                        await prefs.setString('user_password', passCtrl.text);
                      }
                      Navigator.pop(ctx);
                      _loadUserData();
                      if (mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Profile updated ✓'), backgroundColor: AppColors.success),
                        );
                      }
                    },
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _editField(TextEditingController ctrl, String label, IconData icon,
      {TextInputType keyboardType = TextInputType.text}) {
    return TextField(
      controller: ctrl,
      keyboardType: keyboardType,
      style: TextStyle(color: Theme.of(context).colorScheme.onSurface, fontFamily: 'Nunito'),
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, color: AppColors.primary, size: 20),
      ),
    );
  }

  Widget _passwordField(TextEditingController ctrl, String label, bool obscure, VoidCallback toggle) {
    return TextField(
      controller: ctrl,
      obscureText: obscure,
      style: TextStyle(color: Theme.of(context).colorScheme.onSurface, fontFamily: 'Nunito'),
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: const Icon(Icons.lock_rounded, color: AppColors.primary, size: 20),
        suffixIcon: IconButton(
          icon: Icon(obscure ? Icons.visibility_off_rounded : Icons.visibility_rounded, color: Theme.of(context).colorScheme.onSurface.withOpacity(0.38), size: 18),
          onPressed: toggle,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final localeProvider = context.watch<LocaleProvider>();

    return AppBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          title: Text('Profile & Settings'.tr(context)),
          leading: BackButton(onPressed: () => context.go('/home')),
        ),
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                GlassCard(
                  gradient: LinearGradient(
                    colors: [AppColors.primary.withOpacity(0.2), AppColors.primaryDark.withOpacity(0.1)],
                    begin: Alignment.topLeft, end: Alignment.bottomRight,
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 72, height: 72,
                        decoration: BoxDecoration(gradient: AppColors.primaryGradient, borderRadius: AppRadius.largeBR),
                        child: Center(child: Text(_farmerInitials, style: TextStyle(fontFamily: 'Poppins', fontWeight: FontWeight.w700, color: Theme.of(context).colorScheme.onSurface, fontSize: 26))),
                      ),
                      const SizedBox(width: AppSpacing.md),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(_farmerName, style: TextStyle(fontFamily: 'Poppins', fontSize: 18, fontWeight: FontWeight.w700, color: Theme.of(context).colorScheme.onSurface)),
                            Text(_farmerPhone, style: TextStyle(fontFamily: 'Nunito', fontSize: 13, color: Theme.of(context).colorScheme.onSurface.withOpacity(0.54))),
                            if (_farmerEmail.isNotEmpty)
                              Text(_farmerEmail, style: TextStyle(fontFamily: 'Nunito', fontSize: 12, color: Theme.of(context).colorScheme.onSurface.withOpacity(0.38))),
                            Text(_location, style: TextStyle(fontFamily: 'Nunito', fontSize: 12, color: Theme.of(context).colorScheme.onSurface.withOpacity(0.38))),
                          ],
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.edit_rounded, color: AppColors.primary),
                        tooltip: 'Edit Profile',
                        onPressed: _openEditProfile,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                Row(
                  children: [
                    Expanded(child: StatCard(title: 'My Farms'.tr(context), value: '2', icon: Icons.grass_rounded, color: AppColors.primary)),
                    const SizedBox(width: 12),
                    Expanded(child: StatCard(title: 'My Predictions'.tr(context), value: '12', icon: Icons.psychology_rounded, color: AppColors.info)),
                    const SizedBox(width: 12),
                    Expanded(child: StatCard(title: 'Seasons'.tr(context), value: '8', icon: Icons.calendar_month_rounded, color: AppColors.accent)),
                  ],
                ),
                const SizedBox(height: AppSpacing.lg),
                SectionHeader(title: 'Language'.tr(context), icon: Icons.language_rounded),
                const SizedBox(height: 8),
                GlassCard(
                  child: Wrap(
                    spacing: 10, runSpacing: 10,
                    children: [
                      {'code': 'en', 'native': 'English', 'sub': 'English'},
                      {'code': 'hi', 'native': 'हिंदी', 'sub': 'Hindi'},
                      {'code': 'mr', 'native': 'मराठी', 'sub': 'Marathi'},
                    ].map((lang) {
                      final sel = localeProvider.languageCode == lang['code'];
                      return GestureDetector(
                        onTap: () {
                          localeProvider.setLocale(Locale(lang['code']!));
                        },
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                          decoration: BoxDecoration(
                            color: sel ? AppColors.primary.withOpacity(0.2) : AppColors.glassWhite,
                            borderRadius: AppRadius.chipBR,
                            border: Border.all(color: sel ? AppColors.primary : AppColors.glassBorder, width: sel ? 2 : 1),
                          ),
                          child: Column(
                            children: [
                              Text(lang['native']!, style: TextStyle(fontFamily: 'Poppins', fontSize: 14, fontWeight: FontWeight.w600, color: sel ? AppColors.primary : Theme.of(context).colorScheme.onSurface)),
                              Text(lang['sub']!, style: TextStyle(fontFamily: 'Nunito', fontSize: 11, color: sel ? AppColors.primary.withOpacity(0.7) : Theme.of(context).colorScheme.onSurface.withOpacity(0.38))),
                            ],
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                SectionHeader(title: 'Notifications & Offline'.tr(context), icon: Icons.settings_rounded),
                const SizedBox(height: 8),
                GlassCard(
                  child: Column(
                    children: [
                      _settingToggle('Push Notifications'.tr(context), 'Real-time farming alerts', Icons.notifications_rounded, _pushNotifs, (v) => setState(() => _pushNotifs = v)),
                      Divider(color: Theme.of(context).colorScheme.onSurface.withOpacity(0.1), height: 24),
                      _settingToggle('SMS Alerts'.tr(context), 'For areas with limited internet', Icons.sms_rounded, _smsAlerts, (v) => setState(() => _smsAlerts = v)),
                      Divider(color: Theme.of(context).colorScheme.onSurface.withOpacity(0.1), height: 24),
                      _settingToggle('Offline Mode'.tr(context), 'Use cached data without internet', Icons.wifi_off_rounded, _offlineMode, (v) => setState(() => _offlineMode = v)),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                GlassCard(
                  child: Column(
                    children: [
                      _menuItem(Icons.shield_rounded, 'Privacy Policy'.tr(context), AppColors.info, () => context.push('/privacy')),
                      Divider(color: Theme.of(context).colorScheme.onSurface.withOpacity(0.1), height: 12),
                      _menuItem(Icons.gavel_rounded, 'Terms & Conditions', AppColors.primaryLight, () => context.push('/terms')),
                      Divider(color: Theme.of(context).colorScheme.onSurface.withOpacity(0.1), height: 12),
                      _menuItem(Icons.cookie_outlined, 'Cookie & Storage Policy', AppColors.accent, () => context.push('/cookies')),
                      Divider(color: Theme.of(context).colorScheme.onSurface.withOpacity(0.1), height: 12),
                      _menuItem(Icons.help_rounded, 'Help & Support'.tr(context), AppColors.accent, () => _showDialog('Help & Support'.tr(context), 'Need assistance? Email support@cropai.app or call our toll-free farmer helpline at 1800-FARM-HELP.')),
                      Divider(color: Theme.of(context).colorScheme.onSurface.withOpacity(0.1), height: 12),
                      _menuItem(Icons.logout_rounded, 'Sign Out'.tr(context), AppColors.danger, () => context.go('/login')),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                Center(
                  child: Text('CropAI v1.0.0  ·  AI-Powered Farming Intelligence', style: TextStyle(fontFamily: 'Nunito', fontSize: 11, color: Theme.of(context).colorScheme.onSurface.withOpacity(0.24))),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showDialog(String title, String content) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.bgDark2,
        title: Text(title, style: TextStyle(color: Theme.of(context).colorScheme.onSurface, fontFamily: 'Poppins', fontWeight: FontWeight.w700)),
        content: Text(content, style: TextStyle(color: Theme.of(context).colorScheme.onSurface.withOpacity(0.8), fontFamily: 'Nunito', height: 1.5)),
        actions: [
          ElevatedButton(
            onPressed: () => Navigator.pop(context),
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  Widget _settingToggle(String title, String sub, IconData icon, bool value, void Function(bool) onChanged) {
    return Row(
      children: [
        Container(padding: const EdgeInsets.all(8), decoration: BoxDecoration(color: AppColors.primary.withOpacity(0.1), borderRadius: AppRadius.smallBR), child: Icon(icon, color: AppColors.primary, size: 18)),
        const SizedBox(width: 12),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(title, style: TextStyle(fontFamily: 'Poppins', fontWeight: FontWeight.w500, color: Theme.of(context).colorScheme.onSurface, fontSize: 13)),
          Text(sub, style: TextStyle(fontFamily: 'Nunito', fontSize: 11, color: Theme.of(context).colorScheme.onSurface.withOpacity(0.38))),
        ])),
        Switch(value: value, onChanged: onChanged, activeThumbColor: AppColors.primary),
      ],
    );
  }

  Widget _menuItem(IconData icon, String label, Color color, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          children: [
            Container(padding: const EdgeInsets.all(8), decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: AppRadius.smallBR), child: Icon(icon, color: color, size: 18)),
            const SizedBox(width: 12),
            Expanded(child: Text(label, style: TextStyle(fontFamily: 'Poppins', fontWeight: FontWeight.w500, color: Theme.of(context).colorScheme.onSurface, fontSize: 13))),
            Icon(Icons.chevron_right_rounded, color: Theme.of(context).colorScheme.onSurface.withOpacity(0.24), size: 18),
          ],
        ),
      ),
    );
  }
}
