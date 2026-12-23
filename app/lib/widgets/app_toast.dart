import "dart:async";
import "dart:ui" show ImageFilter;

import "package:flutter/material.dart";

import "../l10n/app_strings.dart";
import "../theme/app_theme.dart";

enum ToastType { success, error, info }

/// Elegant floating toast for sign-in / account feedback.
///
/// Overlay-based glass card that floats just below the app bar:
/// accent icon by type, title + message, close button, thin countdown
/// bar, slide/fade entrance, swipe-up or tap-close to dismiss.
/// A new toast replaces the current one (no stacking pile-up).
/// Auto-dismiss: 4s, errors 6s.
class AppToast {
  AppToast._();

  static OverlayEntry? _entry;
  static void Function()? _dismissCurrent;
  static int _generation = 0;

  static void success(
    BuildContext context, {
    required String title,
    String? message,
    IconData? icon,
  }) =>
      show(context,
          type: ToastType.success, title: title, message: message, icon: icon);

  static void error(
    BuildContext context, {
    required String title,
    String? message,
    IconData? icon,
  }) =>
      show(context,
          type: ToastType.error, title: title, message: message, icon: icon);

  static void info(
    BuildContext context, {
    required String title,
    String? message,
    IconData? icon,
  }) =>
      show(context,
          type: ToastType.info, title: title, message: message, icon: icon);

  static void show(
    BuildContext context, {
    required ToastType type,
    required String title,
    String? message,
    IconData? icon,
    Duration? duration,
  }) {
    if (!context.mounted) return;
    final overlay = Overlay.maybeOf(context, rootOverlay: true);
    if (overlay == null) return;

    // Replace whatever is currently showing.
    _entry?.remove();
    _entry = null;
    _dismissCurrent = null;
    final generation = ++_generation;

    final direction = Directionality.of(context);
    final topInset = MediaQuery.paddingOf(context).top;
    final closeLabel = AppStrings.of(context).close;
    final effectiveDuration = duration ??
        (type == ToastType.error
            ? const Duration(seconds: 6)
            : const Duration(seconds: 4));

    late final OverlayEntry entry;
    void remove() {
      if (generation != _generation) return;
      entry.remove();
      if (identical(_entry, entry)) _entry = null;
      _dismissCurrent = null;
    }

    entry = OverlayEntry(
      // Positioned must be the outermost widget (direct Stack child).
      builder: (_) => Positioned(
        // Below the status bar + app bar, floating over content.
        top: topInset + kToolbarHeight + 10,
        left: 16,
        right: 16,
        child: Directionality(
          textDirection: direction,
          child: SafeArea(
            bottom: false,
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 520),
                child: _ToastCard(
                  type: type,
                  title: title,
                  message: message,
                  icon: icon,
                  duration: effectiveDuration,
                  closeLabel: closeLabel,
                  onGone: remove,
                  registerDismiss: (dismiss) {
                    if (generation == _generation) {
                      _dismissCurrent = dismiss;
                    }
                  },
                ),
              ),
            ),
          ),
        ),
      ),
    );
    _entry = entry;
    overlay.insert(entry);
  }

  /// Dismiss the visible toast, if any (animated).
  static void dismiss() => _dismissCurrent?.call();
}

class _ToastCard extends StatefulWidget {
  const _ToastCard({
    required this.type,
    required this.title,
    required this.message,
    required this.icon,
    required this.duration,
    required this.closeLabel,
    required this.onGone,
    required this.registerDismiss,
  });

  final ToastType type;
  final String title;
  final String? message;
  final IconData? icon;
  final Duration duration;
  final String closeLabel;
  final VoidCallback onGone;
  final void Function(VoidCallback dismiss) registerDismiss;

  @override
  State<_ToastCard> createState() => _ToastCardState();
}

class _ToastCardState extends State<_ToastCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _fade;
  late final Animation<Offset> _slide;
  Timer? _timer;
  bool _leaving = false;

  Color get _accent => switch (widget.type) {
        ToastType.success => AppColors.success,
        ToastType.error => AppColors.red,
        ToastType.info => const Color(0xFF64B5F6),
      };

  IconData get _icon =>
      widget.icon ??
      switch (widget.type) {
        ToastType.success => Icons.check_circle_outline,
        ToastType.error => Icons.error_outline,
        ToastType.info => Icons.info_outline,
      };

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 320),
      reverseDuration: const Duration(milliseconds: 220),
    );
    final curved =
        CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic);
    _fade = curved;
    _slide = Tween<Offset>(
      begin: const Offset(0, -0.35),
      end: Offset.zero,
    ).animate(curved);
    _controller.forward();
    _timer = Timer(widget.duration, _dismiss);
    widget.registerDismiss(_dismiss);
  }

  Future<void> _dismiss() async {
    if (_leaving || !mounted) return;
    _leaving = true;
    _timer?.cancel();
    await _controller.reverse();
    if (mounted) widget.onGone();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final accent = _accent;
    return Semantics(
      liveRegion: true,
      label: widget.message == null
          ? widget.title
          : "${widget.title}. ${widget.message}",
      child: FadeTransition(
        opacity: _fade,
        child: SlideTransition(
          position: _slide,
          child: Dismissible(
            key: const ValueKey("wasla-toast"),
            direction: DismissDirection.up,
            onDismissed: (_) => widget.onGone(),
            child: Material(
              color: Colors.transparent,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(18),
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
                  child: Container(
                    decoration: BoxDecoration(
                      color: const Color(0xE61C1C1E),
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(
                          color: Colors.white.withValues(alpha: 0.10)),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.45),
                          blurRadius: 28,
                          offset: const Offset(0, 12),
                        ),
                      ],
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Padding(
                          padding: const EdgeInsetsDirectional.fromSTEB(
                              14, 12, 6, 12),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                width: 38,
                                height: 38,
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  color: accent.withValues(alpha: 0.16),
                                  shape: BoxShape.circle,
                                ),
                                child: Icon(_icon, size: 21, color: accent),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Padding(
                                  padding: const EdgeInsets.only(top: 2),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        widget.title,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 15.5,
                                          fontWeight: FontWeight.w800,
                                          height: 1.25,
                                        ),
                                      ),
                                      if (widget.message != null &&
                                          widget.message!.isNotEmpty) ...[
                                        const SizedBox(height: 2),
                                        Text(
                                          widget.message!,
                                          maxLines: 3,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                            color: Color(0xFFC7C7CC),
                                            fontSize: 13.5,
                                            height: 1.35,
                                          ),
                                        ),
                                      ],
                                    ],
                                  ),
                                ),
                              ),
                              IconButton(
                                tooltip: widget.closeLabel,
                                visualDensity: VisualDensity.compact,
                                constraints: const BoxConstraints(
                                    minWidth: 40, minHeight: 40),
                                icon: const Icon(Icons.close,
                                    size: 18, color: Color(0xFF9E9E9E)),
                                onPressed: _dismiss,
                              ),
                            ],
                          ),
                        ),
                        // Thin countdown bar in the accent color.
                        TweenAnimationBuilder<double>(
                          tween: Tween(begin: 1, end: 0),
                          duration: widget.duration,
                          builder: (context, value, _) =>
                              LinearProgressIndicator(
                            value: value,
                            minHeight: 2.5,
                            backgroundColor:
                                Colors.white.withValues(alpha: 0.06),
                            valueColor:
                                AlwaysStoppedAnimation<Color>(accent),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
