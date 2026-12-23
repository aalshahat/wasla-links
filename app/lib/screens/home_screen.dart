import "package:flutter/material.dart";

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
  void dispose() {
    _url.dispose();
    _alias.dispose();
    super.dispose();
  }

  String get _selectedId =>
      _providerId ?? widget.state.defaultProvider;

  Future<void> _shorten() async {
    if (!_form.currentState!.validate()) return;
    final provider = providerById(_selectedId);
    final key = widget.state.keyFor(provider.id);
    if (key == null) {
      showSnack(context,
          "ضيف مفتاح ${provider.displayName} الأول من صفحة المنصات.");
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
      showSnack(context, "اتقصّر الرابط واتحفظ في روابطك.");
    } on ProviderException catch (e) {
      if (mounted) showSnack(context, e.messageAr);
    } catch (_) {
      if (mounted) showSnack(context, ShortenerProvider.networkErrorAr);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final recent = widget.state.links.take(3).toList();
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
      children: [
        Text(
          "أهلًا بيك في وصلة",
          style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 4),
        const Text(
          "الصق الرابط الطويل واختار المنصة، وهنقصّره بمفتاحك الخاص.",
          style: TextStyle(color: AppColors.textSecondary),
        ),
        const SizedBox(height: 22),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Form(
              key: _form,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SectionTitle("تقصير رابط جديد"),
                  TextFormField(
                    controller: _url,
                    keyboardType: TextInputType.url,
                    textDirection: TextDirection.ltr,
                    decoration: const InputDecoration(
                      labelText: "الرابط الطويل",
                      hintText: "https://example.com/very/long/link",
                      prefixIcon: Icon(Icons.link),
                    ),
                    validator: (v) {
                      final value = v?.trim() ?? "";
                      if (value.isEmpty) return "الصق الرابط الأول.";
                      if (!value.contains(".")) {
                        return "اكتب رابط صحيح.";
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 14),
                  TextFormField(
                    controller: _alias,
                    textDirection: TextDirection.ltr,
                    decoration: const InputDecoration(
                      labelText: "اسم مخصص (اختياري)",
                      hintText: "my-link",
                      prefixIcon: Icon(Icons.badge_outlined),
                    ),
                    validator: (v) {
                      final value = v?.trim() ?? "";
                      if (value.isEmpty) return null;
                      if (!RegExp(r"^[A-Za-z0-9_-]+$").hasMatch(value)) {
                        return "الاسم المخصص حروف وأرقام وشرطة بس.";
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),
                  const Text("المنصة",
                      style: TextStyle(fontWeight: FontWeight.w700)),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final provider in allProviders)
                        ChoiceChip(
                          label: Text(provider.displayName),
                          selected: _selectedId == provider.id,
                          avatar: widget.state.keyFor(provider.id) == null
                              ? const Icon(Icons.key_off_outlined, size: 16)
                              : const Icon(Icons.check_circle_outline,
                                  size: 16),
                          onSelected: (_) =>
                              setState(() => _providerId = provider.id),
                        ),
                    ],
                  ),
                  if (widget.state.keyFor(_selectedId) == null) ...[
                    const SizedBox(height: 12),
                    Text(
                      "لسه مضفتش مفتاح ${providerById(_selectedId).displayName}. ضيفه من صفحة المنصات عشان تقدر تقصّر.",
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
                    label: Text(_busy ? "بنقصّر..." : "قصّر الرابط"),
                  ),
                ],
              ),
            ),
          ),
        ),
        if (_result != null) ...[
          const SizedBox(height: 22),
          const SectionTitle("رابطك القصير جاهز"),
          LinkCard(link: _result!),
        ],
        if (recent.isNotEmpty) ...[
          const SizedBox(height: 26),
          const SectionTitle("أحدث روابطك"),
          for (final link in recent) ...[
            LinkCard(link: link),
            const SizedBox(height: 12),
          ],
        ],
      ],
    );
  }
}
