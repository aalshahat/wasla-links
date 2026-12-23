import "package:flutter/material.dart";
import "package:intl/intl.dart";

import "../l10n/app_strings.dart";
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

  AppStrings get s => AppStrings(widget.state.language);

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
        updated == 0 ? s.noNewStats : s.statsUpdated(updated));
  }

  @override
  Widget build(BuildContext context) {
    final s = this.s;
    final links = widget.state.links;
    final totalClicks = links.fold<int>(0, (sum, l) => sum + l.clicks);
    final top = [...links]..sort((a, b) => b.clicks.compareTo(a.clicks));
    final byProvider = <String, int>{};
    for (final link in links) {
      byProvider[link.provider] = (byProvider[link.provider] ?? 0) + 1;
    }
    return ListView(
      padding: const EdgeInsets.fromLTRB(
          AppSpacing.page, 16, AppSpacing.page, 28),
      children: [
        Row(
          children: [
            Expanded(
              child: Text(s.statsTitle,
                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800)),
            ),
            IconButton(
              tooltip: s.refreshTooltip,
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
        Text(
          s.statsSub,
          style: TextStyle(color: AppColors.textSecondary),
        ),
        const SizedBox(height: 20),
        IntrinsicHeight(
          child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(child: _StatCard(label: s.totalClicks, value: NumberFormat.decimalPattern(s.lang).format(totalClicks), icon: Icons.touch_app_outlined)),
            const SizedBox(width: AppSpacing.cardGap),
            Expanded(child: _StatCard(label: s.totalLinks, value: NumberFormat.decimalPattern(s.lang).format(links.length), icon: Icons.link)),
          ],
          ),
        ),
        const SizedBox(height: AppSpacing.cardGap),
        IntrinsicHeight(
          child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: _StatCard(
                label: s.providersUsed,
                value: NumberFormat.decimalPattern(s.lang).format(byProvider.length),
                icon: Icons.hub_outlined,
              ),
            ),
            const SizedBox(width: AppSpacing.cardGap),
            Expanded(
              child: _StatCard(
                label: s.avgClicks,
                value: links.isEmpty
                    ? "0"
                    : NumberFormat.decimalPattern(s.lang).format(totalClicks / links.length),
                icon: Icons.bar_chart_outlined,
              ),
            ),
          ],
          ),
        ),
        if (byProvider.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.sectionGap),
          SectionTitle(s.linksByProvider),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.cardPadding),
              child: Column(
                children: [
                  for (final (index, entry)
                      in byProvider.entries.indexed) ...[
                    if (index > 0) const SizedBox(height: 14),
                    Row(
                      children: [
                        Expanded(
                            child: Text(providerById(entry.key).displayName,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis)),
                        const SizedBox(width: 12),
                        Text(s.linksCount(entry.value),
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
                  ],
                ],
              ),
            ),
          ),
        ],
        const SizedBox(height: AppSpacing.sectionGap),
        SectionTitle(s.topClicked),
        if (top.isEmpty)
          EmptyState(
            icon: Icons.bar_chart_outlined,
            title: s.noDataYet,
            subtitle: s.noDataSub,
          )
        else
          for (var i = 0; i < top.take(5).length; i++) ...[
            if (i > 0) const SizedBox(height: AppSpacing.cardGap),
            LinkCard(link: top[i]),
          ],
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.label,
    required this.value,
    required this.icon,
  });

  final String label;
  final String value;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.cardPadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: AppColors.accent),
            const SizedBox(height: 12),
            Text(value,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style:
                    const TextStyle(fontSize: 28, fontWeight: FontWeight.w800)),
            const SizedBox(height: 2),
            Text(label,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(color: AppColors.textSecondary)),
          ],
        ),
      ),
    );
  }
}
