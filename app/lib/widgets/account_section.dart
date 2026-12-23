import "package:flutter/material.dart";

import "../l10n/app_strings.dart";
import "../services/app_state.dart";
import "../services/auth_service.dart";
import "../theme/app_theme.dart";
import "app_toast.dart";
import "common.dart";

/// Account card for Settings: magic-link + Google sign-in when signed
/// out; identity, sync status and sign-out when signed in.
class AccountSection extends StatefulWidget {
  const AccountSection({super.key, required this.state});
  final AppState state;

  @override
  State<AccountSection> createState() => _AccountSectionState();
}

class _AccountSectionState extends State<AccountSection> {
  final _email = TextEditingController();
  bool _busy = false;

  AppState get state => widget.state;
  AppStrings get s => AppStrings(state.language);

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  Future<void> _sendLink() async {
    final email = _email.text.trim();
    if (email.isEmpty) {
      AppToast.error(context, title: s.enterEmail, icon: Icons.mail_outline);
      return;
    }
    if (!email.contains("@") || !email.contains(".")) {
      AppToast.error(context, title: s.invalidEmail, icon: Icons.mail_outline);
      return;
    }
    setState(() => _busy = true);
    try {
      await state.sendMagicLink(email);
      if (mounted) {
        AppToast.success(context,
            title: s.toastCheckEmail,
            message: s.magicLinkSent(email),
            icon: Icons.mark_email_read_outlined);
      }
    } on AuthException catch (e) {
      if (mounted) {
        AppToast.error(context,
            title: s.toastAuthProblem, message: s.authError(e.key));
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _google() async {
    setState(() => _busy = true);
    try {
      await state.signInWithGoogle();
    } on AuthException catch (e) {
      if (mounted && e.key != "cancelled") {
        AppToast.error(context,
            title: s.toastAuthProblem, message: s.authError(e.key));
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _signOut() async {
    await state.signOut();
    if (mounted) {
      AppToast.info(context,
          title: s.toastSignedOut,
          message: s.signedOut,
          icon: Icons.logout_outlined);
    }
  }

  String get _syncLabel {
    switch (state.syncStatus) {
      case SyncStatus.synced:
        return s.syncSynced;
      case SyncStatus.syncing:
        return s.syncSyncing;
      case SyncStatus.error:
        return s.syncError;
      case SyncStatus.unavailable:
        return s.accountUnavailable;
      case SyncStatus.localOnly:
        return s.syncLocalOnly;
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: state,
      builder: (context, _) {
        final s = this.s;
        return Card(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.cardPadding),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SectionTitle(s.account),
                if (!state.firebaseAvailable) ...[
                  Text(s.accountUnavailable,
                      style:
                          const TextStyle(color: AppColors.textSecondary)),
                ] else if (state.signedIn) ...[
                  Row(
                    children: [
                      CircleAvatar(
                        radius: 24,
                        backgroundColor: AppColors.surfaceVariant,
                        backgroundImage: state.userPhotoUrl != null
                            ? NetworkImage(state.userPhotoUrl!)
                            : null,
                        child: state.userPhotoUrl == null
                            ? const Icon(Icons.person_outline,
                                color: AppColors.textSecondary)
                            : null,
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(s.signedInAs,
                                style: const TextStyle(
                                    color: AppColors.textSecondary,
                                    fontSize: 13)),
                            Text(
                              state.userName?.isNotEmpty == true
                                  ? "${state.userName} · ${state.userEmail}"
                                  : (state.userEmail ?? ""),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                  fontWeight: FontWeight.w700),
                              textDirection: TextDirection.ltr,
                              textAlign: TextAlign.start,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(top: 2),
                        child: Icon(
                        state.syncStatus == SyncStatus.synced
                            ? Icons.cloud_done_outlined
                            : state.syncStatus == SyncStatus.syncing
                                ? Icons.cloud_sync_outlined
                                : Icons.cloud_off_outlined,
                        size: 20,
                        color: state.syncStatus == SyncStatus.synced
                            ? AppColors.red
                            : AppColors.textSecondary,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(_syncLabel,
                            style: const TextStyle(
                                color: AppColors.textSecondary)),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  OutlinedButton.icon(
                    onPressed: _busy ? null : _signOut,
                    icon: const Icon(Icons.logout_outlined),
                    label: Text(s.signOut,
                        maxLines: 1, overflow: TextOverflow.ellipsis),
                  ),
                ] else ...[
                  Text(s.accountSub,
                      style:
                          const TextStyle(color: AppColors.textSecondary)),
                  const SizedBox(height: 16),
                  TextField(
                    controller: _email,
                    keyboardType: TextInputType.emailAddress,
                    autocorrect: false,
                    textDirection: TextDirection.ltr,
                    decoration: InputDecoration(
                      labelText: s.email,
                      hintText: "you@example.com",
                      prefixIcon: const Icon(Icons.mail_outline),
                    ),
                    onSubmitted: (_) => _busy ? null : _sendLink(),
                  ),
                  const SizedBox(height: 12),
                  FilledButton.icon(
                    onPressed: _busy ? null : _sendLink,
                    icon: _busy
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(strokeWidth: 2))
                        : const Icon(Icons.link_outlined),
                    label: Text(_busy ? s.sendingLink : s.sendMagicLink,
                        maxLines: 1, overflow: TextOverflow.ellipsis),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    child: Row(
                      children: [
                        const Expanded(child: Divider()),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          child: Text(s.orDivider,
                              style: const TextStyle(
                                  color: AppColors.textSecondary)),
                        ),
                        const Expanded(child: Divider()),
                      ],
                    ),
                  ),
                  OutlinedButton.icon(
                    onPressed: _busy ? null : _google,
                    icon: const Icon(Icons.g_mobiledata, size: 24),
                    label: Text(s.continueGoogle,
                        maxLines: 1, overflow: TextOverflow.ellipsis),
                  ),
                  const SizedBox(height: 12),
                  Text(_syncLabel,
                      style:
                          const TextStyle(color: AppColors.textSecondary)),
                ],
              ],
            ),
          ),
        );
      },
    );
  }
}
