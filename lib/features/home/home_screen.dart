import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../app_messages.dart';
import '../../app_routes.dart';
import '../auth/auth_provider.dart';
import '../card/card_model.dart';
import '../card/card_repository.dart';
import '../../theme/brand_button.dart';
import '../../theme/tapfolio_logo.dart';
import 'portfolio_tile.dart';

/// Dashboard: the list of portfolios owned by the signed-in user.
///
/// How the list stays up to date:
/// 1. `_load()` asks the repository for my cards and keeps the Future.
/// 2. FutureBuilder shows a spinner, an error, the empty message, or the list.
/// 3. We listen to the repository. When a card is created, edited or
///    deleted, it calls notifyListeners() and we run `_load()` again.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late final CardRepository _repository;
  late Future<List<CardModel>> _cardsFuture;

  @override
  void initState() {
    super.initState();
    _repository = context.read<CardRepository>();
    _repository.addListener(_load);
    _cardsFuture = _fetch(); // first load (setState is not allowed here)
  }

  @override
  void dispose() {
    _repository.removeListener(_load);
    super.dispose();
  }

  Future<List<CardModel>> _fetch() {
    final userId = context.read<AuthProvider>().user?.id ?? '';
    return _repository.myCards(userId);
  }

  /// Reload: start a new request and rebuild with it.
  void _load() {
    // Block body { } on purpose: an arrow (=>) would return the Future,
    // and setState does not allow returning a Future.
    setState(() {
      _cardsFuture = _fetch();
    });
  }

  /// For pull-to-refresh: reloads and waits until the new list arrives.
  Future<void> _refresh() async {
    _load();
    await _cardsFuture;
  }

  void _onAction(CardModel card, PortfolioAction action) {
    switch (action) {
      case PortfolioAction.view:
        Navigator.pushNamed(context, AppRoutes.portfolioView, arguments: card);
      case PortfolioAction.edit:
        // Pass the card to the form, so it opens in edit mode.
        Navigator.pushNamed(context, AppRoutes.portfolioForm, arguments: card);
      case PortfolioAction.delete:
        _confirmDelete(card);
    }
  }

  Future<void> _confirmDelete(CardModel card) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        icon: const Icon(Icons.delete_outline),
        title: const Text('Delete this portfolio?'),
        content: Text(
          '"${card.fullName}" will be removed. Anyone who taps its sticker '
          'will see "Portfolio not found". This cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(dialogContext).colorScheme.error,
              foregroundColor: Theme.of(dialogContext).colorScheme.onError,
              minimumSize: const Size(88, 44),
            ),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return; // tapped Cancel or outside

    final messenger = ScaffoldMessenger.of(context);
    try {
      await _repository.deleteCard(card.id);
      messenger.showMessage('Portfolio deleted.');
    } catch (_) {
      messenger.showMessage('Could not delete. Please try again.');
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();

    return Scaffold(
      appBar: AppBar(
        // The brand in the top-left corner, like a product header.
        centerTitle: false,
        titleSpacing: 20,
        title: const TapfolioWordmark(height: 28),
        actions: [
          IconButton(
            tooltip: 'Settings',
            icon: const Icon(Icons.settings_outlined),
            onPressed: () => Navigator.pushNamed(context, AppRoutes.settings),
          ),
          const SizedBox(width: 8),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openScan,
        icon: const Icon(Icons.nfc_rounded),
        label: const Text('Scan'),
      ),
      body: Center(
        child: ConstrainedBox(
          // Wide screens show two columns, so allow more width there.
          constraints: const BoxConstraints(maxWidth: 1000),
          child: FutureBuilder<List<CardModel>>(
            future: _cardsFuture,
            builder: (context, snapshot) {
              final cards = snapshot.data;
              final header = _Header(
                email: auth.user?.email ?? '',
                count: cards?.length,
              );

              // First load only. On reloads we keep showing the old list.
              if (cards == null && !snapshot.hasError) {
                return _LoadingView(header: header);
              }
              if (snapshot.hasError) {
                return _MessageView(
                  header: header,
                  icon: Icons.cloud_off_outlined,
                  title: 'Could not load your portfolios',
                  message: 'Check your connection and try again.',
                  action: OutlinedButton.icon(
                    onPressed: _load,
                    icon: const Icon(Icons.refresh),
                    label: const Text('Try again'),
                  ),
                );
              }

              return RefreshIndicator(
                onRefresh: _refresh,
                child: cards!.isEmpty
                    ? _MessageView(
                        header: header,
                        showLogo: true,
                        title: 'No portfolios yet',
                        message:
                            'Scan a blank NFC sticker to create your first '
                            'portfolio.',
                        action: SizedBox(
                          width: 240,
                          child: BrandButton(
                            label: 'Scan a sticker',
                            icon: Icons.nfc_rounded,
                            onPressed: _openScan,
                          ),
                        ),
                      )
                    : _PortfolioList(
                        header: header,
                        cards: cards,
                        onAction: _onAction,
                      ),
              );
            },
          ),
        ),
      ),
    );
  }

  void _openScan() => Navigator.pushNamed(context, AppRoutes.scan);
}

/// Email, the big "My portfolios" heading and the count badge.
class _Header extends StatelessWidget {
  const _Header({required this.email, required this.count});

  final String email;

  /// Null while loading (no badge yet).
  final int? count;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final count = this.count;

    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 8, 4, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            email,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 4),
          // Wrap: the badge drops below the heading on very narrow screens.
          Wrap(
            spacing: 12,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text('My portfolios', style: theme.textTheme.headlineMedium),
              // Hidden when empty: the empty message already says so.
              if (count != null && count > 0)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: scheme.primary.withValues(alpha: 0.12),
                    border: Border.all(
                      color: scheme.primary.withValues(alpha: 0.35),
                    ),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    '$count ${count == 1 ? 'portfolio' : 'portfolios'}',
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: scheme.primary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Page padding shared by every state, with room at the bottom so the
/// Scan button never covers the last card.
const _pagePadding = EdgeInsets.fromLTRB(16, 4, 16, 96);

/// The header, then the cards: one column on phones, two on wide screens.
class _PortfolioList extends StatelessWidget {
  const _PortfolioList({
    required this.header,
    required this.cards,
    required this.onAction,
  });

  final Widget header;
  final List<CardModel> cards;
  final void Function(CardModel card, PortfolioAction action) onAction;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final twoColumns = constraints.maxWidth >= 760;
        const gap = 12.0;
        final tileWidth = twoColumns
            ? (constraints.maxWidth - _pagePadding.horizontal - gap) / 2
            : double.infinity;

        return ListView(
          padding: _pagePadding,
          children: [
            header,
            Wrap(
              spacing: gap,
              runSpacing: gap,
              children: [
                for (final card in cards)
                  SizedBox(
                    width: tileWidth,
                    child: PortfolioTile(
                      key: ValueKey(card.id),
                      card: card,
                      onAction: (action) => onAction(card, action),
                    ),
                  ),
              ],
            ),
          ],
        );
      },
    );
  }
}

/// Grey placeholder cards in the shape of the real ones, shown during the
/// first load instead of a spinner.
class _LoadingView extends StatelessWidget {
  const _LoadingView({required this.header});

  final Widget header;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    Widget bar(double width, double height) => Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(6),
      ),
    );

    return ListView(
      padding: _pagePadding,
      children: [
        header,
        for (var i = 0; i < 3; i++)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    bar(52, 52),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          bar(140, 14),
                          const SizedBox(height: 10),
                          bar(200, 12),
                          const SizedBox(height: 14),
                          bar(110, 20),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }
}

/// Header + a centered message, for the empty and error states.
/// It is a ListView so pull-to-refresh still works when there is no list.
class _MessageView extends StatelessWidget {
  const _MessageView({
    required this.header,
    required this.title,
    required this.message,
    this.icon,
    this.showLogo = false,
    this.action,
  });

  final Widget header;
  final String title;
  final String message;
  final IconData? icon;

  /// Show the Tapfolio symbol in a soft glow instead of [icon].
  final bool showLogo;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return ListView(
      padding: _pagePadding,
      children: [
        header,
        const SizedBox(height: 32),
        Center(
          child: Container(
            width: 132,
            height: 132,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [
                  scheme.primary.withValues(alpha: 0.22),
                  Colors.transparent,
                ],
              ),
            ),
            child: showLogo
                ? const TapfolioMark(size: 84)
                : Icon(icon, size: 56, color: scheme.primary),
          ),
        ),
        const SizedBox(height: 20),
        Text(
          title,
          style: theme.textTheme.titleLarge,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 8),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Text(
            message,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
            textAlign: TextAlign.center,
          ),
        ),
        if (action != null) ...[
          const SizedBox(height: 28),
          Center(child: action),
        ],
      ],
    );
  }
}
