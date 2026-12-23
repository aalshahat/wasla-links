import "dart:typed_data";
import "dart:ui" as ui;

import "package:flutter/material.dart";
import "package:flutter/rendering.dart";
import "package:share_plus/share_plus.dart";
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
    showDialog<void>(
      context: context,
      builder: (ctx) => _QrDialog(link: link),
    );
  }
}


/// QR dialog with high-resolution PNG export.
/// "Save" and "Share" both go through the system share sheet
/// (share_plus), so the user can save to gallery/files or send the
/// image anywhere — no storage permissions needed.
class _QrDialog extends StatefulWidget {
  const _QrDialog({required this.link});
  final ShortLink link;

  @override
  State<_QrDialog> createState() => _QrDialogState();
}

class _QrDialogState extends State<_QrDialog> {
  final GlobalKey _boundaryKey = GlobalKey();
  bool _exporting = false;

  String get _fileName {
    var slug = widget.link.alias?.trim() ?? "";
    if (slug.isEmpty) {
      final segments = Uri.tryParse(widget.link.shortUrl)?.pathSegments;
      if (segments != null && segments.isNotEmpty) slug = segments.last;
    }
    slug = slug.replaceAll(RegExp(r"[^A-Za-z0-9_-]+"), "-");
    slug = slug.replaceAll(RegExp(r"^-+|-+$"), "");
    if (slug.isEmpty) slug = "link";
    return "wasla-qr-$slug.png";
  }

  Future<Uint8List?> _capturePng() async {
    // Let the dialog finish painting before capturing.
    await WidgetsBinding.instance.endOfFrame;
    final boundary = _boundaryKey.currentContext?.findRenderObject()
        as RenderRepaintBoundary?;
    if (boundary == null) return null;
    final image = await boundary.toImage(pixelRatio: 4);
    final data = await image.toByteData(format: ui.ImageByteFormat.png);
    return data?.buffer.asUint8List();
  }

  Future<void> _exportQr() async {
    if (_exporting) return;
    final s = AppStrings.of(context);
    setState(() => _exporting = true);
    try {
      final bytes = await _capturePng();
      if (bytes == null) throw StateError("capture failed");
      Rect? origin;
      final box = context.findRenderObject() as RenderBox?;
      if (box != null && box.hasSize) {
        origin = box.localToGlobal(Offset.zero) & box.size;
      }
      await Share.shareXFiles(
        [XFile.fromData(bytes, name: _fileName, mimeType: "image/png")],
        text: widget.link.shortUrl,
        subject: s.qrShareSubject,
        sharePositionOrigin: origin,
      );
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(s.qrExportFailed)),
        );
      }
    } finally {
      if (mounted) setState(() => _exporting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = AppStrings.of(context);
    final link = widget.link;
    return AlertDialog(
      backgroundColor: AppColors.surface,
      title: Text(s.qrTitle),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          RepaintBoundary(
            key: _boundaryKey,
            child: Container(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  QrImageView(
                    data: link.shortUrl,
                    size: 220,
                    backgroundColor: Colors.white,
                    padding: EdgeInsets.zero,
                  ),
                  const SizedBox(height: 14),
                  Text(
                    s.appName,
                    style: const TextStyle(
                      color: Color(0xFF0B0B0B),
                      fontSize: 17,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Directionality(
                    textDirection: TextDirection.ltr,
                    child: SizedBox(
                      width: 220,
                      child: Text(
                        link.shortUrl,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: Color(0xFF444444),
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _exporting ? null : _exportQr,
                  icon: _exporting
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.download_outlined, size: 18),
                  label: Text(s.saveQr,
                      maxLines: 1, overflow: TextOverflow.ellipsis),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: FilledButton.icon(
                  onPressed: _exporting ? null : _exportQr,
                  icon: const Icon(Icons.share_outlined, size: 18),
                  label: Text(s.shareQr,
                      maxLines: 1, overflow: TextOverflow.ellipsis),
                ),
              ),
            ],
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(s.close),
        ),
        TextButton(
          onPressed: () => copyText(context, link.shortUrl, s.copied),
          child: Text(s.copyLink),
        ),
      ],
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
