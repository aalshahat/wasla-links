import "package:flutter/material.dart";

import "../l10n/app_strings.dart";
import "../models/short_link.dart";
import "../providers/provider_registry.dart";
import "../services/app_state.dart";
import "../theme/app_theme.dart";
import "../widgets/common.dart";
import "../widgets/link_card.dart";

class LinksScreen extends StatefulWidget {
  const LinksScreen({super.key, required this.state, required this.onCreate});
  final AppState state;
  final VoidCallback onCreate;

  @override
  State<LinksScreen> createState() => _LinksScreenState();
}

class _LinksScreenState extends State<LinksScreen> {
  String _query = "";
  String? _providerFilter;

  AppStrings get s => AppStrings(widget.state.language);

  Future<void> _confirmDelete(String linkId, String shortUrl) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(s.deleteFromMine),
        content: Text(
            s.deleteBody(shortUrl)),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: Text(s.cancel)),
          FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: Text(s.delete)),
        ],
      ),
    );
    if (ok == true && mounted) {
      await widget.state.deleteLink(linkId);
      if (mounted) showSnack(context, s.linkDeleted);
    }
  }

  Future<void> _refreshStats(ShortLink link) async {
    final provider = providerById(link.provider);
    final key = widget.state.keyFor(provider.id);
    if (key == null || link.id == null) return;
    final stats = await provider.fetchStats(
      apiKey: key,
      shortUrl: link.shortUrl,
      providerLinkId: link.providerLinkId,
    );
    if (!mounted) return;
    if (stats == null) {
      showSnack(context, s.statsUnavailable(provider.displayName));
      return;
    }
    await widget.state.updateClicks(link.id!, stats.clicks);
    if (mounted) showSnack(context, s.clicksUpdated(stats.clicks));
  }

  @override
  Widget build(BuildContext context) {
    final s = this.s;
    var links = widget.state.links;
    if (_providerFilter != null) {
      links = links.where((l) => l.provider == _providerFilter).toList();
    }
    if (_query.isNotEmpty) {
      final q = _query.toLowerCase();
      links = links
          .where((l) =>
              l.shortUrl.toLowerCase().contains(q) ||
              l.longUrl.toLowerCase().contains(q))
          .toList();
    }
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(
              AppSpacing.page, 16, AppSpacing.page, 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(s.myLinksCount(widget.state.links.length),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                      fontSize: 24, fontWeight: FontWeight.w800)),
              const SizedBox(height: 14),
              TextField(
                onChanged: (v) => setState(() => _query = v.trim()),
                decoration: InputDecoration(
                  hintText: s.searchLinks,
                  prefixIcon: const Icon(Icons.search),
                ),
              ),
              const SizedBox(height: 12),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsetsDirectional.only(end: 4),
                child: Row(
                  children: [
                    ChoiceChip(
                      label: Text(s.all),
                      selected: _providerFilter == null,
                      materialTapTargetSize: MaterialTapTargetSize.padded,
                      onSelected: (_) =>
                          setState(() => _providerFilter = null),
                    ),
                    for (final provider in allProviders) ...[
                      const SizedBox(width: 8),
                      ChoiceChip(
                        label: Text(provider.displayName),
                        selected: _providerFilter == provider.id,
                        materialTapTargetSize:
                            MaterialTapTargetSize.padded,
                        onSelected: (_) =>
                            setState(() => _providerFilter = provider.id),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: links.isEmpty
              ? EmptyState(
                  icon: Icons.link_off_outlined,
                  title: widget.state.links.isEmpty ? s.noLinksYet : s.noMatches,
                  subtitle: widget.state.links.isEmpty ? s.noLinksSub : s.noMatchesSub,
                  actionLabel: widget.state.links.isEmpty ? s.shortenALink : null,
                  onAction: widget.state.links.isEmpty ? widget.onCreate : null,
                )
              : ListView.separated(
                  padding: const EdgeInsets.fromLTRB(
                      AppSpacing.page, 8, AppSpacing.page, 28),
                  itemCount: links.length,
                  separatorBuilder: (_, __) =>
                      const SizedBox(height: AppSpacing.cardGap),
                  itemBuilder: (context, i) {
                    final link = links[i];
                    final provider = providerById(link.provider);
                    return LinkCard(
                      link: link,
                      onDelete: link.id == null
                          ? null
                          : () => _confirmDelete(link.id!, link.shortUrl),
                      onRefreshStats: provider.supportsStats
                          ? () => _refreshStats(link)
                          : null,
                    );
                  },
                ),
        ),
      ],
    );
  }
}
