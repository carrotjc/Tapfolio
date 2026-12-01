import 'package:flutter_test/flutter_test.dart';
import 'package:tapfolio_v1/features/card/portfolio_validators.dart';

void main() {
  test('full name is required and limited', () {
    expect(validateFullName(''), isNotNull);
    expect(validateFullName('   '), isNotNull);
    expect(validateFullName('A'), isNotNull);
    expect(validateFullName('Alex Rivera'), isNull);
    expect(validateFullName('x' * 61), isNotNull);
  });

  test('optional fields accept empty values', () {
    expect(validateOptionalEmail(''), isNull);
    expect(validateOptionalPhone(''), isNull);
    expect(validateOptionalWebsite(''), isNull);
    expect(validateBio(''), isNull);
  });

  test('email check', () {
    expect(validateOptionalEmail('alex@example.com'), isNull);
    expect(validateOptionalEmail('alex@'), isNotNull);
  });

  test('phone check', () {
    expect(validateOptionalPhone('0912 345 6789'), isNull);
    expect(validateOptionalPhone('+63 (912) 345-6789'), isNull);
    expect(validateOptionalPhone('12345'), isNotNull); // too few digits
    expect(validateOptionalPhone('0912abc'), isNotNull); // letters
  });

  test('website check and https:// is added', () {
    expect(validateOptionalWebsite('example.com'), isNull);
    expect(validateOptionalWebsite('https://example.com/alex'), isNull);
    expect(validateOptionalWebsite('localhost'), isNotNull);
    expect(validateOptionalWebsite('my site.com'), isNotNull);
    expect(normalizeWebsite('example.com'), 'https://example.com');
    expect(normalizeWebsite('http://example.com'), 'http://example.com');
    expect(normalizeWebsite(''), '');
  });

  test('bio is limited to 200 characters', () {
    expect(validateBio('x' * 200), isNull);
    expect(validateBio('x' * 201), isNotNull);
  });

  test('link title is required and limited', () {
    expect(validateLinkTitle(''), isNotNull);
    expect(validateLinkTitle('GitHub'), isNull);
    expect(validateLinkTitle('My Behance'), isNull);
    expect(validateLinkTitle('x' * 31), isNotNull);
  });

  test('link address is required and must be a web address', () {
    expect(validateLinkUrl(''), isNotNull);
    expect(validateLinkUrl('github.com/alex'), isNull);
    expect(validateLinkUrl('https://behance.net/jamie'), isNull);
    expect(validateLinkUrl('not a link'), isNotNull);
    expect(validateLinkUrl('localhost'), isNotNull);
  });
}
