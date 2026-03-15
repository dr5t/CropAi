import 'dart:io';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:image_picker/image_picker.dart';
import 'package:cropai/core/theme/app_theme.dart';
import 'package:cropai/core/widgets/app_background.dart';
import 'package:cropai/core/widgets/glass_card.dart';
import 'package:cropai/core/widgets/animated_button.dart';

class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});
  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  final _stats = [
    {'label': 'Farmers', 'value': '1,248', 'icon': Icons.people_rounded, 'color': AppColors.primary, 'trend': '+12%', 'route': '/records'},
    {'label': 'Predictions', 'value': '4,892', 'icon': Icons.psychology_rounded, 'color': AppColors.info, 'trend': '+28%', 'route': '/records'},
    {'label': 'Farms', 'value': '3,104', 'icon': Icons.grass_rounded, 'color': AppColors.accent, 'trend': '+8%', 'route': '/farms'},
    {'label': 'Alerts', 'value': '892', 'icon': Icons.notifications_rounded, 'color': AppColors.danger, 'trend': '+35%', 'route': '/alerts'},
  ];

  final _recentPredictions = [
    {'farmer': 'Rajesh Kumar', 'crop': 'Wheat 🌾', 'cropId': 'wheat', 'yield': '8.3 t', 'risk': 'Low', 'district': 'Nashik'},
    {'farmer': 'Sunita Devi', 'crop': 'Rice 🍚', 'cropId': 'rice', 'yield': '12.1 t', 'risk': 'Medium', 'district': 'Raipur'},
    {'farmer': 'Mohan Patel', 'crop': 'Maize 🌽', 'cropId': 'maize', 'yield': '6.8 t', 'risk': 'Low', 'district': 'Indore'},
    {'farmer': 'Priya Sharma', 'crop': 'Cotton ☁️', 'cropId': 'cotton', 'yield': '3.4 t', 'risk': 'High', 'district': 'Akola'},
    {'farmer': 'Ravi Singh', 'crop': 'Soybean 🫘', 'cropId': 'soybean', 'yield': '5.2 t', 'risk': 'Low', 'district': 'Bhopal'},
  ];

  List<Map<String, String>> _usersData = [];

  Future<void> _loadUsers() async {
    final prefs = await SharedPreferences.getInstance();
    final name = prefs.getString('user_name');
    final phone = prefs.getString('user_phone');
    final email = prefs.getString('user_email') ?? '';
    final role = prefs.getString('user_role') ?? 'User';
    final List<Map<String, String>> stored = [];
    final count = prefs.getInt('admin_users_count') ?? 0;
    for (int i = 0; i < count; i++) {
      stored.add({
        'name': prefs.getString('admin_user_${i}_name') ?? '',
        'phone': prefs.getString('admin_user_${i}_phone') ?? '',
        'email': prefs.getString('admin_user_${i}_email') ?? '',
        'role': prefs.getString('admin_user_${i}_role') ?? 'User',
        'id': 'admin_$i',
      });
    }

    setState(() {
      _usersData = [
        if (name != null) {
          'name': name, 'phone': phone ?? 'N/A',
          'email': email, 'role': role, 'id': 'device_user'
        },
        if (stored.isEmpty) ...[
          {'name': 'Sunita Devi', 'phone': '+91 91234 56789', 'email': 'sunita@mail.com', 'role': 'Vendor', 'id': 'seed_0'},
          {'name': 'Mohan Patel', 'phone': '+91 99887 77665', 'email': 'mohan@mail.com', 'role': 'Govt. Sales', 'id': 'seed_1'},
          {'name': 'Ravi Singh',  'phone': '+91 88776 65544', 'email': 'ravi@mail.com',  'role': 'User', 'id': 'seed_2'},
        ] else ...stored,
      ];
    });
  }

  Future<void> _saveAdminUsers() async {
    final prefs = await SharedPreferences.getInstance();
    final toSave = _usersData.where((u) => u['id'] != 'device_user' && !(u['id'] ?? '').startsWith('seed_')).toList();
    await prefs.setInt('admin_users_count', toSave.length);
    for (int i = 0; i < toSave.length; i++) {
      await prefs.setString('admin_user_${i}_name', toSave[i]['name'] ?? '');
      await prefs.setString('admin_user_${i}_phone', toSave[i]['phone'] ?? '');
      await prefs.setString('admin_user_${i}_email', toSave[i]['email'] ?? '');
      await prefs.setString('admin_user_${i}_role', toSave[i]['role'] ?? 'User');
    }
  }

  void _showEditUserDialog(int index) {
    final user = Map<String, String>.from(_usersData[index]);
    final nameCtrl = TextEditingController(text: user['name']);
    final phoneCtrl = TextEditingController(text: user['phone']);
    final emailCtrl = TextEditingController(text: user['email']);
    String role = user['role'] ?? 'User';

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setD) => AlertDialog(
          backgroundColor: const Color(0xFF0F2211),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: Text('Edit User', style: TextStyle(fontFamily: 'Poppins', color: Theme.of(context).colorScheme.onSurface, fontWeight: FontWeight.w700)),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _adminField(nameCtrl, 'Full Name', Icons.person_rounded),
                const SizedBox(height: 12),
                _adminField(phoneCtrl, 'Phone', Icons.phone_rounded, keyboard: TextInputType.phone),
                const SizedBox(height: 12),
                _adminField(emailCtrl, 'Email', Icons.email_rounded, keyboard: TextInputType.emailAddress),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  initialValue: role,
                  dropdownColor: const Color(0xFF0F2211),
                  style: TextStyle(color: Theme.of(context).colorScheme.onSurface, fontFamily: 'Poppins'),
                  decoration: const InputDecoration(labelText: 'Role', prefixIcon: Icon(Icons.badge_rounded, color: AppColors.primary, size: 18)),
                  items: ['User', 'Vendor', 'Govt. Sales']
                      .map((r) => DropdownMenuItem(value: r, child: Text(r)))
                      .toList(),
                  onChanged: (v) => setD(() => role = v ?? role),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: Text('Cancel', style: TextStyle(color: Theme.of(context).colorScheme.onSurface.withOpacity(0.54)))),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
              onPressed: () async {
                setState(() {
                  _usersData[index]['name'] = nameCtrl.text.trim();
                  _usersData[index]['phone'] = phoneCtrl.text.trim();
                  _usersData[index]['email'] = emailCtrl.text.trim();
                  _usersData[index]['role'] = role;
                });
                if (_usersData[index]['id'] == 'device_user') {
                  final prefs = await SharedPreferences.getInstance();
                  await prefs.setString('user_name', nameCtrl.text.trim());
                  await prefs.setString('user_phone', phoneCtrl.text.trim());
                  await prefs.setString('user_email', emailCtrl.text.trim());
                  await prefs.setString('user_role', role);
                } else {
                  _saveAdminUsers();
                }
                if (mounted) Navigator.pop(ctx);
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('User updated ✓'), backgroundColor: AppColors.success));
                }
              },
              child: Text('Save', style: TextStyle(color: Theme.of(context).colorScheme.onSurface, fontFamily: 'Poppins')),
            ),
          ],
        ),
      ),
    );
  }

  void _showAddUserDialog() {
    final nameCtrl = TextEditingController();
    final phoneCtrl = TextEditingController();
    final emailCtrl = TextEditingController();
    String role = 'User';

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setD) => AlertDialog(
          backgroundColor: const Color(0xFF0F2211),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: Text('Add New User', style: TextStyle(fontFamily: 'Poppins', color: Theme.of(context).colorScheme.onSurface, fontWeight: FontWeight.w700)),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _adminField(nameCtrl, 'Full Name', Icons.person_rounded),
                const SizedBox(height: 12),
                _adminField(phoneCtrl, 'Phone', Icons.phone_rounded, keyboard: TextInputType.phone),
                const SizedBox(height: 12),
                _adminField(emailCtrl, 'Email', Icons.email_rounded, keyboard: TextInputType.emailAddress),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  initialValue: role,
                  dropdownColor: const Color(0xFF0F2211),
                  style: TextStyle(color: Theme.of(context).colorScheme.onSurface, fontFamily: 'Poppins'),
                  decoration: const InputDecoration(labelText: 'Role', prefixIcon: Icon(Icons.badge_rounded, color: AppColors.primary, size: 18)),
                  items: ['User', 'Vendor', 'Govt. Sales']
                      .map((r) => DropdownMenuItem(value: r, child: Text(r)))
                      .toList(),
                  onChanged: (v) => setD(() => role = v ?? role),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: Text('Cancel', style: TextStyle(color: Theme.of(context).colorScheme.onSurface.withOpacity(0.54)))),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
              onPressed: () {
                if (nameCtrl.text.trim().isEmpty) return;
                setState(() {
                  _usersData.add({
                    'name': nameCtrl.text.trim(),
                    'phone': phoneCtrl.text.trim(),
                    'email': emailCtrl.text.trim(),
                    'role': role,
                    'id': 'admin_${DateTime.now().millisecondsSinceEpoch}',
                  });
                });
                _saveAdminUsers();
                Navigator.pop(ctx);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('User added ✓'), backgroundColor: AppColors.success));
              },
              child: Text('Add', style: TextStyle(color: Theme.of(context).colorScheme.onSurface, fontFamily: 'Poppins')),
            ),
          ],
        ),
      ),
    );
  }

  Widget _adminField(TextEditingController ctrl, String label, IconData icon, {TextInputType keyboard = TextInputType.text}) {
    return TextField(
      controller: ctrl,
      keyboardType: keyboard,
      style: TextStyle(color: Theme.of(context).colorScheme.onSurface, fontFamily: 'Nunito'),
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, color: AppColors.primary, size: 18),
      ),
    );
  }

  final _policyCtrl = TextEditingController(text: "We value your privacy. Your data is stored securely and never shared without consent. All prediction AI data remains anonymous.");
  final _helpCtrl = TextEditingController(text: "Contact us at support@cropai.in or call 1800-123-4567. Our lines are open from 9 AM to 6 PM IST on all working days.");

  // Branding
  String? _faviconPath;
  String? _appIconPath;
  final _appNameCtrl = TextEditingController(text: 'CropAI');
  final _taglineCtrl = TextEditingController(text: 'Predict. Plan. Prosper.');

  @override
  void initState() {
    super.initState();
    _loadContent();
    _loadUsers();
    _loadBranding();
  }

  Future<void> _loadBranding() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _faviconPath = prefs.getString('branding_favicon');
      _appIconPath = prefs.getString('branding_app_icon');
      _appNameCtrl.text = prefs.getString('branding_app_name') ?? 'CropAI';
      _taglineCtrl.text = prefs.getString('branding_tagline') ?? 'Predict. Plan. Prosper.';
    });
  }

  Future<void> _pickImage(String key) async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(source: ImageSource.gallery, imageQuality: 80);
    if (picked == null) return;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(key, picked.path);
    setState(() {
      if (key == 'branding_favicon') _faviconPath = picked.path;
      if (key == 'branding_app_icon') _appIconPath = picked.path;
    });
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Image updated!'), backgroundColor: AppColors.success));
    }
  }

  Future<void> _saveBrandingText() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('branding_app_name', _appNameCtrl.text);
    await prefs.setString('branding_tagline', _taglineCtrl.text);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Branding saved!'), backgroundColor: AppColors.success));
    }
  }

  Future<void> _loadContent() async {
    final prefs = await SharedPreferences.getInstance();
    final pp = prefs.getString('privacy_policy');
    final hs = prefs.getString('help_support');
    if (pp != null) setState(() => _policyCtrl.text = pp);
    if (hs != null) setState(() => _helpCtrl.text = hs);
  }

  Future<void> _saveContent(String key, String val) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(key, val);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Content Saved Successfully'), backgroundColor: AppColors.success));
    }
  }

  @override
  void dispose() {
    _policyCtrl.dispose();
    _helpCtrl.dispose();
    _appNameCtrl.dispose();
    _taglineCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 4,
      child: AppBackground(
        child: Scaffold(
          backgroundColor: Colors.transparent,
          appBar: AppBar(
            title: const Text('Admin Console'),
            leading: BackButton(onPressed: () => context.go('/login')),
            actions: [
              IconButton(
                icon: const Icon(Icons.bar_chart_rounded),
                onPressed: () => context.go('/visualization', extra: {'predictionId': 'admin'}),
              ),
            ],
            bottom: TabBar(
              isScrollable: true,
              indicatorColor: AppColors.primary,
              labelColor: AppColors.primary,
              unselectedLabelColor: Theme.of(context).colorScheme.onSurface.withOpacity(0.54),
              labelStyle: TextStyle(fontFamily: 'Poppins', fontWeight: FontWeight.bold, fontSize: 11),
              tabs: [
                Tab(text: 'Overview', icon: Icon(Icons.dashboard_rounded, size: 18)),
                Tab(text: 'Users', icon: Icon(Icons.people_alt_rounded, size: 18)),
                Tab(text: 'Content', icon: Icon(Icons.edit_document, size: 18)),
                Tab(text: 'Branding', icon: Icon(Icons.palette_rounded, size: 18)),
              ],
            ),
          ),
          body: TabBarView(
            children: [
              _buildOverviewTab(),
              _buildUsersTab(),
              _buildContentTab(),
              _buildBrandingTab(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildOverviewTab() {
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildStatRow(),
            const SizedBox(height: AppSpacing.lg),
            _buildRegionalChart(),
            const SizedBox(height: AppSpacing.lg),
            _buildQuickNav(),
            const SizedBox(height: AppSpacing.lg),
            _buildRecentPredictions(),
            const SizedBox(height: AppSpacing.lg),
            _buildSystemHealth(),
          ],
        ),
      ),
    );
  }

  Widget _buildUsersTab() {
    final roles = ['All', 'User', 'Vendor', 'Govt. Sales'];
    return DefaultTabController(
      length: roles.length,
      child: Column(
        children: [
          TabBar(
            isScrollable: true,
            indicatorColor: AppColors.accent,
            labelColor: AppColors.accent,
            unselectedLabelColor: Theme.of(context).colorScheme.onSurface.withOpacity(0.38),
            labelStyle: const TextStyle(fontFamily: 'Poppins', fontWeight: FontWeight.w600, fontSize: 12),
            tabs: roles.map((r) => Tab(text: r)).toList(),
          ),
          Expanded(
            child: TabBarView(
              children: roles.map((role) {
                final filtered = role == 'All'
                    ? _usersData
                    : _usersData.where((u) => u['role'] == role).toList();
                return Stack(
                  children: [
                    filtered.isEmpty
                        ? Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.people_outline_rounded, color: Theme.of(context).colorScheme.onSurface.withOpacity(0.24), size: 48),
                                const SizedBox(height: 12),
                                Text('No $role users', style: TextStyle(color: Theme.of(context).colorScheme.onSurface.withOpacity(0.38), fontFamily: 'Poppins')),
                              ],
                            ),
                          )
                        : ListView.builder(
                            padding: const EdgeInsets.all(AppSpacing.md),
                            itemCount: filtered.length,
                            itemBuilder: (ctx, i) {
                              final u = filtered[i];
                              final globalIndex = _usersData.indexOf(u);
                              final isDevice = u['id'] == 'device_user';
                              final roleColor = u['role'] == 'Vendor'
                                  ? AppColors.accent
                                  : u['role'] == 'Govt. Sales'
                                      ? AppColors.warning
                                      : AppColors.primary;

                              return GlassCard(
                                margin: const EdgeInsets.only(bottom: AppSpacing.sm),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Container(
                                          width: 44, height: 44,
                                          decoration: BoxDecoration(
                                            color: roleColor.withOpacity(0.15),
                                            borderRadius: AppRadius.smallBR,
                                          ),
                                          child: Icon(Icons.person_rounded, color: roleColor, size: 22),
                                        ),
                                        const SizedBox(width: 12),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                              Row(
                                                children: [
                                                  Expanded(
                                                    child: Text(u['name'] ?? '', style: TextStyle(fontFamily: 'Poppins', fontWeight: FontWeight.w600, color: Theme.of(context).colorScheme.onSurface, fontSize: 13)),
                                                  ),
                                                  if (isDevice)
                                                    Container(
                                                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                                      decoration: BoxDecoration(color: AppColors.success.withOpacity(0.2), borderRadius: AppRadius.chipBR),
                                                      child: const Text('You', style: TextStyle(fontFamily: 'Poppins', fontSize: 9, color: AppColors.success, fontWeight: FontWeight.w600)),
                                                    ),
                                                ],
                                              ),
                                              Text(u['phone'] ?? '', style: TextStyle(fontFamily: 'Nunito', fontSize: 11, color: Theme.of(context).colorScheme.onSurface.withOpacity(0.54))),
                                              if ((u['email'] ?? '').isNotEmpty)
                                                Text(u['email']!, style: TextStyle(fontFamily: 'Nunito', fontSize: 10, color: Theme.of(context).colorScheme.onSurface.withOpacity(0.38))),
                                            ],
                                          ),
                                        ),
                                        Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                          decoration: BoxDecoration(color: roleColor.withOpacity(0.15), borderRadius: AppRadius.chipBR),
                                          child: Text(u['role'] ?? '', style: TextStyle(fontFamily: 'Poppins', fontSize: 9, color: roleColor, fontWeight: FontWeight.w600)),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 10),
                                    Row(
                                      mainAxisAlignment: MainAxisAlignment.end,
                                      children: [
                                        OutlinedButton.icon(
                                          onPressed: () => _showEditUserDialog(globalIndex),
                                          icon: const Icon(Icons.edit_rounded, size: 14, color: AppColors.primary),
                                          label: const Text('Edit', style: TextStyle(fontFamily: 'Poppins', fontSize: 11, color: AppColors.primary)),
                                          style: OutlinedButton.styleFrom(
                                            side: const BorderSide(color: AppColors.primary, width: 1),
                                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                                            minimumSize: Size.zero,
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        OutlinedButton.icon(
                                          onPressed: () async {
                                            final confirm = await showDialog<bool>(
                                              context: context,
                                              builder: (dc) => AlertDialog(
                                                backgroundColor: const Color(0xFF0F2211),
                                                title: Text('Delete User?', style: TextStyle(color: Theme.of(context).colorScheme.onSurface, fontFamily: 'Poppins')),
                                                content: Text('Remove ${u['name']}?', style: TextStyle(color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6))),
                                                actions: [
                                                  TextButton(onPressed: () => Navigator.pop(dc, false), child: const Text('Cancel')),
                                                  ElevatedButton(
                                                    style: ElevatedButton.styleFrom(backgroundColor: AppColors.danger),
                                                    onPressed: () => Navigator.pop(dc, true),
                                                    child: const Text('Delete'),
                                                  ),
                                                ],
                                              ),
                                            );
                                            if (confirm == true) {
                                              if (isDevice) {
                                                final prefs = await SharedPreferences.getInstance();
                                                await prefs.remove('user_name');
                                                await prefs.remove('user_phone');
                                                await prefs.remove('user_role');
                                              }
                                              setState(() => _usersData.removeAt(globalIndex));
                                              _saveAdminUsers();
                                              if (mounted) {
                                                ScaffoldMessenger.of(context).showSnackBar(
                                                const SnackBar(content: Text('User deleted'), backgroundColor: AppColors.danger));
                                              }
                                            }
                                          },
                                          icon: const Icon(Icons.delete_outline_rounded, size: 14, color: AppColors.danger),
                                          label: const Text('Delete', style: TextStyle(fontFamily: 'Poppins', fontSize: 11, color: AppColors.danger)),
                                          style: OutlinedButton.styleFrom(
                                            side: const BorderSide(color: AppColors.danger, width: 1),
                                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                                            minimumSize: Size.zero,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),
                    Positioned(
                      bottom: 16, right: 16,
                      child: FloatingActionButton.extended(
                        heroTag: 'add_user_$role',
                        backgroundColor: AppColors.primary,
                        onPressed: _showAddUserDialog,
                        icon: Icon(Icons.person_add_rounded, color: Theme.of(context).colorScheme.onSurface),
                        label: Text('Add User', style: TextStyle(fontFamily: 'Poppins', color: Theme.of(context).colorScheme.onSurface, fontWeight: FontWeight.w600, fontSize: 12)),
                      ),
                    ),
                  ],
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildContentTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        children: [
          GlassCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SectionHeader(title: 'Privacy Policy', icon: Icons.privacy_tip_rounded),
                const SizedBox(height: AppSpacing.md),
                TextField(
                  controller: _policyCtrl,
                  maxLines: 4,
                  style: TextStyle(color: Theme.of(context).colorScheme.onSurface, fontFamily: 'Nunito', fontSize: 13),
                  decoration: const InputDecoration(hintText: 'Enter Privacy Policy text...'),
                ),
                const SizedBox(height: AppSpacing.md),
                AnimatedGlassButton(
                  label: 'Save Policy',
                  icon: Icons.save_rounded,
                  height: 40,
                  onPressed: () => _saveContent('privacy_policy', _policyCtrl.text),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          GlassCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SectionHeader(title: 'Help & Support', icon: Icons.headset_mic_rounded),
                const SizedBox(height: AppSpacing.md),
                TextField(
                  controller: _helpCtrl,
                  maxLines: 4,
                  style: TextStyle(color: Theme.of(context).colorScheme.onSurface, fontFamily: 'Nunito', fontSize: 13),
                  decoration: const InputDecoration(hintText: 'Enter Help & Support instructions...'),
                ),
                const SizedBox(height: AppSpacing.md),
                AnimatedGlassButton(
                  label: 'Save Support Info',
                  icon: Icons.save_rounded,
                  height: 40,
                  onPressed: () => _saveContent('help_support', _helpCtrl.text),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBrandingTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        children: [
          // App Icon
          GlassCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SectionHeader(title: 'App Icon', icon: Icons.apps_rounded),
                const SizedBox(height: AppSpacing.md),
                Row(
                  children: [
                    GestureDetector(
                      onTap: () => _pickImage('branding_app_icon'),
                      child: Container(
                        width: 90,
                        height: 90,
                        decoration: BoxDecoration(
                          color: AppColors.glassWhite,
                          borderRadius: AppRadius.largeBR,
                          border: Border.all(color: AppColors.primary.withOpacity(0.5), width: 2),
                        ),
                        child: _appIconPath != null
                            ? ClipRRect(
                                borderRadius: AppRadius.largeBR,
                                child: Image.file(File(_appIconPath!), fit: BoxFit.cover))
                            : Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  const Icon(Icons.add_photo_alternate_rounded, color: AppColors.primary, size: 32),
                                  const SizedBox(height: 4),
                                  Text('Tap to set', style: TextStyle(fontFamily: 'Nunito', fontSize: 10, color: Theme.of(context).colorScheme.onSurface.withOpacity(0.54))),
                                ],
                              ),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('App Launch Icon', style: TextStyle(fontFamily: 'Poppins', fontSize: 13, color: Theme.of(context).colorScheme.onSurface, fontWeight: FontWeight.w600)),
                          const SizedBox(height: 4),
                          Text('Used as the app icon on home screen.\n512×512 px recommended.', style: TextStyle(fontFamily: 'Nunito', fontSize: 11, color: Theme.of(context).colorScheme.onSurface.withOpacity(0.54))),
                          const SizedBox(height: 8),
                          TextButton.icon(
                            onPressed: () => _pickImage('branding_app_icon'),
                            icon: const Icon(Icons.upload_rounded, size: 16, color: AppColors.primary),
                            label: const Text('Upload Image', style: TextStyle(fontFamily: 'Poppins', fontSize: 11, color: AppColors.primary)),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          // Favicon
          GlassCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SectionHeader(title: 'Favicon / Splash Icon', icon: Icons.favorite_rounded),
                const SizedBox(height: AppSpacing.md),
                Row(
                  children: [
                    GestureDetector(
                      onTap: () => _pickImage('branding_favicon'),
                      child: Container(
                        width: 90,
                        height: 90,
                        decoration: BoxDecoration(
                          color: AppColors.glassWhite,
                          borderRadius: AppRadius.largeBR,
                          border: Border.all(color: AppColors.accent.withOpacity(0.5), width: 2),
                        ),
                        child: _faviconPath != null
                            ? ClipRRect(
                                borderRadius: AppRadius.largeBR,
                                child: Image.file(File(_faviconPath!), fit: BoxFit.cover))
                            : Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  const Icon(Icons.add_photo_alternate_rounded, color: AppColors.accent, size: 32),
                                  const SizedBox(height: 4),
                                  Text('Tap to set', style: TextStyle(fontFamily: 'Nunito', fontSize: 10, color: Theme.of(context).colorScheme.onSurface.withOpacity(0.54))),
                                ],
                              ),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Favicon / Splash Logo', style: TextStyle(fontFamily: 'Poppins', fontSize: 13, color: Theme.of(context).colorScheme.onSurface, fontWeight: FontWeight.w600)),
                          const SizedBox(height: 4),
                          Text('Shown on splash screen and browser tabs.\n32×32 px or 64×64 px recommended.', style: TextStyle(fontFamily: 'Nunito', fontSize: 11, color: Theme.of(context).colorScheme.onSurface.withOpacity(0.54))),
                          const SizedBox(height: 8),
                          TextButton.icon(
                            onPressed: () => _pickImage('branding_favicon'),
                            icon: const Icon(Icons.upload_rounded, size: 16, color: AppColors.accent),
                            label: const Text('Upload Image', style: TextStyle(fontFamily: 'Poppins', fontSize: 11, color: AppColors.accent)),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          GlassCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SectionHeader(title: 'App Name & Tagline', icon: Icons.title_rounded),
                const SizedBox(height: AppSpacing.md),
                TextField(
                  controller: _appNameCtrl,
                  style: TextStyle(color: Theme.of(context).colorScheme.onSurface, fontFamily: 'Poppins'),
                  decoration: const InputDecoration(
                    labelText: 'App Name',
                    prefixIcon: Icon(Icons.apps_rounded, color: AppColors.primary),
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                TextField(
                  controller: _taglineCtrl,
                  style: TextStyle(color: Theme.of(context).colorScheme.onSurface, fontFamily: 'Nunito'),
                  decoration: const InputDecoration(
                    labelText: 'Tagline / Subtitle',
                    prefixIcon: Icon(Icons.short_text_rounded, color: AppColors.accent),
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                AnimatedGlassButton(
                  label: 'Save Branding',
                  icon: Icons.save_rounded,
                  height: 44,
                  gradient: AppColors.primaryGradient,
                  onPressed: _saveBrandingText,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
  Widget _buildStatRow() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: _stats.map((s) {
          final color = s['color'] as Color;
          return GestureDetector(
            onTap: () => context.go(s['route'] as String),
            child: Container(
              width: 82,
              margin: const EdgeInsets.only(right: 14),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 58,
                    height: 58,
                    decoration: BoxDecoration(
                      color: color.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: color.withOpacity(0.3)),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(s['icon'] as IconData, color: color, size: 20),
                        const SizedBox(height: 2),
                        Text(
                          s['value'] as String,
                          style: TextStyle(fontFamily: 'Poppins', fontSize: 11, fontWeight: FontWeight.w700, color: color),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    s['label'] as String,
                    textAlign: TextAlign.center,
                    style: TextStyle(fontFamily: 'Poppins', fontSize: 10, color: Theme.of(context).colorScheme.onSurface.withOpacity(0.7), height: 1.2),
                  ),
                  Text(
                    s['trend'] as String,
                    style: TextStyle(fontFamily: 'Nunito', fontSize: 9, color: color, fontWeight: FontWeight.w600),
                  ),
                ],
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildQuickNav() {
    final links = [
      {'label': 'Predictions', 'icon': Icons.psychology_rounded, 'color': AppColors.primary, 'route': '/prediction', 'extra': {'farmId': 'admin', 'cropId': 'wheat', 'cropName': 'Wheat'}},
      {'label': 'Weather', 'icon': Icons.cloud_rounded, 'color': AppColors.info, 'route': '/weather', 'extra': null},
      {'label': 'Satellite', 'icon': Icons.satellite_alt_rounded, 'color': AppColors.accent, 'route': '/satellite', 'extra': null},
      {'label': 'Reports', 'icon': Icons.description_rounded, 'color': AppColors.warning, 'route': '/reports', 'extra': null},
      {'label': 'Records', 'icon': Icons.history_rounded, 'color': Colors.purple, 'route': '/records', 'extra': null},
    ];

    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SectionHeader(title: 'Quick Access', icon: Icons.grid_view_rounded),
          const SizedBox(height: AppSpacing.sm),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: links.map((l) {
                final color = l['color'] as Color;
                return GestureDetector(
                  onTap: () => context.go(l['route'] as String, extra: l['extra']),
                  child: Container(
                    width: 65,
                    margin: const EdgeInsets.only(right: 12),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 48,
                          height: 48,
                          decoration: BoxDecoration(
                            color: color.withOpacity(0.15),
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: color.withOpacity(0.25)),
                          ),
                          child: Icon(l['icon'] as IconData, color: color, size: 20),
                        ),
                        const SizedBox(height: 5),
                        Text(
                          l['label'] as String,
                          textAlign: TextAlign.center,
                          style: TextStyle(fontFamily: 'Poppins', fontSize: 9, color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6)),
                        ),
                      ],
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRegionalChart() {
    final regions = [
      {'state': 'Maharashtra', 'count': 320, 'color': AppColors.primary},
      {'state': 'MP', 'count': 240, 'color': AppColors.info},
      {'state': 'UP', 'count': 210, 'color': AppColors.accent},
      {'state': 'Punjab', 'count': 185, 'color': AppColors.danger},
      {'state': 'Others', 'count': 293, 'color': Colors.purple},
    ];
    final total = regions.fold<int>(0, (s, e) => s + (e['count'] as int));

    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SectionHeader(title: 'Predictions by Region', icon: Icons.map_rounded),
          const SizedBox(height: AppSpacing.md),
          ...regions.map((r) {
            final pct = (r['count'] as int) / total;
            return Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.sm),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          r['state'] as String,
                          style: TextStyle(fontFamily: 'Poppins', fontSize: 13, color: Theme.of(context).colorScheme.onSurface.withOpacity(0.7)),
                        ),
                      ),
                      Text(
                        '${r['count']}   ${(pct * 100).toStringAsFixed(0)}%',
                        style: TextStyle(fontFamily: 'Poppins', fontSize: 12, fontWeight: FontWeight.w600, color: r['color'] as Color),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  ClipRRect(
                    borderRadius: AppRadius.chipBR,
                    child: LinearProgressIndicator(
                      value: pct,
                      backgroundColor: Theme.of(context).colorScheme.onSurface.withOpacity(0.1),
                      valueColor: AlwaysStoppedAnimation<Color>(r['color'] as Color),
                      minHeight: 8,
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildRecentPredictions() {
    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionHeader(
            title: 'Recent Predictions',
            icon: Icons.history_rounded,
            actionLabel: 'View All',
            onAction: () => context.go('/records'),
          ),
          const SizedBox(height: AppSpacing.sm),
          ..._recentPredictions.map((p) {
            final riskColor = p['risk'] == 'Low' ? AppColors.success : p['risk'] == 'Medium' ? AppColors.warning : AppColors.danger;
            return GestureDetector(
              onTap: () => context.go('/prediction', extra: {'farmId': 'admin_view', 'cropId': p['cropId'], 'cropName': (p['crop'] as String).split(' ').first}),
              child: Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Row(
                  children: [
                    Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(color: AppColors.primary.withOpacity(0.15), borderRadius: AppRadius.smallBR),
                      child: const Center(child: Icon(Icons.person_rounded, color: AppColors.primary, size: 18)),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            p['farmer'] as String,
                            style: TextStyle(fontFamily: 'Poppins', fontSize: 12, fontWeight: FontWeight.w500, color: Theme.of(context).colorScheme.onSurface),
                          ),
                          Text('${p['crop']}  ·  ${p['district']}', style: TextStyle(fontFamily: 'Nunito', fontSize: 11, color: Theme.of(context).colorScheme.onSurface.withOpacity(0.38))),
                        ],
                      ),
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          p['yield'] as String,
                          style: const TextStyle(fontFamily: 'Poppins', fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.primary),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(color: riskColor.withOpacity(0.15), borderRadius: AppRadius.chipBR),
                          child: Text('${p['risk']} Risk', style: TextStyle(fontFamily: 'Poppins', fontSize: 9, color: riskColor, fontWeight: FontWeight.w600)),
                        ),
                      ],
                    ),
                    const SizedBox(width: 4),
                    Icon(Icons.chevron_right_rounded, color: Theme.of(context).colorScheme.onSurface.withOpacity(0.24), size: 16),
                  ],
                ),
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildSystemHealth() {
    final metrics = [
      {'label': 'API Response', 'value': '98ms', 'icon': Icons.speed_rounded, 'color': AppColors.success},
      {'label': 'DB Uptime', 'value': '99.9%', 'icon': Icons.storage_rounded, 'color': AppColors.success},
      {'label': 'Model Accuracy', 'value': '87.3%', 'icon': Icons.psychology_rounded, 'color': AppColors.primary},
      {'label': 'Active Users (24h)', 'value': '142', 'icon': Icons.people_rounded, 'color': AppColors.info},
    ];

    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SectionHeader(title: 'System Health', icon: Icons.monitor_heart_rounded),
          const SizedBox(height: AppSpacing.sm),
          ...metrics.map((m) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(color: (m['color'] as Color).withOpacity(0.15), borderRadius: AppRadius.smallBR),
                      child: Icon(m['icon'] as IconData, color: m['color'] as Color, size: 16),
                    ),
                    const SizedBox(width: 12),
                    Expanded(child: Text(m['label'] as String, style: TextStyle(fontFamily: 'Nunito', fontSize: 13, color: Theme.of(context).colorScheme.onSurface.withOpacity(0.7)))),
                    Text(m['value'] as String, style: TextStyle(fontFamily: 'Poppins', fontWeight: FontWeight.w600, color: Theme.of(context).colorScheme.onSurface, fontSize: 13)),
                    const SizedBox(width: 8),
                    Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: m['color'] as Color,
                        shape: BoxShape.circle,
                        boxShadow: [BoxShadow(color: (m['color'] as Color).withOpacity(0.5), blurRadius: 6)],
                      ),
                    ),
                  ],
                ),
              )),
        ],
      ),
    );
  }
}
