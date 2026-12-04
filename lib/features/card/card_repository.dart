import 'package:flutter/foundation.dart';

import 'card_model.dart';

/// What every portfolio data source must be able to do (the CRUD list).
///
/// There are two versions:
/// - `FakeCardRepository`: in memory, for the demo in Chrome and the tests.
/// - `FirestoreCardRepository`: real Cloud Firestore, on the phone.
/// Screens only use this type, so they never know which one is running.
///
/// It extends [ChangeNotifier] so screens can listen and reload the list
/// after something is created, updated or deleted.
abstract class CardRepository extends ChangeNotifier {
  /// True for the fake (demo) data. Settings shows "Demo mode" or "Online".
  bool get isDemo;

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

/// A database error that already has a friendly message for the user,
/// e.g. "Check your internet connection and try again."
class CardException implements Exception {
  const CardException(this.message);

  final String message;

  @override
  String toString() => message;
}

/// The message to show for [error]: the friendly one from a
/// [CardException], or [fallback] for anything else.
String cardErrorMessage(Object error, String fallback) {
  return error is CardException ? error.message : fallback;
}
