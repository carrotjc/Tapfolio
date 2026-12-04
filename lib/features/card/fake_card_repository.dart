import 'card_model.dart';
import 'card_repository.dart';
import 'portfolio_link.dart';

/// Pretend database for the UI-first phase.
///
/// It keeps portfolios in a normal Dart list in memory, so everything resets
/// when the app restarts. Each method waits a moment to act like a real
/// network call, so the screens can show a loading state.
///
/// After every change it calls `notifyListeners()`, so any screen that
/// listens (like the dashboard) reloads automatically.
class FakeCardRepository extends CardRepository {
  /// The pretend logged-in user.
  static const currentUserId = 'fake-user-1';
  static const currentUserEmail = 'student@example.com';

  /// Another pretend user, so we can test "registered to someone else".
  static const otherUserId = 'fake-user-2';

  static const _fakeDelay = Duration(milliseconds: 300);

  @override
  bool get isDemo => true;

  final List<CardModel> _cards = [
    CardModel(
      id: 'fake-card-1',
      ownerId: currentUserId,
      fullName: 'Alex Rivera',
      title: 'IT Student',
      organization: 'Sample University',
      email: 'alex.rivera@example.com',
      phone: '0912 345 6789',
      website: 'https://example.com/alex',
      bio: 'I build small mobile apps and like UI design.',
      links: const [
        PortfolioLink(
          title: 'GitHub',
          url: 'https://github.com/alex-rivera-sample',
        ),
        PortfolioLink(
          title: 'LinkedIn',
          url: 'https://linkedin.com/in/alex-rivera-sample',
        ),
      ],
      createdAt: DateTime(2026, 10, 1),
      updatedAt: DateTime(2026, 10, 1),
    ),
    CardModel(
      id: 'fake-card-2',
      ownerId: currentUserId,
      fullName: 'Alex Rivera',
      title: 'Freelance Photographer',
      email: 'photos@example.com',
      bio: 'Events and portraits.',
      createdAt: DateTime(2026, 10, 15),
      updatedAt: DateTime(2026, 11, 2),
    ),
    CardModel(
      id: 'fake-card-3',
      ownerId: otherUserId,
      fullName: 'Jamie Cruz',
      title: 'Graphic Designer',
      organization: 'Studio Example',
      email: 'jamie@example.com',
      website: 'https://example.com/jamie',
      bio: 'Logos, posters and brand kits.',
      links: const [
        PortfolioLink(
          title: 'Behance',
          url: 'https://behance.net/jamie-designs-sample',
        ),
      ],
      createdAt: DateTime(2026, 9, 20),
      updatedAt: DateTime(2026, 9, 20),
    ),
  ];

  int _nextNumber = 4;

  /// READ (list): only the portfolios owned by [ownerId].
  /// Like the real app, you never get a list of everyone's portfolios.
  @override
  Future<List<CardModel>> myCards(String ownerId) async {
    await Future<void>.delayed(_fakeDelay);
    return List.unmodifiable(_cards.where((card) => card.ownerId == ownerId));
  }

  /// READ (one): returns null when the id does not exist
  /// (the scan screen will show this as "unregistered").
  @override
  Future<CardModel?> getCard(String id) async {
    await Future<void>.delayed(_fakeDelay);
    for (final card in _cards) {
      if (card.id == id) return card;
    }
    return null;
  }

  /// CREATE: gives the new portfolio an id, like Firestore's auto id.
  @override
  Future<CardModel> createCard(CardModel draft) async {
    await Future<void>.delayed(_fakeDelay);
    final now = DateTime.now();
    final card = draft.copyWith(
      id: 'fake-card-${_nextNumber++}',
      createdAt: now,
      updatedAt: now,
    );
    _cards.add(card);
    notifyListeners();
    return card;
  }

  /// UPDATE: replaces the portfolio that has the same id.
  @override
  Future<void> updateCard(CardModel card) async {
    await Future<void>.delayed(_fakeDelay);
    final index = _cards.indexWhere((c) => c.id == card.id);
    if (index == -1) throw StateError('Portfolio not found.');
    _cards[index] = card.copyWith(updatedAt: DateTime.now());
    notifyListeners();
  }

  /// DELETE: removes the portfolio with this id.
  @override
  Future<void> deleteCard(String id) async {
    await Future<void>.delayed(_fakeDelay);
    final before = _cards.length;
    _cards.removeWhere((card) => card.id == id);
    if (_cards.length == before) throw StateError('Portfolio not found.');
    notifyListeners();
  }
}
