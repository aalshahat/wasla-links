import "package:flutter/material.dart";

import "../l10n/app_strings.dart";
import "../models/short_link.dart";
import "../providers/provider_registry.dart";
import "../providers/shortener_provider.dart";
import "../services/app_state.dart";
import "../theme/app_theme.dart";
import "../widgets/common.dart";
import "../widgets/link_card.dart";

class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    required this.state,
    required this.onOpenProviders,
  });

  final AppState state;
  final VoidCallback onOpenProviders;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _form = GlobalKey<FormState>();
  final _url = TextEditingController();
  final _alias = TextEditingController();
  String? _providerId;
  bool _busy = false;
  ShortLink? _result;

  @override
  void initState() {
    super.initState();
    _alias.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _url.dispose();
    _alias.dispose();
    super.dispose();
  }

  String get _selectedId =>
      _providerId ?? widget.state.defaultProvider;

  AppStrings get s => AppStrings(widget.state.language);

  Future<void> _shorten() async {
    if (!_form.currentState!.validate()) return;
    final provider = providerById(_selectedId);
    final key = widget.state.keyFor(provider.id);
    if (key == null) {
      showSnack(context,
          s.addKeyFirst(provider.displayName));
      widget.onOpenProviders();
      return;
    }
    setState(() {
      _busy = true;
      _result = null;
    });
    try {
      var longUrl = _url.text.trim();
      if (!longUrl.startsWith("http://") && !longUrl.startsWith("https://")) {
        longUrl = "https://$longUrl";
      }
      final result = await provider.shorten(
        apiKey: key,
        longUrl: longUrl,
        alias: _alias.text.trim().isEmpty ? null : _alias.text.trim(),
        domain: widget.state.domainFor(provider.id),
      );
      final link = ShortLink(
        shortUrl: result.shortUrl,
        longUrl: longUrl,
        provider: provider.id,
        alias: result.alias,
        createdAt: DateTime.now(),
        title: result.title,
      );
      final saved = await widget.state.addLink(link);
      if (!mounted) return;
      setState(() => _result = saved);
      _url.clear();
      _alias.clear();
      showSnack(context, s.shortenedSaved);
    } on ProviderException catch (e) {
      if (mounted) showSnack(context, s.providerError(e.errorKey, provider: e.providerName, code: e.statusCode));
    } catch (_) {
      if (mounted) showSnack(context, s.providerError(ShortenerProvider.networkErrorKey));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = this.s;
    final recent = widget.state.links.take(3).toList();
    return ListView(
      padding: const EdgeInsets.fromLTRB(
          AppSpacing.page, 16, AppSpacing.page, 28),
      children: [
        Text(
          s.welcome,
          style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 4),
        Text(
          s.welcomeSub,
          style: TextStyle(color: AppColors.textSecondary),
        ),
        const SizedBox(height: 22),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.cardPadding),
            child: Form(
              key: _form,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SectionTitle(s.shortenNew),
                  TextFormField(
                    controller: _url,
                    keyboardType: TextInputType.url,
                    textDirection: TextDirection.ltr,
                    decoration: InputDecoration(
                      labelText: s.longUrl,
                      hintText: "https://example.com/very/long/link",
                      prefixIcon: const Icon(Icons.link),
                    ),
                    validator: (v) {
                      final value = v?.trim() ?? "";
                      if (value.isEmpty) return s.pasteUrlFirst;
                      if (!value.contains(".")) {
                        return s.enterValidUrl;
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 14),
                  TextFormField(
                    controller: _alias,
                    textDirection: TextDirection.ltr,
                    decoration: InputDecoration(
                      labelText: s.customAlias,
                      hintText: "my-link",
                      helperText: _alias.text.trim().isEmpty
                          ? null
                          : s.aliasLimitHint(_selectedId),
                      helperMaxLines: 3,
                      prefixIcon: const Icon(Icons.badge_outlined),
                    ),
                    validator: (v) {
                      final value = v?.trim() ?? "";
                      if (value.isEmpty) return null;
                      if (!RegExp(r"^[A-Za-z0-9_-]+$").hasMatch(value)) {
                        return s.aliasInvalid;
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),
                  Text(s.provider,
                      style: TextStyle(fontWeight: FontWeight.w700)),
                  const SizedBox(height: 10),
                  GridView.count(
                    crossAxisCount: 2,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    mainAxisSpacing: 8,
                    crossAxisSpacing: 8,
                    childAspectRatio: 3.0,
                    children: [
                      for (final provider in allProviders)
                        _ProviderChoice(
                          label: provider.displayName,
                          selected: _selectedId == provider.id,
                          hasKey: widget.state.keyFor(provider.id) != null,
                          onTap: () =>
                              setState(() => _providerId = provider.id),
                        ),
                    ],
                  ),
                  if (widget.state.keyFor(_selectedId) == null) ...[
                    const SizedBox(height: 12),
                    Text(
                      s.missingKeyHint(providerById(_selectedId).displayName),
                      style: const TextStyle(color: AppColors.accent),
                    ),
                  ],
                  const SizedBox(height: 18),
                  FilledButton.icon(
                    onPressed: _busy ? null : _shorten,
                    icon: _busy
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                                strokeWidth: 2.4, color: Colors.white),
                          )
                        : const Icon(Icons.content_cut),
                    label: Text(_busy ? s.shortening : s.shortenBtn),
                  ),
                ],
              ),
            ),
          ),
        ),
        if (_result != null) ...[
          const SizedBox(height: AppSpacing.sectionGap),
          SectionTitle(s.yourShortReady),
          LinkCard(link: _result!),
        ],
        if (recent.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.sectionGap),
          SectionTitle(s.recentLinks),
          for (var i = 0; i < recent.length; i++) ...[
            if (i > 0) const SizedBox(height: AppSpacing.cardGap),
            LinkCard(link: recent[i]),
          ],
        ],
      ],
    );
  }
}

/// Equal-size provider selector cell (same width/height for all four).
class _ProviderChoice extends StatelessWidget {
  const _ProviderChoice({
    required this.label,
    required this.selected,
    required this.hasKey,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final bool hasKey;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected
          ? AppColors.red.withValues(alpha: 0.16)
          : AppColors.surface2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(99),
        side: BorderSide(
            color: selected ? AppColors.red : AppColors.border),
      ),
      child: InkWell(
        onTap: onTap,
        customBorder: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(99),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                hasKey
                    ? Icons.check_circle_outline
                    : Icons.key_off_outlined,
                size: 16,
                color: selected
                    ? AppColors.red
                    : AppColors.textSecondary,
              ),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontWeight:
                        selected ? FontWeight.w800 : FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
