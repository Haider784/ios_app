import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../core/session/app_session.dart';
import '../../core/theme/app_theme.dart';
import '../../models/auth/branch_model.dart';
import '../home/home_screen.dart';

/// Shown right after a successful login when the user has access to
/// more than one branch. Selecting a branch sets `AppSession.baseUrl`
/// (via `AppSession.selectBranch`) so every data API from here on
/// hits that branch's own server.
class BranchSelectionScreen extends StatelessWidget {
  final List<BranchModel> branches;

  const BranchSelectionScreen({super.key, required this.branches});

  void _selectBranch(BuildContext context, BranchModel branch) {
    AppSession.selectBranch(branch);
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const HomeScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ext = Theme.of(context).extension<AppThemeExtension>()!;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "Select Branch",
                style: TextStyle(
                  color: ext.textPrimary,
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                "Choose a branch to view its data",
                style: TextStyle(color: ext.textSecondary, fontSize: 13),
              ),
              const SizedBox(height: 24),
              Expanded(
                child: ListView.separated(
                  itemCount: branches.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    final branch = branches[index];
                    return InkWell(
                      borderRadius: BorderRadius.circular(16),
                      onTap: () => _selectBranch(context, branch),
                      child: Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: ext.cardBg,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: AppColors.gold.withOpacity(0.2)),
                        ),
                        child: Row(
                          children: [
                            Container(
                              height: 44,
                              width: 44,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                gradient: const LinearGradient(
                                  colors: [AppColors.gold, AppColors.goldLight],
                                ),
                              ),
                              child: const Icon(Icons.storefront_rounded,
                                  color: AppColors.navyDark, size: 22),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Text(
                                branch.name,
                                style: TextStyle(
                                  color: ext.textPrimary,
                                  fontSize: 15,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                            Icon(Icons.chevron_right_rounded, color: ext.textSecondary),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
