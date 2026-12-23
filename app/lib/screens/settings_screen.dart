import "package:flutter/material.dart";

import "../l10n/app_strings.dart";
import "../providers/provider_registry.dart";
import "../services/app_state.dart";
import "../theme/app_theme.dart";
import "../widgets/account_section.dart";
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
      padding: const EdgeInsets.fromLTRB(
          AppSpacing.page, 16, AppSpacing.page, 28),
      children: [
        Text(s.settingsTitle,
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800)),
        const SizedBox(height: 20),
        AccountSection(state: state),
        const SizedBox(height: AppSpacing.cardGap),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.cardPadding),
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
        const SizedBox(height: AppSpacing.cardGap),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.cardPadding),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SectionTitle(s.about),
                Row(
                  children: [
                    const WaslaLogo(size: 56),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text("Wasla Links",
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                  fontSize: 17, fontWeight: FontWeight.w700)),
                          Text(s.version,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                  color: AppColors.textSecondary)),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.cardGap),
                Text(
                  s.aboutBody,
                  style: TextStyle(color: AppColors.textSecondary),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.cardGap),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.cardPadding),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SectionTitle(s.contact),
                Text(s.contactSub,
                    style: const TextStyle(color: AppColors.textSecondary)),
                const SizedBox(height: 8),
                _ContactRow(
                  icon: Icons.facebook_outlined,
                  title: s.facebook,
                  subtitle: s.facebookSub,
                  url:
                      "https://www.facebook.com/profile.php?id=100027718181874",
                ),
                const Divider(),
                _ContactRow(
                  icon: Icons.language_outlined,
                  title: s.website,
                  subtitle: "wasla-links.vercel.app",
                  url: "https://wasla-links.vercel.app",
                ),
                const Divider(),
                _ContactRow(
                  icon: Icons.code_outlined,
                  title: s.github,
                  subtitle: s.githubSub,
                  url: "https://github.com/aalshahat/wasla-links",
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.cardGap),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.cardPadding),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SectionTitle(s.yourData),
                Text(s.savedLinks(state.links.length),
                    style: const TextStyle(color: AppColors.textSecondary)),
                const SizedBox(height: 4),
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

/// One contact link row: 48px icon tile, title/subtitle, open icon.
/// Whole row is the touch target (>= 56px via ListTile theme).
class _ContactRow extends StatelessWidget {
  const _ContactRow({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.url,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final String url;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      onTap: () => openLink(context, url),
      leading: Container(
        width: 48,
        height: 48,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: AppColors.surfaceVariant,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.border),
        ),
        child: Icon(icon, color: AppColors.textPrimary),
      ),
      title: Text(title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontWeight: FontWeight.w700)),
      subtitle: Text(subtitle,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(color: AppColors.textSecondary)),
      trailing: const Icon(Icons.open_in_new, size: 18),
    );
  }
}
