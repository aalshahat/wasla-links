import "package:flutter/material.dart";

import "../providers/provider_registry.dart";
import "../services/app_state.dart";
import "../theme/app_theme.dart";
import "../widgets/common.dart";

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key, required this.state});
  final AppState state;

  Future<void> _confirmClear(BuildContext context) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("مسح كل البيانات؟"),
        content: const Text(
            "هنمسح روابطك ومفاتيح المنصات وإعداداتك من الجهاز ده نهائيًا. الروابط نفسها هتفضل شغالة عند المنصات."),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text("إلغاء")),
          FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text("مسح الكل")),
        ],
      ),
    );
    if (ok == true) {
      await state.clearAllData();
      if (context.mounted) showSnack(context, "اتمسحت كل البيانات من الجهاز.");
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
      children: [
        const Text("الإعدادات",
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800)),
        const SizedBox(height: 20),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SectionTitle("عن وصلة"),
                const Row(
                  children: [
                    WaslaLogo(size: 56),
                    SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text("وصلة — Wasla Links",
                              style: TextStyle(
                                  fontSize: 17, fontWeight: FontWeight.w700)),
                          Text("الإصدار 2.0.0",
                              style:
                                  TextStyle(color: AppColors.textSecondary)),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                const Text(
                  "تطبيق عربي لاختصار الروابط عبر Cuttly وBitly وTinyURL وShort.io، كل منصة بمفتاح حسابك الخاص. مفيش تسجيل دخول: مفاتيحك وروابطك محفوظة على جهازك بس ومبتطلعش براه.",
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
                const SectionTitle("بياناتك على الجهاز"),
                Text("روابط محفوظة: ${state.links.length}",
                    style: const TextStyle(color: AppColors.textSecondary)),
                Text(
                    "المنصة الافتراضية: ${providerById(state.defaultProvider).displayName}",
                    style: const TextStyle(color: AppColors.textSecondary)),
                const SizedBox(height: 16),
                OutlinedButton.icon(
                  onPressed: () => _confirmClear(context),
                  icon: const Icon(Icons.delete_outline, color: AppColors.red),
                  label: const Text("مسح كل البيانات",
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
