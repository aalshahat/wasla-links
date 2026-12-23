import "package:flutter/material.dart";

import "../models/short_link.dart";
import "../providers/provider_registry.dart";
import "../services/app_state.dart";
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

  Future<void> _confirmDelete(String linkId, String shortUrl) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("حذف الرابط من روابطي؟"),
        content: Text(
            "هنشيل $shortUrl من قائمتك في وصلة بس، والرابط نفسه هيفضل شغال عند المنصة."),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text("إلغاء")),
          FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text("حذف")),
        ],
      ),
    );
    if (ok == true && mounted) {
      await widget.state.deleteLink(linkId);
      if (mounted) showSnack(context, "اتحذف الرابط من روابطك.");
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
      showSnack(context, "إحصائيات ${provider.displayName} غير متاحة للرابط ده.");
      return;
    }
    await widget.state.updateClicks(link.id!, stats.clicks);
    if (mounted) showSnack(context, "اتحدثت النقرات: ${stats.clicks}.");
  }

  @override
  Widget build(BuildContext context) {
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
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text("روابطي (${widget.state.links.length})",
                  style: const TextStyle(
                      fontSize: 24, fontWeight: FontWeight.w800)),
              const SizedBox(height: 14),
              TextField(
                onChanged: (v) => setState(() => _query = v.trim()),
                decoration: const InputDecoration(
                  hintText: "ابحث في روابطك...",
                  prefixIcon: Icon(Icons.search),
                ),
              ),
              const SizedBox(height: 12),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    ChoiceChip(
                      label: const Text("الكل"),
                      selected: _providerFilter == null,
                      onSelected: (_) =>
                          setState(() => _providerFilter = null),
                    ),
                    const SizedBox(width: 8),
                    for (final provider in allProviders) ...[
                      ChoiceChip(
                        label: Text(provider.displayName),
                        selected: _providerFilter == provider.id,
                        onSelected: (_) =>
                            setState(() => _providerFilter = provider.id),
                      ),
                      const SizedBox(width: 8),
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
                  titleAr: widget.state.links.isEmpty
                      ? "لسه معندكش روابط"
                      : "مفيش روابط مطابقة",
                  subtitleAr: widget.state.links.isEmpty
                      ? "قصّر أول رابط ليك وهيظهر هنا على جهازك."
                      : "جرّب كلمة بحث تانية أو غيّر فلتر المنصة.",
                  actionLabelAr:
                      widget.state.links.isEmpty ? "قصّر رابط" : null,
                  onAction: widget.state.links.isEmpty ? widget.onCreate : null,
                )
              : ListView.separated(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
                  itemCount: links.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 12),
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
