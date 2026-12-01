import 'package:flutter/foundation.dart';

import 'card_model.dart';

/// What every portfolio data source must be able to do (the CRUD list).
///
/// There will be two versions:
/// - `FakeCardRepository`: in memory, for the UI-first phase (now).
/// - a Firestore version, added in the Firebase phase.
/// Screens only use this type, so they never know which one is running.
///
/// It extends [ChangeNotifier] so screens can listen and reload the list
/// after something is created, updated or deleted.
abstract class CardRepository extends ChangeNotifier {
  /// READ (list): only the portfolios owned by [ownerId].
  Future<List<CardModel>> myCards(String ownerId);

  /// READ (one): `null` when no portfolio has this id.
  Future<CardModel?> getCard(String id);

  /// CREATE: returns the saved portfolio with its new id.
  Future<CardModel> createCard(CardModel draft);

  /// UPDATE: replaces the portfolio that has the same id.
  Future<void> updateCard(CardModel card);

  /// DELETE: removes the portfolio with this id.
  Future<void> deleteCard(String id);
}
