import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../core/session/app_session.dart';
import '../../core/theme/app_theme.dart';
import '../../models/auth/login_result_model.dart';
import '../../services/auth_service.dart';
import '../../services/background_location_service.dart';
import '../../widgets/auth/auth_text_field.dart';
import '../../widgets/auth/success_dialog.dart';
import '../attendance/attendance_screen.dart';
import '../home/home_screen.dart';
import 'qr_scan_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final TextEditingController _userController = TextEditingController();
  final TextEditingController _passController = TextEditingController();
  bool _obscurePassword = true;
  bool _isLoading = false;

  Future<void> _handleLogin() async {
    if (_userController.text.trim().isEmpty ||
        _passController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter your email/username and password'),
        ),
      );
      return;
    }

    setState(() => _isLoading = true);

    final result = await AuthService.autoLogin(
      identifier: _userController.text.trim(),
      password: _passController.text.trim(),
    );

    if (!mounted) return;
    setState(() => _isLoading = false);

    if (result.success) {
      _showSuccessAndProceed(result);
    } else if (result.multipleMatches != null &&
        result.multipleMatches!.isNotEmpty) {
      // Rare collision: identical credentials exist on 2+ branches
      _showBranchTieBreakerSheet(result.multipleMatches!);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(result.message ?? 'Login failed')),
      );
    }
  }

  void _showBranchTieBreakerSheet(List<Map<String, dynamic>> matches) {
    final ext = Theme.of(context).extension<AppThemeExtension>()!;
    showModalBottomSheet(
      context: context,
      backgroundColor: ext.cardBg,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Select Your Branch',
                style: TextStyle(
                  color: ext.textPrimary,
                  fontSize: 17,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'This login exists in multiple branches. Tap your branch to continue:',
                style: TextStyle(color: ext.textSecondary, fontSize: 12.5),
              ),
              const SizedBox(height: 14),
              ...matches.map((m) {
                final b = (m['branch'] is Map)
                    ? (m['branch'] as Map).cast<String, dynamic>()
                    : <String, dynamic>{};
                final bName = (b['name'] ?? 'Branch').toString();
                final uName = (m['user_name'] ?? '').toString();
                final role = (m['user_group_name'] ?? 'Staff').toString();
                return ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const CircleAvatar(
                    backgroundColor: AppColors.gold,
                    child: Icon(
                      Icons.store_rounded,
                      color: AppColors.navyDark,
                      size: 20,
                    ),
                  ),
                  title: Text(
                    bName,
                    style: TextStyle(
                      color: ext.textPrimary,
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                  subtitle: Text(
                    '$uName • $role',
                    style: TextStyle(color: ext.textSecondary, fontSize: 12),
                  ),
                  trailing: const Icon(
                    Icons.arrow_forward_ios_rounded,
                    size: 16,
                    color: AppColors.gold,
                  ),
                  onTap: () async {
                    Navigator.pop(ctx);
                    final chosen = await AuthService.completeMatchedLogin(
                      m,
                      fallbackIdentifier: _userController.text.trim(),
                    );
                    if (!mounted) return;
                    _showSuccessAndProceed(chosen);
                  },
                );
              }),
            ],
          ),
        ),
      ),
    );
  }

  void _showSuccessAndProceed(LoginResultModel result) {
    final branchLabel = result.branch != null ? ' (${result.branch!.name})' : '';
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => SuccessDialog(
        title: 'Login Successful',
        message: 'Welcome back, ${result.userName}$branchLabel!',
        onContinue: () async {
          Navigator.pop(context);
          // Request Location + "Allow all the time" + GPS right after login
          await BackgroundLocationService.requestPostLoginPermissions(
            context,
            force: true,
          );
          if (!mounted) return;
          final Widget nextScreen = AppSession.attendanceLocked
              ? const AttendanceScreen(isMandatoryLock: true)
              : const HomeScreen();
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (_) => nextScreen),
          );
        },
      ),
    );
  }

  @override
  void dispose() {
    _userController.dispose();
    _passController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ext = Theme.of(context).extension<AppThemeExtension>()!;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 56),
              Center(
                child: Container(
                  height: 90,
                  width: 90,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: const LinearGradient(
                      colors: [AppColors.gold, AppColors.goldLight],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.gold.withValues(alpha: 0.3),
                        blurRadius: 20,
                        spreadRadius: 2,
                      ),
                    ],
                  ),
                  child: const Icon(
                    Icons.point_of_sale_rounded,
                    color: AppColors.navyDark,
                    size: 42,
                  ),
                ),
              ),
              const SizedBox(height: 24),
              Text(
                'Welcome Back',
                style: TextStyle(
                  color: ext.textPrimary,
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'Login with your Web POS account — your branch is detected automatically',
                style: TextStyle(color: ext.textSecondary, fontSize: 13),
              ),
              const SizedBox(height: 30),
              AuthTextField(
                label: 'Email or Username',
                hint: 'Enter your Web POS email or username',
                icon: Icons.person_outline_rounded,
                controller: _userController,
              ),
              const SizedBox(height: 18),
              AuthTextField(
                label: 'Password',
                hint: 'Enter your password',
                icon: Icons.lock_outline_rounded,
                controller: _passController,
                obscureText: _obscurePassword,
                suffixIcon: IconButton(
                  icon: Icon(
                    _obscurePassword
                        ? Icons.visibility_off_outlined
                        : Icons.visibility_outlined,
                    color: ext.textSecondary,
                    size: 20,
                  ),
                  onPressed: () =>
                      setState(() => _obscurePassword = !_obscurePassword),
                ),
              ),
              const SizedBox(height: 10),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: () {},
                  child: const Text(
                    'Forgot Password?',
                    style: TextStyle(color: AppColors.gold, fontSize: 12),
                  ),
                ),
              ),
              const SizedBox(height: 18),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _handleLogin,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.gold,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: _isLoading
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 2.5,
                          ),
                        )
                      : const Text(
                          'Login',
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 15,
                          ),
                        ),
                ),
              ),
              const SizedBox(height: 36),
              Row(
                children: [
                  Expanded(
                    child: Divider(
                      color: ext.textSecondary.withValues(alpha: 0.3),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: Text(
                      'OR',
                      style: TextStyle(color: ext.textSecondary, fontSize: 12),
                    ),
                  ),
                  Expanded(
                    child: Divider(
                      color: ext.textSecondary.withValues(alpha: 0.3),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const QrScanScreen()),
                    );
                  },
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    side: const BorderSide(color: AppColors.gold),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  icon: const Icon(
                    Icons.qr_code_scanner_rounded,
                    color: AppColors.gold,
                  ),
                  label: const Text(
                    'View My Ledger (Customer)',
                    style: TextStyle(
                      color: AppColors.gold,
                      fontWeight: FontWeight.w600,
                      fontSize: 13,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 6),
              Center(
                child: Text(
                  'Are you a customer? Scan or upload the QR code from your '
                  'invoice to view your own ledger — no login needed.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: ext.textSecondary, fontSize: 11),
                ),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}
