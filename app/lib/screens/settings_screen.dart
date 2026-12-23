import "package:flutter/material.dart";

import "../l10n/app_strings.dart";
import "../providers/provider_registry.dart";
import "../services/app_state.dart";
import "../theme/app_theme.dart";
import "../widgets/common.dart";

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key, required this.state});
  final AppState state;

  AppStrings get s => AppStrings(state.language);

  Future<void> _confirmClear(BuildContext context) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(s.clearTitle),
        content: Text(s.clearBody),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: Text(s.cancel)),
          FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: Text(s.clearConfirm)),
        ],
      ),
    );
    if (ok == true) {
      await state.clearAllData();
      if (context.mounted) showSnack(context, s.cleared);
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = this.s;
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
      children: [
        Text(s.settingsTitle,
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800)),
        const SizedBox(height: 20),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SectionTitle(s.language),
                SegmentedButton<String>(
                  segments: const [
                    ButtonSegment(value: "ar", label: Text("العربية")),
                    ButtonSegment(value: "en", label: Text("English")),
                  ],
                  selected: {state.language},
                  onSelectionChanged: (sel) => state.setLanguage(sel.first),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SectionTitle(s.about),
                Row(
                  children: [
                    const WaslaLogo(size: 56),
                    SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text("Wasla Links",
                              style: TextStyle(
                                  fontSize: 17, fontWeight: FontWeight.w700)),
                          Text(s.version,
                              style:
                                  TextStyle(color: AppColors.textSecondary)),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Text(
                  s.aboutBody,
                  style: TextStyle(color: AppColors.textSecondary),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SectionTitle(s.yourData),
                Text(s.savedLinks(state.links.length),
                    style: const TextStyle(color: AppColors.textSecondary)),
                Text(
                    s.defaultProviderIs(providerById(state.defaultProvider).displayName),
                    style: const TextStyle(color: AppColors.textSecondary)),
                const SizedBox(height: 16),
                OutlinedButton.icon(
                  onPressed: () => _confirmClear(context),
                  icon: const Icon(Icons.delete_outline, color: AppColors.red),
                  label: Text(s.clearAll,
                      style: TextStyle(color: AppColors.red)),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
