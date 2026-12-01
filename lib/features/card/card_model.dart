import 'package:cloud_firestore/cloud_firestore.dart';

import '../../app_config.dart';
import 'portfolio_link.dart';

/// One portfolio (one NFC sticker points to one of these).
///
/// Only [fullName] is required. The other fields may be empty strings.
/// Old documents without `links` still load (they get an empty list).
class CardModel {
  const CardModel({
    required this.id,
    required this.ownerId,
    required this.fullName,
    this.title = '',
    this.organization = '',
    this.email = '',
    this.phone = '',
    this.website = '',
    this.bio = '',
    this.links = const [],
    this.createdAt,
    this.updatedAt,
  });

  final String id;
  final String ownerId;
  final String fullName;
  final String title;
  final String organization;
  final String email;
  final String phone;
  final String website;
  final String bio;

  /// Extra links with titles the user chose (e.g. GitHub, Behance).
  final List<PortfolioLink> links;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  /// The link written on the sticker, e.g. https://.../card/abc123
  String get publicUrl => '$publicCardBaseUrl$id';

  /// Makes a copy with some fields changed. Used when editing a portfolio,
  /// because the fields are `final` and cannot be changed directly.
  CardModel copyWith({
    String? id,
    String? ownerId,
    String? fullName,
    String? title,
    String? organization,
    String? email,
    String? phone,
    String? website,
    String? bio,
    List<PortfolioLink>? links,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return CardModel(
      id: id ?? this.id,
      ownerId: ownerId ?? this.ownerId,
      fullName: fullName ?? this.fullName,
      title: title ?? this.title,
      organization: organization ?? this.organization,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      website: website ?? this.website,
      bio: bio ?? this.bio,
      links: links ?? this.links,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  /// The data saved in Firestore. The id is the document name, so it is not
  /// stored inside the document. Timestamps are added by the service.
  Map<String, Object?> toFirestore() => {
    'ownerId': ownerId,
    'fullName': fullName,
    'title': title,
    'organization': organization,
    'email': email,
    'phone': phone,
    'website': website,
    'bio': bio,
    'links': [for (final link in links) link.toMap()],
  };

  factory CardModel.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> snapshot,
  ) {
    final data = snapshot.data();
    if (data == null) {
      throw FormatException('Card ${snapshot.id} has no data.');
    }

    String requiredString(String key) {
      final value = data[key];
      if (value is! String || value.isEmpty) {
        throw FormatException('Card ${snapshot.id} has an invalid $key.');
      }
      return value;
    }

    // Missing optional fields become an empty string instead of crashing.
    String optionalString(String key) {
      final value = data[key];
      return value is String ? value : '';
    }

    // A missing or broken `links` list becomes empty; broken entries are
    // skipped.
    List<PortfolioLink> optionalLinks() {
      final value = data['links'];
      if (value is! List) return const [];
      return [for (final item in value) ?PortfolioLink.fromMap(item)];
    }

    DateTime? optionalDate(String key) {
      final value = data[key];
      return value is Timestamp ? value.toDate() : null;
    }

    return CardModel(
      id: snapshot.id,
      ownerId: requiredString('ownerId'),
      fullName: requiredString('fullName'),
      title: optionalString('title'),
      organization: optionalString('organization'),
      email: optionalString('email'),
      phone: optionalString('phone'),
      website: optionalString('website'),
      bio: optionalString('bio'),
      links: optionalLinks(),
      createdAt: optionalDate('createdAt'),
      updatedAt: optionalDate('updatedAt'),
    );
  }
}
