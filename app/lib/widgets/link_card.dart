import "package:flutter/material.dart";
import "package:intl/intl.dart" hide TextDirection;
import "package:qr_flutter/qr_flutter.dart";

import "../l10n/app_strings.dart";
import "../models/short_link.dart";
import "../providers/provider_registry.dart";
import "../theme/app_theme.dart";
import "common.dart";

class LinkCard extends StatelessWidget {
  const LinkCard({
    super.key,
    required this.link,
    this.onDelete,
    this.onRefreshStats,
  });

  final ShortLink link;
  final VoidCallback? onDelete;
  final VoidCallback? onRefreshStats;

  @override
  Widget build(BuildContext context) {
    final provider = providerById(link.provider);
    final s = AppStrings.of(context);
    final date = DateFormat("d MMM yyyy", s.lang).format(link.createdAt);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.cardPadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Chip(
                  label: Text(provider.displayName),
                  visualDensity: VisualDensity.compact,
                ),
                const SizedBox(width: 8),
                Icon(Icons.touch_app_outlined,
                    size: 16, color: AppColors.textSecondary),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(s.clicksCount(link.clicks),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style:
                          const TextStyle(color: AppColors.textSecondary)),
                ),
                const SizedBox(width: 8),
                Text(date,
                    style: const TextStyle(
                        color: AppColors.textSecondary, fontSize: 12)),
              ],
            ),
            const SizedBox(height: 10),
            Directionality(
              textDirection: TextDirection.ltr,
              child: Align(
                alignment: Alignment.centerLeft,
                child: InkWell(
                  onTap: () => openLink(context, link.shortUrl),
                  borderRadius: BorderRadius.circular(8),
                  child: Container(
                    constraints:
                        const BoxConstraints(minHeight: AppSpacing.touchTarget),
                    alignment: Alignment.centerLeft,
                    child: Text(
                    link.shortUrl,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                      color: AppColors.accent,
                    ),
                    ),
                  ),
                ),
              ),
            ),
            Directionality(
              textDirection: TextDirection.ltr,
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  link.longUrl,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: AppColors.textSecondary),
                ),
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _Action(
                    icon: Icons.copy_outlined,
                    label: s.copy,
                    onTap: () =>
                        copyText(context, link.shortUrl, s.copiedShort),
                  ),
                ),
                Expanded(
                  child: _Action(
                    icon: Icons.share_outlined,
                    label: s.share,
                    onTap: () => shareLink(context, link.shortUrl),
                  ),
                ),
                Expanded(
                  child: _Action(
                    icon: Icons.qr_code_2_outlined,
                    label: "QR",
                    onTap: () => _showQr(context),
                  ),
                ),
                if (onRefreshStats != null)
                  Expanded(
                    child: _Action(
                      icon: Icons.refresh,
                      label: s.clicks,
                      onTap: onRefreshStats!,
                    ),
                  ),
                if (onDelete != null)
                  IconButton(
                    tooltip: s.deleteTooltip,
                    icon: const Icon(Icons.delete_outline,
                        color: AppColors.textSecondary),
                    onPressed: onDelete,
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _showQr(BuildContext context) {
    final s = AppStrings.of(context);
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surface,
        title: Text(s.qrTitle),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
              ),
              child: QrImageView(
                data: link.shortUrl,
                size: 220,
                backgroundColor: Colors.white,
              ),
            ),
            const SizedBox(height: 12),
            Directionality(
              textDirection: TextDirection.ltr,
              child: Text(link.shortUrl,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontWeight: FontWeight.w700)),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(s.close),
          ),
          FilledButton(
            onPressed: () => copyText(ctx, link.shortUrl, s.copied),
            child: Text(s.copyLink),
          ),
        ],
      ),
    );
  }
}

class _Action extends StatelessWidget {
  const _Action({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return TextButton.icon(
      onPressed: onTap,
      icon: Icon(icon, size: 18),
      label: Text(label,
          maxLines: 1, overflow: TextOverflow.ellipsis),
      style: TextButton.styleFrom(
        foregroundColor: AppColors.textPrimary,
        padding: const EdgeInsets.symmetric(horizontal: 4),
        textStyle: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600),
      ),
    );
  }
}
