import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:cropai/core/theme/app_theme.dart';
import 'package:cropai/core/widgets/app_background.dart';
import 'package:cropai/core/widgets/animated_button.dart';
import 'package:cropai/core/widgets/glass_card.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _phoneCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  
  String _selectedRole = 'User';
  bool _isLoading = false;
  bool _obscurePassword = true;
  int _secretTapCount = 0;

  @override
  void dispose() {
    _phoneCtrl.dispose();
    _passwordCtrl.dispose();
    super.dispose();
  }

  void _login() async {
    if (_phoneCtrl.text.isEmpty || _passwordCtrl.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please enter phone and password')));
      return;
    }
    
    setState(() => _isLoading = true);
    
    try {
      final prefs = await SharedPreferences.getInstance();
      final savedPhone = prefs.getString('user_phone');
      final savedPass = prefs.getString('user_password');
      final savedRole = prefs.getString('user_role');

      await Future.delayed(const Duration(seconds: 1)); 
      if (_selectedRole == 'Admin') {
        if (_phoneCtrl.text.trim() == 'tiwarishaurya395@gmail.com' && _passwordCtrl.text == 'harshu107') {
          if (mounted) context.go('/admin');
        } else {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Invalid Admin Credentials'), backgroundColor: AppColors.danger));
          }
        }
        return;
      }

      if (savedPhone == _phoneCtrl.text.trim() && savedPass == _passwordCtrl.text && savedRole == _selectedRole) {
        if (mounted) {
          await prefs.setString('user_name', prefs.getString('user_name') ?? _phoneCtrl.text.trim());
          if (_selectedRole == 'Admin') {
            context.go('/admin');
          } else if (_selectedRole == 'Vendor' || _selectedRole == 'Govt. Sales') {
            context.go('/vendor');
          } else {
            context.go('/home');
          }
        }
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Invalid credentials or role'), backgroundColor: AppColors.danger));
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e'), backgroundColor: AppColors.danger));
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AppBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: SafeArea(
          child: Stack(
            children: [
              const Positioned(
                top: 0,
                left: 0,
                child: GlowOrb(alignment: Alignment.topLeft, size: 250),
              ),
              SingleChildScrollView(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: AppSpacing.xl),
                GestureDetector(
                  onTap: () {
                    _secretTapCount++;
                    if (_secretTapCount == 5) {
                      setState(() => _selectedRole = 'Admin');
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Admin Mode Unlocked 🛠️'), backgroundColor: AppColors.primaryDark),
                      );
                      _secretTapCount = 0;
                    }
                  },
                  child: Text(
                    'Welcome Back 👋',
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 28,
                      fontWeight: FontWeight.w700,
                      color: Theme.of(context).colorScheme.onSurface,
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Sign in to continue farming smart',
                  style: TextStyle(
                    fontFamily: 'Nunito',
                    fontSize: 14,
                    color: Theme.of(context).colorScheme.onSurface.withOpacity(0.54),
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: (_selectedRole == 'Admin' ? ['User', 'Vendor', 'Govt. Sales', 'Admin'] : ['User', 'Vendor', 'Govt. Sales']).map((role) {
                      final isSel = _selectedRole == role;
                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: GestureDetector(
                          onTap: () => setState(() => _selectedRole = role),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                            decoration: BoxDecoration(
                              color: isSel ? (role == 'Admin' ? AppColors.danger : AppColors.primary) : AppColors.glassWhite,
                              borderRadius: AppRadius.chipBR,
                              border: Border.all(color: isSel ? (role == 'Admin' ? AppColors.danger : AppColors.primary) : AppColors.glassBorder),
                            ),
                            child: Text(
                              role == 'User' ? 'Farmer (User)' : role,
                              style: TextStyle(
                                fontFamily: 'Poppins',
                                fontSize: 13,
                                color: isSel ? Theme.of(context).colorScheme.onSurface : Theme.of(context).colorScheme.onSurface.withOpacity(0.7),
                                fontWeight: isSel ? FontWeight.w600 : FontWeight.w400,
                              ),
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                GlassCard(
                  child: Column(
                    children: [
                      TextFormField(
                        controller: _phoneCtrl,
                        keyboardType: _selectedRole == 'Admin' ? TextInputType.text : TextInputType.phone,
                        style: TextStyle(color: Theme.of(context).colorScheme.onSurface, fontFamily: 'Nunito'),
                        decoration: InputDecoration(
                          labelText: _selectedRole == 'Admin' ? 'Admin Email ID' : 'Phone Number',
                          hintText: _selectedRole == 'Admin' ? 'admin@example.com' : '+91 XXXXX XXXXX',
                          prefixIcon: Icon(
                            _selectedRole == 'Admin' ? Icons.admin_panel_settings_rounded : Icons.phone_android_rounded,
                            color: AppColors.primary,
                          ),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      TextFormField(
                        controller: _passwordCtrl,
                        obscureText: _obscurePassword,
                        style: TextStyle(color: Theme.of(context).colorScheme.onSurface, fontFamily: 'Nunito'),
                        decoration: InputDecoration(
                          labelText: 'Password',
                          hintText: 'Enter your password',
                          prefixIcon: const Icon(Icons.lock_rounded, color: AppColors.primary),
                          suffixIcon: IconButton(
                            icon: Icon(
                              _obscurePassword ? Icons.visibility_off_rounded : Icons.visibility_rounded,
                              color: Theme.of(context).colorScheme.onSurface.withOpacity(0.54),
                            ),
                            onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
                          ),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xl),
                      AnimatedGlassButton(
                        label: 'Secure Login',
                        icon: Icons.login_rounded,
                        gradient: _selectedRole == 'Admin' ? const LinearGradient(colors: [Colors.redAccent, Colors.red]) : AppColors.primaryGradient,
                        isLoading: _isLoading,
                        onPressed: _login,
                      ),
                      const SizedBox(height: AppSpacing.md),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            "New farmer? ",
                            style: TextStyle(color: Theme.of(context).colorScheme.onSurface.withOpacity(0.54), fontFamily: 'Nunito'),
                          ),
                          GestureDetector(
                            onTap: () => context.go('/register'),
                            child: const Text(
                              'Register',
                              style: TextStyle(
                                color: AppColors.primary,
                                fontFamily: 'Poppins',
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
        ),
      ),
    );
  }
}

