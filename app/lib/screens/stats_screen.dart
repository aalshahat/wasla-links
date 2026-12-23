import "package:flutter/material.dart";

import "../providers/provider_registry.dart";
import "../services/app_state.dart";
import "../theme/app_theme.dart";
import "../widgets/common.dart";
import "../widgets/link_card.dart";

class StatsScreen extends StatefulWidget {
  const StatsScreen({super.key, required this.state});
  final AppState state;

  @override
  State<StatsScreen> createState() => _StatsScreenState();
}

class _StatsScreenState extends State<StatsScreen> {
  bool _refreshing = false;

  Future<void> _refreshAll() async {
    setState(() => _refreshing = true);
    var updated = 0;
    for (final link in widget.state.links) {
      final provider = providerById(link.provider);
      if (!provider.supportsStats || link.id == null) continue;
      final key = widget.state.keyFor(provider.id);
      if (key == null) continue;
      final stats = await provider.fetchStats(
        apiKey: key,
        shortUrl: link.shortUrl,
      );
      if (stats != null) {
        await widget.state.updateClicks(link.id!, stats.clicks);
        updated++;
      }
    }
    if (!mounted) return;
    setState(() => _refreshing = false);
    showSnack(context,
        updated == 0 ? "مفيش إحصائيات جديدة متاحة." : "اتحدثت إحصائيات $updated رابط.");
  }

  @override
  Widget build(BuildContext context) {
    final links = widget.state.links;
    final totalClicks = links.fold<int>(0, (sum, l) => sum + l.clicks);
    final top = [...links]..sort((a, b) => b.clicks.compareTo(a.clicks));
    final byProvider = <String, int>{};
    for (final link in links) {
      byProvider[link.provider] = (byProvider[link.provider] ?? 0) + 1;
    }
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
      children: [
        Row(
          children: [
            const Expanded(
              child: Text("الإحصائيات",
                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800)),
            ),
            IconButton(
              tooltip: "تحديث النقرات من المنصات",
              onPressed: _refreshing ? null : _refreshAll,
              icon: _refreshing
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2.4),
                    )
                  : const Icon(Icons.refresh),
            ),
          ],
        ),
        const SizedBox(height: 6),
        const Text(
          "نقرات روابطك عبر كل المنصات. التحديث المباشر متاح لـ Cuttly وBitly.",
          style: TextStyle(color: AppColors.textSecondary),
        ),
        const SizedBox(height: 20),
        Row(
          children: [
            Expanded(child: _StatCard(labelAr: "إجمالي النقرات", value: "$totalClicks", icon: Icons.touch_app_outlined)),
            const SizedBox(width: 12),
            Expanded(child: _StatCard(labelAr: "إجمالي الروابط", value: "${links.length}", icon: Icons.link)),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _StatCard(
                labelAr: "منصات مستخدمة",
                value: "${byProvider.length}",
                icon: Icons.hub_outlined,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _StatCard(
                labelAr: "متوسط النقرات",
                value: links.isEmpty
                    ? "0"
                    : (totalClicks / links.length).toStringAsFixed(1),
                icon: Icons.bar_chart_outlined,
              ),
            ),
          ],
        ),
        if (byProvider.isNotEmpty) ...[
          const SizedBox(height: 26),
          const SectionTitle("الروابط حسب المنصة"),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                children: [
                  for (final entry in byProvider.entries) ...[
                    Row(
                      children: [
                        Expanded(child: Text(providerById(entry.key).displayName)),
                        Text("${entry.value} رابط",
                            style: const TextStyle(
                                color: AppColors.textSecondary)),
                      ],
                    ),
                    const SizedBox(height: 8),
                    LinearProgressIndicator(
                      value: links.isEmpty ? 0 : entry.value / links.length,
                      minHeight: 8,
                      borderRadius: BorderRadius.circular(99),
                      backgroundColor: AppColors.surfaceVariant,
                      color: AppColors.accent,
                    ),
                    const SizedBox(height: 14),
                  ],
                ],
              ),
            ),
          ),
        ],
        const SizedBox(height: 26),
        const SectionTitle("الأعلى نقرات"),
        if (top.isEmpty)
          const EmptyState(
            icon: Icons.bar_chart_outlined,
            titleAr: "لسه مفيش بيانات",
            subtitleAr: "قصّر روابط وشاركها، وهتظهر إحصائياتها هنا.",
          )
        else
          for (final link in top.take(5)) ...[
            LinkCard(link: link),
            const SizedBox(height: 12),
          ],
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.labelAr,
    required this.value,
    required this.icon,
  });

  final String labelAr;
  final String value;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: AppColors.accent),
            const SizedBox(height: 12),
            Text(value,
                style:
                    const TextStyle(fontSize: 28, fontWeight: FontWeight.w800)),
            const SizedBox(height: 2),
            Text(labelAr,
                style: const TextStyle(color: AppColors.textSecondary)),
          ],
        ),
      ),
    );
  }
}
