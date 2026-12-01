import 'package:cloud_firestore/cloud_firestore.dart';

import 'card_model.dart';

/// Real Firestore version. Not used while `useFakeData` is true.
/// List and delete will be added in the Firebase phase.
class CardService {
  CardService({FirebaseFirestore? firestore})
    : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get _cards =>
      _firestore.collection('cards');

  /// Saves a new portfolio. Firestore picks the id (`doc()` with no name).
  Future<CardModel> createCard(CardModel draft) async {
    final doc = _cards.doc();
    final card = draft.copyWith(id: doc.id);

    await doc.set({
      ...card.toFirestore(),
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    });

    return card;
  }

  Future<CardModel?> getCard(String id) async {
    final snapshot = await _cards.doc(id).get();
    if (!snapshot.exists) return null;
    return CardModel.fromFirestore(snapshot);
  }

  Future<void> updateCard(CardModel card) async {
    await _cards.doc(card.id).update({
      ...card.toFirestore(),
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }
}
