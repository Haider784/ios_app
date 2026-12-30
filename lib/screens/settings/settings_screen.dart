import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../../providers/theme_provider.dart';

/// App-wide appearance settings: dark/light mode, accent color scheme,
/// and font size. All three are persisted via [ThemeProvider] and take
/// effect immediately across the app.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final ext = Theme.of(context).extension<AppThemeExtension>()!;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: SafeArea(
        child: Column(
          children: [
            _header(context, ext),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _sectionTitle("APPEARANCE", ext),
                    const SizedBox(height: 10),
                    _darkModeCard(context, ext),
                    const SizedBox(height: 24),
                    _sectionTitle("ACCENT COLOR", ext),
                    const SizedBox(height: 10),
                    _accentColorCard(context, ext),
                    const SizedBox(height: 24),
                    _sectionTitle("FONT SIZE", ext),
                    const SizedBox(height: 10),
                    _fontSizeCard(context, ext),
                    const SizedBox(height: 30),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _header(BuildContext context, AppThemeExtension ext) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => Navigator.pop(context),
            child: Icon(Icons.arrow_back, color: ext.textPrimary),
          ),
          const SizedBox(width: 12),
          Text(
            "Settings",
            style: TextStyle(
              color: ext.textPrimary,
              fontSize: 19,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _sectionTitle(String text, AppThemeExtension ext) {
    return Text(
      text,
      style: TextStyle(
        color: ext.textSecondary,
        fontSize: 12,
        fontWeight: FontWeight.bold,
        letterSpacing: 0.6,
      ),
    );
  }

  Widget _card({required AppThemeExtension ext, required Widget child}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: ext.cardBg,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: child,
    );
  }

  Widget _darkModeCard(BuildContext context, AppThemeExtension ext) {
    return _card(
      ext: ext,
      child: ValueListenableBuilder<ThemeMode>(
        valueListenable: ThemeProvider.themeMode,
        builder: (context, mode, _) {
          final isDark = mode == ThemeMode.dark;
          return Row(
            children: [
              Icon(
                isDark ? Icons.dark_mode_rounded : Icons.light_mode_rounded,
                color: Theme.of(context).colorScheme.primary,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Dark Mode",
                      style: TextStyle(
                        color: ext.textPrimary,
                        fontWeight: FontWeight.w600,
                        fontSize: 14,
                      ),
                    ),
                    Text(
                      isDark ? "On" : "Off",
                      style: TextStyle(color: ext.textSecondary, fontSize: 12),
                    ),
                  ],
                ),
              ),
              Switch(
                value: isDark,
                onChanged: (v) => ThemeProvider.setDarkMode(v),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _accentColorCard(BuildContext context, AppThemeExtension ext) {
    return _card(
      ext: ext,
      child: ValueListenableBuilder<Color>(
        valueListenable: ThemeProvider.accentColor,
        builder: (context, selected, _) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "Choose the highlight color used across the app.",
                style: TextStyle(color: ext.textSecondary, fontSize: 12),
              ),
              const SizedBox(height: 14),
              Wrap(
                spacing: 16,
                runSpacing: 14,
                children: ThemeProvider.accentPresets.entries.map((entry) {
                  final isSelected = selected.value == entry.value.value;
                  return GestureDetector(
                    onTap: () => ThemeProvider.setAccentColor(entry.value),
                    child: Column(
                      children: [
                        Container(
                          height: 42,
                          width: 42,
                          decoration: BoxDecoration(
                            color: entry.value,
                            shape: BoxShape.circle,
                            border: isSelected
                                ? Border.all(color: ext.textPrimary, width: 2.5)
                                : null,
                            boxShadow: [
                              BoxShadow(
                                color: entry.value.withOpacity(0.4),
                                blurRadius: 8,
                              ),
                            ],
                          ),
                          child: isSelected
                              ? const Icon(Icons.check, color: Colors.white, size: 20)
                              : null,
                        ),
                        const SizedBox(height: 6),
                        Text(
                          entry.key,
                          style: TextStyle(color: ext.textSecondary, fontSize: 10),
                        ),
                      ],
                    ),
                  );
                }).toList(),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _fontSizeCard(BuildContext context, AppThemeExtension ext) {
    return _card(
      ext: ext,
      child: ValueListenableBuilder<double>(
        valueListenable: ThemeProvider.fontScale,
        builder: (context, selectedScale, _) {
          return Row(
            children: ThemeProvider.fontScalePresets.entries.map((entry) {
              final isSelected = selectedScale == entry.value;
              return Expanded(
                child: GestureDetector(
                  onTap: () => ThemeProvider.setFontScale(entry.value),
                  child: Container(
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? Theme.of(context).colorScheme.primary.withOpacity(0.15)
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: isSelected
                            ? Theme.of(context).colorScheme.primary
                            : ext.textSecondary.withOpacity(0.3),
                      ),
                    ),
                    child: Column(
                      children: [
                        Text(
                          "A",
                          style: TextStyle(
                            color: isSelected
                                ? Theme.of(context).colorScheme.primary
                                : ext.textPrimary,
                            fontWeight: FontWeight.bold,
                            fontSize: 14 * entry.value,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          entry.key,
                          style: TextStyle(
                            color: isSelected
                                ? Theme.of(context).colorScheme.primary
                                : ext.textSecondary,
                            fontSize: 11,
                            fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }).toList(),
          );
        },
      ),
    );
  }
}
