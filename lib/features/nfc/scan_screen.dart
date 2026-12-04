import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../theme/glass_card.dart';
import '../../app_config.dart';
import '../../app_messages.dart';
import '../../app_routes.dart';
import '../auth/auth_provider.dart';
import '../card/card_format.dart';
import '../card/card_model.dart';
import '../card/card_repository.dart';
import '../../theme/pill_button.dart';
import '../../theme/initials_avatar.dart';
import 'scan_logic.dart';
import 'scan_pulse.dart';
import 'sticker_service.dart';

/// A pretend sticker for testing without NFC (Chrome and the tests).
class PretendTag {
  const PretendTag(this.label, this.icon, this.url);

  final String label;
  final IconData icon;

  /// The link "stored" on the sticker. Null = blank sticker.
  final String? url;
}

/// One pretend sticker for every case the scan screen must handle.
const pretendTags = [
  PretendTag('Blank sticker', Icons.crop_square, null),
  PretendTag('Sticker with other data', Icons.link, 'https://example.com/menu'),
  PretendTag(
    'My sticker',
    Icons.person_outline,
    '${publicCardBaseUrl}fake-card-1',
  ),
  PretendTag(
    "Someone else's sticker",
    Icons.people_outline,
    '${publicCardBaseUrl}fake-card-3',
  ),
  PretendTag(
    'Sticker of a deleted portfolio',
    Icons.link_off,
    '${publicCardBaseUrl}deleted-123',
  ),
];

/// The steps of the scan screen, in order.
/// `unavailable` = NFC is off, missing, or a sticker could not be read.
enum _Stage { waiting, reading, result, writing, written, unavailable }

/// Scan screen: read a sticker, show what it is, and register blank ones.
///
/// Flow for an unregistered sticker:
///   result -> (ask before overwriting old data) -> form -> save portfolio
///   -> tap the same sticker again -> write its link -> done
///
/// On the phone the sticker is read with real NFC ([StickerService]).
/// In Chrome and the tests there is no NFC, so the user picks one of the
/// [pretendTags] instead.
class ScanScreen extends StatefulWidget {
  const ScanScreen({super.key});

  @override
  State<ScanScreen> createState() => _ScanScreenState();
}

class _ScanScreenState extends State<ScanScreen> {
  /// Real NFC on the phone, pretend in Chrome / tests.
  late final StickerService _stickers = context.read<StickerService>();

  _Stage _stage = _Stage.waiting;
  ScanResult? _result;
  CardModel? _writtenCard;

  /// The serial number of the scanned sticker, so the link is only written
  /// to that same sticker. Null for pretend stickers.
  String? _stickerId;

  /// Why NFC cannot be used right now (shown in the `unavailable` stage).
  String _problem = '';

  /// A portfolio that was saved, but its link could not be written to a
  /// sticker yet (e.g. the phone moved away). The next "Register" tries to
  /// write it again, so the user does not fill in the form twice.
  CardModel? _unwrittenCard;

  @override
  void initState() {
    super.initState();
    // Real NFC: start listening as soon as the screen is open.
    if (!_stickers.isPretend) _listen();
  }

  @override
  void dispose() {
    // Leaving the screen: stop waiting for a sticker.
    _stickers.cancel();
    super.dispose();
  }

  /// Real NFC only: checks that NFC is on, then waits for a sticker.
  Future<void> _listen() async {
    final status = await _stickers.status();
    if (!mounted) return;
    if (status != NfcStatus.ready) {
      _showProblem(
        status == NfcStatus.off
            ? 'NFC is turned off. Turn it on in your phone settings, '
                  'then tap Try again.'
            : 'This phone does not have NFC, so it cannot read stickers.',
      );
      return;
    }

    setState(() => _stage = _Stage.waiting);
    try {
      final read = await _stickers.read();
      if (!mounted) return;
      await _check(read.content, stickerId: read.stickerId);
    } on StickerCancelled {
      return; // the user left or cancelled on purpose
    } catch (error) {
      if (!mounted) return;
      _showProblem(
        error is StickerException
            ? error.message
            : 'Could not read the sticker. Please try again.',
      );
    }
  }

  void _showProblem(String message) {
    setState(() {
      _problem = message;
      _stage = _Stage.unavailable;
    });
  }

  /// Step 1: decide what the sticker is (blank / mine / someone else's).
  /// [content] = what is on the sticker (null = blank).
  Future<void> _check(String? content, {String? stickerId}) async {
    setState(() {
      _stage = _Stage.reading;
      _stickerId = stickerId;
    });
    try {
      final result = await checkTag(
        tagUrl: content,
        repository: context.read<CardRepository>(),
        myUserId: context.read<AuthProvider>().user?.id ?? '',
      );
      if (!mounted) return;
      setState(() {
        _result = result;
        _stage = _Stage.result;
      });
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showMessage(
        cardErrorMessage(
          error,
          'Could not check the sticker. Please try again.',
        ),
      );
      _scanAnother();
    }
  }

  /// A pretend sticker was picked (Chrome / tests).
  Future<void> _scanPretend(PretendTag tag) async {
    setState(() => _stage = _Stage.reading);
    await Future<void>.delayed(const Duration(milliseconds: 600));
    if (!mounted) return;
    await _check(tag.url);
  }

  /// Step 2 (unregistered only): fill in the form, then write the sticker.
  Future<void> _register() async {
    final result = _result;
    if (result == null) return;

    // Rule: never overwrite data on a sticker without asking first.
    if (result.existingData != null && !await _confirmOverwrite(result)) {
      return;
    }
    if (!mounted) return;

    // Already saved earlier, only the writing failed: just try again.
    final unwritten = _unwrittenCard;
    if (unwritten != null) {
      await _write(unwritten);
      return;
    }

    // The form returns the saved portfolio (with its new id), or null if
    // the user went back without saving.
    final saved = await Navigator.pushNamed(context, AppRoutes.portfolioForm);
    if (saved is! CardModel || !mounted) return;

    await _write(saved);
  }

  /// Step 3: write the portfolio's link to the sticker.
  /// Real NFC: the user holds the same sticker to the phone again.
  Future<void> _write(CardModel card) async {
    setState(() => _stage = _Stage.writing);
    try {
      await _stickers.writeUrl(card.publicUrl, sameStickerId: _stickerId);
      if (!mounted) return;
      setState(() {
        _writtenCard = card;
        _unwrittenCard = null;
        _stage = _Stage.written;
      });
      ScaffoldMessenger.of(context).showMessage('Sticker registered.');
    } on StickerCancelled {
      if (!mounted) return;
      // Cancelled: the portfolio is saved, the sticker is not written yet.
      setState(() {
        _unwrittenCard = card;
        _stage = _Stage.result;
      });
    } catch (error) {
      if (!mounted) return;
      // Go back to the result so the user can try again.
      setState(() {
        _unwrittenCard = card;
        _stage = _Stage.result;
      });
      ScaffoldMessenger.of(context).showMessage(
        error is StickerException
            ? '${error.message} Your portfolio is saved; tap Register to '
                  'try again.'
            : 'Could not write to the sticker. Your portfolio is saved; '
                  'tap Register to try again.',
      );
    }
  }

  Future<bool> _confirmOverwrite(ScanResult result) async {
    final replace = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        icon: const Icon(Icons.warning_amber_rounded),
        title: const Text('Replace the data on this sticker?'),
        content: Text(
          'This sticker already contains:\n${result.existingData}\n\n'
          'Registering it will replace that with your Tapfolio link.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Replace'),
          ),
        ],
      ),
    );
    return replace ?? false;
  }

  void _scanAnother() {
    setState(() {
      _stage = _Stage.waiting;
      _result = null;
      _writtenCard = null;
      _stickerId = null;
    });
    if (!_stickers.isPretend) _listen();
  }

  void _open(String route, CardModel card) {
    Navigator.pushNamed(context, route, arguments: card);
  }

  /// Edit my portfolio, then show the saved values in the result.
  Future<void> _editMine(CardModel card) async {
    final saved = await Navigator.pushNamed(
      context,
      AppRoutes.portfolioForm,
      arguments: card,
    );
    if (saved is! CardModel || !mounted) return;
    setState(() {
      _result = ScanResult(
        outcome: ScanOutcome.mine,
        message: _result?.message ?? 'This sticker is registered to you.',
        card: saved,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final pretend = _stickers.isPretend;

    return PopScope(
      // Don't leave while the database is being checked, or while a
      // pretend sticker is being "written". (Real writing waits for the
      // user, so leaving is allowed: it cancels the wait.)
      canPop:
          _stage != _Stage.reading && !(pretend && _stage == _Stage.writing),
      child: Scaffold(
        // Plain back arrow and a short title, like the scan design.
        appBar: AppBar(title: const Text('Scan')),
        body: switch (_stage) {
          _Stage.waiting => _searchingView(
            title: 'Hold your phone near the sticker',
            message:
                'Keep the back of your phone on the sticker until it is read',
            showCancel: true,
            showPretend: pretend,
          ),
          _Stage.reading => _searchingView(
            title: 'Reading the sticker...',
            message: 'Keep the phone still.',
          ),
          _Stage.writing when pretend => _searchingView(
            title: 'Writing to the sticker...',
            message: 'Keep holding it still.',
          ),
          _Stage.writing => _searchingView(
            title: 'Tap the same sticker again',
            message:
                'Hold it on the back of your phone to save your link. '
                'Keep it still until it is done.',
            onCancel: _stickers.cancel,
          ),
          _Stage.unavailable => _problemView(),
          _Stage.result || _Stage.written => Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
                children: _stage == _Stage.result
                    ? _resultView(_result!)
                    : _writtenView(_writtenCard!),
              ),
            ),
          ),
        },
      ),
    );
  }

  /// The design's scanning layout: rings in the middle, the instruction
  /// under them, and a blue Cancel link when [showCancel] or [onCancel].
  ///
  /// Spacers spread everything over the screen; on small screens it
  /// scrolls instead of overflowing.
  Widget _searchingView({
    required String title,
    required String message,
    bool showCancel = false,
    bool showPretend = false,
    VoidCallback? onCancel,
  }) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return SafeArea(
      top: false,
      child: CustomScrollView(
        slivers: [
          SliverFillRemaining(
            hasScrollBody: false,
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 420),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 32),
                  child: Column(
                    children: [
                      const Spacer(flex: 3),
                      const ScanPulse(),
                      const Spacer(flex: 3),
                      Text(
                        title,
                        style: theme.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 12),
                      Text(
                        message,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: scheme.onSurface.withValues(alpha: 0.85),
                        ),
                        textAlign: TextAlign.center,
                      ),
                      if (showCancel || onCancel != null) ...[
                        const SizedBox(height: 48),
                        TextButton(
                          onPressed:
                              onCancel ?? () => Navigator.maybePop(context),
                          style: TextButton.styleFrom(
                            foregroundColor: scheme.primary,
                            textStyle: theme.textTheme.titleMedium?.copyWith(
                              fontSize: 17,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          child: const Text('Cancel'),
                        ),
                      ],
                      const Spacer(flex: 2),
                      // No NFC (Chrome / emulator): pick a pretend sticker
                      // instead. Small, at the bottom, so the screen still
                      // looks like the real thing.
                      if (showPretend)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 16),
                          child: TextButton.icon(
                            onPressed: _pickPretendTag,
                            style: TextButton.styleFrom(
                              foregroundColor: scheme.onSurfaceVariant,
                            ),
                            icon: const Icon(Icons.science_outlined, size: 18),
                            label: const Text('Use a pretend sticker'),
                          ),
                        )
                      else
                        const SizedBox(height: 64),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// NFC is off / missing, or the sticker could not be read.
  Widget _problemView() {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(32),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _StatusIcon(Icons.portable_wifi_off, scheme.error),
              Text(
                'Cannot scan right now',
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),
              Text(
                _problem,
                style: theme.textTheme.bodyMedium,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 32),
              PillButton(label: 'Try again', onPressed: _listen),
              const SizedBox(height: 12),
              TextButton(
                onPressed: () => Navigator.maybePop(context),
                child: const Text('Cancel'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Opens the list of pretend stickers; "scans" the one that is picked.
  Future<void> _pickPretendTag() async {
    final theme = Theme.of(context);
    final tag = await showModalBottomSheet<PretendTag>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      backgroundColor: theme.dialogTheme.backgroundColor,
      builder: (sheetContext) => SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Pretend stickers', style: theme.textTheme.titleMedium),
              const SizedBox(height: 4),
              Text(
                'Chrome and the emulator have no NFC. Pick a sticker to '
                'test each case.',
                style: theme.textTheme.bodySmall,
              ),
              const SizedBox(height: 12),
              for (final tag in pretendTags)
                ListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 4),
                  leading: _TintedIcon(tag.icon),
                  title: Text(tag.label),
                  subtitle: Text(
                    tag.url ?? '(empty)',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => Navigator.pop(sheetContext, tag),
                ),
            ],
          ),
        ),
      ),
    );
    if (tag != null && mounted) await _scanPretend(tag);
  }

  List<Widget> _resultView(ScanResult result) {
    final scheme = Theme.of(context).colorScheme;
    final card = result.card;
    final scanAgain = OutlinedButton.icon(
      onPressed: _scanAnother,
      icon: const Icon(Icons.refresh),
      label: const Text('Scan another sticker'),
    );

    return switch (result.outcome) {
      ScanOutcome.unregistered => [
        _StatusIcon(Icons.add_card_outlined, scheme.secondary),
        _ResultText(title: 'Not registered', message: result.message),
        if (_unwrittenCard != null) ...[
          const SizedBox(height: 20),
          _InfoBox(
            icon: Icons.save_outlined,
            text:
                'Your saved portfolio "${_unwrittenCard!.fullName}" will be '
                'written to this sticker.',
          ),
        ],
        if (result.existingData != null) ...[
          const SizedBox(height: 20),
          _InfoBox(
            icon: Icons.info_outline,
            text: 'Current data: ${result.existingData}',
          ),
        ],
        const SizedBox(height: 28),
        PillButton(label: 'Register this sticker', onPressed: _register),
        const SizedBox(height: 12),
        scanAgain,
      ],
      ScanOutcome.mine => [
        _StatusIcon(Icons.verified_user_outlined, scheme.primary),
        _ResultText(title: 'Your sticker', message: result.message),
        const SizedBox(height: 20),
        _CardSummary(card: card!),
        const SizedBox(height: 28),
        PillButton(label: 'Edit portfolio', onPressed: () => _editMine(card)),
        const SizedBox(height: 12),
        OutlinedButton.icon(
          onPressed: () => _open(AppRoutes.portfolioView, card),
          icon: const Icon(Icons.visibility_outlined),
          label: const Text('View portfolio'),
        ),
        const SizedBox(height: 12),
        scanAgain,
      ],
      ScanOutcome.someoneElse => [
        _StatusIcon(Icons.people_outline, scheme.onSurfaceVariant),
        _ResultText(title: "Someone else's sticker", message: result.message),
        const SizedBox(height: 20),
        _CardSummary(card: card!),
        const SizedBox(height: 28),
        PillButton(
          label: 'View portfolio',
          onPressed: () => _open(AppRoutes.portfolioView, card),
        ),
        const SizedBox(height: 12),
        scanAgain,
      ],
    };
  }

  List<Widget> _writtenView(CardModel card) {
    final scheme = Theme.of(context).colorScheme;
    return [
      _StatusIcon(Icons.check_rounded, scheme.primary),
      const _ResultText(
        title: 'Sticker registered',
        message:
            'Anyone who taps this sticker will open your portfolio. '
            'No app needed.',
      ),
      const SizedBox(height: 20),
      _CardSummary(card: card),
      const SizedBox(height: 12),
      _InfoBox(icon: Icons.link, text: card.publicUrl),
      const SizedBox(height: 28),
      PillButton(label: 'Done', onPressed: () => Navigator.pop(context)),
      const SizedBox(height: 12),
      OutlinedButton.icon(
        onPressed: _scanAnother,
        icon: const Icon(Icons.refresh),
        label: const Text('Scan another sticker'),
      ),
    ];
  }
}

// ---------- small building blocks used above ----------

/// Big round status icon at the top of a result, in the result's color
/// (violet = not registered, blue = yours / done, grey = someone else's).
class _StatusIcon extends StatelessWidget {
  const _StatusIcon(this.icon, this.color);

  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 24, bottom: 20),
      child: Center(
        child: Container(
          width: 96,
          height: 96,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: color.withValues(alpha: 0.14),
            border: Border.all(color: color.withValues(alpha: 0.45)),
            boxShadow: [
              BoxShadow(color: color.withValues(alpha: 0.25), blurRadius: 28),
            ],
          ),
          child: Icon(icon, size: 44, color: color),
        ),
      ),
    );
  }
}

/// Small rounded square with a tinted icon (list rows).
class _TintedIcon extends StatelessWidget {
  const _TintedIcon(this.icon);

  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        color: scheme.primary.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Icon(icon, size: 20, color: scheme.primary),
    );
  }
}

class _ResultText extends StatelessWidget {
  const _ResultText({required this.title, required this.message});

  final String title;
  final String message;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      children: [
        Text(
          title,
          style: theme.textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.w700,
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 8),
        Text(
          message,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}

/// The portfolio on the sticker: gradient initials, name and title.
class _CardSummary extends StatelessWidget {
  const _CardSummary({required this.card});

  final CardModel card;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final subtitle = titleLine(card.title, card.organization);
    return GlassCard(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            InitialsAvatar(name: card.fullName, size: 48),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(card.fullName, style: theme.textTheme.titleMedium),
                  if (subtitle.isNotEmpty) ...[
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _InfoBox extends StatelessWidget {
  const _InfoBox({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        border: Border.all(color: scheme.outlineVariant),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: scheme.onSurfaceVariant),
          const SizedBox(width: 10),
          Expanded(child: Text(text, style: theme.textTheme.bodySmall)),
        ],
      ),
    );
  }
}
