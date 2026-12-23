import "package:flutter/material.dart";
import "package:flutter/services.dart";
import "package:share_plus/share_plus.dart";
import "package:url_launcher/url_launcher.dart";

import "../l10n/app_strings.dart";
import "../theme/app_theme.dart";

void showSnack(BuildContext context, String message) {
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(content: Text(message), duration: const Duration(seconds: 3)),
  );
}

Future<void> copyText(BuildContext context, String text, String doneMsg) async {
  await Clipboard.setData(ClipboardData(text: text));
  if (context.mounted) showSnack(context, doneMsg);
}

Future<void> shareLink(BuildContext context, String shortUrl) =>
    Share.share(shortUrl, subject: AppStrings.of(context).shareSubject);

Future<void> openLink(BuildContext context, String url) async {
  final uri = Uri.tryParse(url);
  // Only web links may open externally — synced history data must never
  // trigger intent:/file:/javascript: style schemes.
  if (uri == null ||
      (uri.scheme != "https" && uri.scheme != "http") ||
      !await launchUrl(uri, mode: LaunchMode.externalApplication)) {
    if (context.mounted) showSnack(context, AppStrings.of(context).cantOpen);
  }
}

class EmptyState extends StatelessWidget {
  const EmptyState({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    this.actionLabel,
    this.onAction,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 80,
              height: 80,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: AppColors.surface,
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.border),
              ),
              child: Icon(icon, size: 40, color: AppColors.textSecondary),
            ),
            const SizedBox(height: 16),
            Text(title,
                style:
                    const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
                textAlign: TextAlign.center),
            const SizedBox(height: 8),
            Text(subtitle,
                style: const TextStyle(color: AppColors.textSecondary),
                textAlign: TextAlign.center),
            if (actionLabel != null && onAction != null) ...[
              const SizedBox(height: 20),
              FilledButton(onPressed: onAction, child: Text(actionLabel!)),
            ],
          ],
        ),
      ),
    );
  }
}

class SectionTitle extends StatelessWidget {
  const SectionTitle(this.text, {super.key, this.trailing});
  final String text;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Expanded(
            child: Text(text,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style:
                    const TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
          ),
          if (trailing != null) ...[
            const SizedBox(width: 12),
            trailing!,
          ],
        ],
      ),
    );
  }
}

/// Wasla logo mark: the supplied app-icon geometry (white ring
/// upper-left, red ring lower-right, diagonal connector on black),
/// painted in code so it always matches the launcher icon and never
/// depends on a bundled asset.
class WaslaLogo extends StatelessWidget {
  const WaslaLogo({super.key, this.size = 72});
  final double size;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      image: true,
      label: AppStrings.of(context).appName,
      child: SizedBox.square(
        dimension: size,
        child: CustomPaint(painter: _WaslaLogoPainter()),
      ),
    );
  }
}

class _WaslaLogoPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 108; // design space matches the icon vector
    final tile = RRect.fromRectAndRadius(
      Offset.zero & size,
      Radius.circular(size.width * 0.22),
    );
    canvas.drawRRect(tile, Paint()..color = AppColors.bg);
    canvas.save();
    canvas.clipRRect(tile);

    Paint ring(Color color, double stroke) => Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke * s;

    // White ring, then connector behind the red ring (as supplied).
    canvas.drawCircle(Offset(42 * s, 42 * s), 15.5 * s,
        ring(Colors.white, 10));
    canvas.drawLine(
      Offset(49 * s, 49 * s),
      Offset(60 * s, 60 * s),
      ring(Colors.white, 10)..strokeCap = StrokeCap.round,
    );
    canvas.drawCircle(
        Offset(65 * s, 65 * s), 14 * s, ring(AppColors.red, 9.5));
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
