import "package:flutter/material.dart";

import "../l10n/app_strings.dart";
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
    final s = AppStrings(state.language);
    return ListView(
      padding: const EdgeInsets.fromLTRB(
          AppSpacing.page, 16, AppSpacing.page, 28),
      children: [
        Text(s.providersTitle,
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800)),
        const SizedBox(height: 6),
        Text(
          s.providersSub,
          style: TextStyle(color: AppColors.textSecondary),
        ),
        const SizedBox(height: 20),
        for (var i = 0; i < allProviders.length; i++) ...[
          if (i > 0) const SizedBox(height: AppSpacing.cardGap),
          _ProviderCard(state: state, provider: allProviders[i]),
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

  AppStrings get s => AppStrings(widget.state.language);

  Future<void> _save() async {
    if (_key.text.trim().isEmpty) {
      showSnack(context, s.pasteKeyFirst(widget.provider.displayName));
      return;
    }
    if (widget.provider.requiresDomain && _domain.text.trim().isEmpty) {
      showSnack(context, s.needsDomain(widget.provider.displayName));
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
    showSnack(context, s.keySaved(widget.provider.displayName));
  }

  /// Tests the key by shortening example.com on the provider.
  Future<void> _test() async {
    if (_key.text.trim().isEmpty) {
      showSnack(context, s.pasteKeyToTest);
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
            s.keyWorks(widget.provider.displayName));
      }
    } on ProviderException catch (e) {
      if (mounted) showSnack(context, s.providerError(e.errorKey, provider: e.providerName, code: e.statusCode));
    } catch (_) {
      if (mounted) showSnack(context, s.providerError(ShortenerProvider.networkErrorKey));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _delete() async {
    await widget.state.deleteProviderKey(widget.provider.id);
    if (!mounted) return;
    setState(() => _key.clear());
    showSnack(context, s.keyDeleted(widget.provider.displayName));
  }

  @override
  Widget build(BuildContext context) {
    final s = this.s;
    final provider = widget.provider;
    final connected = widget.state.keyFor(provider.id) != null;
    final isDefault =
        widget.state.defaultProvider == provider.id;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.cardPadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Container(
                  width: 48,
                  height: 48,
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
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                              fontSize: 17, fontWeight: FontWeight.w700)),
                      Text(
                        connected ? s.connected : s.notConnected,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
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
                if (isDefault) ...[
                  const SizedBox(width: 12),
                  Chip(
                    label: Text(s.defaultChip),
                    visualDensity: VisualDensity.compact,
                  ),
                ],
              ],
            ),
            const SizedBox(height: 10),
            Text(s.keyHint(provider.id),
                style: const TextStyle(color: AppColors.textSecondary)),
            const SizedBox(height: 6),
            Text(s.providerLimits(provider.id),
                style: const TextStyle(
                    color: AppColors.textSecondary, fontSize: 13)),
            const SizedBox(height: 14),
            TextField(
              controller: _key,
              obscureText: !_showKey,
              autocorrect: false,
              enableSuggestions: false,
              textDirection: TextDirection.ltr,
              decoration: InputDecoration(
                labelText: s.apiKey,
                prefixIcon: const Icon(Icons.key_outlined),
                suffixIcon: IconButton(
                  tooltip: _showKey ? s.hideKey : s.showKey,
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
              autocorrect: false,
              enableSuggestions: false,
              keyboardType: TextInputType.url,
              textDirection: TextDirection.ltr,
              decoration: InputDecoration(
                labelText: provider.requiresDomain
                    ? s.domainRequired
                    : s.domainOptional,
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
                    child: Text(_busy ? s.saving : s.save,
                        maxLines: 1, overflow: TextOverflow.ellipsis),
                  ),
                ),
                if (connected) ...[
                  const SizedBox(width: AppSpacing.cardGap),
                  Expanded(
                    child: OutlinedButton(
                      onPressed: _busy ? null : _delete,
                      child: Text(s.deleteKey,
                          maxLines: 1, overflow: TextOverflow.ellipsis),
                    ),
                  ),
                ],
              ],
            ),
            const SizedBox(height: 4),
            Row(
              children: [
                Expanded(
                  child: TextButton.icon(
                    onPressed: () => openLink(context, provider.helpUrl),
                    icon: const Icon(Icons.open_in_new, size: 18),
                    label: Text(s.whereKey,
                        maxLines: 1, overflow: TextOverflow.ellipsis),
                  ),
                ),
                Expanded(
                  child: TextButton.icon(
                    onPressed: _busy ? null : _test,
                    icon: const Icon(Icons.verified_outlined, size: 18),
                    label: Text(s.testKey,
                        maxLines: 1, overflow: TextOverflow.ellipsis),
                  ),
                ),
              ],
            ),
            if (!isDefault)
              SizedBox(
                width: double.infinity,
                child: TextButton(
                  onPressed: () =>
                      widget.state.setDefaultProvider(provider.id),
                  child: Text(s.makeDefault,
                      maxLines: 1, overflow: TextOverflow.ellipsis),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
