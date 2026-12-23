import "package:flutter/material.dart";

import "../providers/provider_registry.dart";
import "../providers/shortener_provider.dart";
import "../services/app_state.dart";
import "../theme/app_theme.dart";
import "../widgets/common.dart";

class ProvidersScreen extends StatelessWidget {
  const ProvidersScreen({super.key, required this.state});
  final AppState state;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
      children: [
        const Text("المنصات والمفاتيح",
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800)),
        const SizedBox(height: 6),
        const Text(
          "كل منصة بتشتغل بمفتاح حسابك الخاص. مفاتيحك محفوظة على جهازك بس، ومبتطلعش براه.",
          style: TextStyle(color: AppColors.textSecondary),
        ),
        const SizedBox(height: 20),
        for (final provider in allProviders) ...[
          _ProviderCard(state: state, provider: provider),
          const SizedBox(height: 14),
        ],
      ],
    );
  }
}

class _ProviderCard extends StatefulWidget {
  const _ProviderCard({required this.state, required this.provider});
  final AppState state;
  final ShortenerProvider provider;

  @override
  State<_ProviderCard> createState() => _ProviderCardState();
}

class _ProviderCardState extends State<_ProviderCard> {
  final _key = TextEditingController();
  final _domain = TextEditingController();
  bool _busy = false;
  bool _showKey = false;

  @override
  void initState() {
    super.initState();
    _key.text = widget.state.keyFor(widget.provider.id) ?? "";
    _domain.text = widget.state.domainFor(widget.provider.id) ?? "";
  }

  @override
  void dispose() {
    _key.dispose();
    _domain.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_key.text.trim().isEmpty) {
      showSnack(context, "الصق مفتاح ${widget.provider.displayName} الأول.");
      return;
    }
    if (widget.provider.requiresDomain && _domain.text.trim().isEmpty) {
      showSnack(context, "${widget.provider.displayName} محتاج النطاق المرتبط بحسابك.");
      return;
    }
    setState(() => _busy = true);
    await widget.state.saveProviderKey(widget.provider.id, _key.text);
    if (_domain.text.trim().isNotEmpty) {
      await widget.state
          .saveProviderDomain(widget.provider.id, _domain.text);
    }
    if (!mounted) return;
    setState(() => _busy = false);
    showSnack(context, "اتحفظ مفتاح ${widget.provider.displayName} على جهازك.");
  }

  /// Tests the key by shortening example.com on the provider.
  Future<void> _test() async {
    if (_key.text.trim().isEmpty) {
      showSnack(context, "الصق المفتاح الأول عشان نختبره.");
      return;
    }
    setState(() => _busy = true);
    try {
      await widget.provider.shorten(
        apiKey: _key.text.trim(),
        longUrl: "https://example.com",
        domain: _domain.text.trim().isEmpty ? null : _domain.text.trim(),
      );
      if (mounted) {
        showSnack(context,
            "مفتاح ${widget.provider.displayName} شغال تمام. اتعمل رابط تجريبي عند المنصة.");
      }
    } on ProviderException catch (e) {
      if (mounted) showSnack(context, e.messageAr);
    } catch (_) {
      if (mounted) showSnack(context, ShortenerProvider.networkErrorAr);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _delete() async {
    await widget.state.deleteProviderKey(widget.provider.id);
    if (!mounted) return;
    setState(() => _key.clear());
    showSnack(context, "اتحذف مفتاح ${widget.provider.displayName}.");
  }

  @override
  Widget build(BuildContext context) {
    final provider = widget.provider;
    final connected = widget.state.keyFor(provider.id) != null;
    final isDefault =
        widget.state.defaultProvider == provider.id;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: AppColors.surfaceVariant,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Center(
                    child: Text(
                      provider.displayName[0],
                      style: const TextStyle(
                          fontSize: 20, fontWeight: FontWeight.w800),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(provider.displayName,
                          style: const TextStyle(
                              fontSize: 17, fontWeight: FontWeight.w700)),
                      Text(
                        connected ? "متصلة بمفتاحك" : "لسه مش متصلة",
                        style: TextStyle(
                          color: connected
                              ? AppColors.success
                              : AppColors.textSecondary,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ),
                if (isDefault)
                  const Chip(
                    label: Text("الافتراضية"),
                    visualDensity: VisualDensity.compact,
                  ),
              ],
            ),
            const SizedBox(height: 10),
            Text(provider.keyHintAr,
                style: const TextStyle(color: AppColors.textSecondary)),
            const SizedBox(height: 14),
            TextField(
              controller: _key,
              obscureText: !_showKey,
              textDirection: TextDirection.ltr,
              decoration: InputDecoration(
                labelText: "مفتاح الـ API",
                prefixIcon: const Icon(Icons.key_outlined),
                suffixIcon: IconButton(
                  icon: Icon(_showKey
                      ? Icons.visibility_off_outlined
                      : Icons.visibility_outlined),
                  onPressed: () => setState(() => _showKey = !_showKey),
                ),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _domain,
              textDirection: TextDirection.ltr,
              decoration: InputDecoration(
                labelText: provider.requiresDomain
                    ? "النطاق المرتبط بحسابك (مطلوب)"
                    : "نطاق مخصص (اختياري)",
                hintText: "your-domain.com",
                prefixIcon: const Icon(Icons.language_outlined),
              ),
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: FilledButton(
                    onPressed: _busy ? null : _save,
                    child: Text(_busy ? "بنحفظ..." : "حفظ"),
                  ),
                ),
                if (connected) ...[
                  const SizedBox(width: 10),
                  OutlinedButton(
                    onPressed: _busy ? null : _delete,
                    child: const Text("حذف المفتاح"),
                  ),
                ],
              ],
            ),
            Row(
              children: [
                TextButton.icon(
                  onPressed: () => openLink(context, provider.helpUrl),
                  icon: const Icon(Icons.open_in_new, size: 18),
                  label: const Text("منين أجيب المفتاح؟"),
                ),
                TextButton.icon(
                  onPressed: _busy ? null : _test,
                  icon: const Icon(Icons.verified_outlined, size: 18),
                  label: const Text("اختبار المفتاح"),
                ),
              ],
            ),
            if (!isDefault)
              TextButton(
                onPressed: () =>
                    widget.state.setDefaultProvider(provider.id),
                child: const Text("خليها المنصة الافتراضية"),
              ),
          ],
        ),
      ),
    );
  }
}
