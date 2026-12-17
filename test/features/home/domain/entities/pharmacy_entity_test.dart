/// Unit tests for the computed getters on [PharmacyEntity]: `isVerified`,
/// `displayName`, and the document getters.
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:pharmacy_app/features/home/domain/entities/pharmacy_entity.dart';

void main() {
  group('PharmacyEntity.isVerified', () {
    bool verifiedFor(String? status) =>
        PharmacyEntity(status: status).isVerified;

    test('is true for "Verified" and "Approved" in any case', () {
      expect(verifiedFor('Verified'), isTrue);
      expect(verifiedFor('verified'), isTrue);
      expect(verifiedFor('VERIFIED'), isTrue);
      expect(verifiedFor('Approved'), isTrue);
      expect(verifiedFor('approved'), isTrue);
    });

    test('is false for Pending / Rejected / Unverified / other statuses', () {
      expect(verifiedFor('Pending'), isFalse);
      expect(verifiedFor('Rejected'), isFalse);
      expect(verifiedFor('Unverified'), isFalse);
      expect(verifiedFor('Not Verified'), isFalse);
      expect(verifiedFor('Blocked'), isFalse);
      expect(verifiedFor('Suspended'), isFalse);
      expect(verifiedFor('something else'), isFalse);
    });

    test('is false for null or empty status', () {
      expect(verifiedFor(null), isFalse);
      expect(verifiedFor(''), isFalse);
    });

    test('ignores spaces, underscores and dashes in the status', () {
      expect(verifiedFor('Ver ified'), isTrue);
      expect(verifiedFor('ver_ified'), isTrue);
      expect(verifiedFor('Ap-proved'), isTrue);
    });
  });

  group('PharmacyEntity.displayName', () {
    test('prefers the pharmacy name', () {
      expect(
        PharmacyEntity(pharmacyName: 'yara', ownerName: 'Aya').displayName,
        'yara',
      );
    });

    test('trims the pharmacy name', () {
      expect(PharmacyEntity(pharmacyName: '  yara  ').displayName, 'yara');
    });

    test('falls back to the owner name when the name is null / blank', () {
      expect(
        PharmacyEntity(pharmacyName: null, ownerName: 'Aya').displayName,
        'Aya',
      );
      expect(
        PharmacyEntity(pharmacyName: '   ', ownerName: 'Aya').displayName,
        'Aya',
      );
      expect(
        PharmacyEntity(pharmacyName: '', ownerName: 'Aya').displayName,
        'Aya',
      );
    });

    test('trims the owner name fallback', () {
      expect(PharmacyEntity(ownerName: '  Aya ').displayName, 'Aya');
    });

    test('is empty when both names are missing', () {
      expect(PharmacyEntity().displayName, '');
      expect(PharmacyEntity(ownerName: '  ').displayName, '');
    });
  });

  group('PharmacyEntity documents', () {
    test('taxCardDocument accepts data: URIs and http(s) links', () {
      expect(
        PharmacyEntity(taxCard: 'data:image/png;base64,AAAA').taxCardDocument,
        'data:image/png;base64,AAAA',
      );
      expect(
        PharmacyEntity(taxCard: 'https://x.test/tax.pdf').taxCardDocument,
        'https://x.test/tax.pdf',
      );
      expect(
        PharmacyEntity(taxCard: 'http://x.test/tax.pdf').taxCardDocument,
        'http://x.test/tax.pdf',
      );
    });

    test('taxCardDocument is null for junk text or null', () {
      expect(PharmacyEntity(taxCard: 'abcdefg').taxCardDocument, isNull);
      expect(PharmacyEntity(taxCard: '').taxCardDocument, isNull);
      expect(PharmacyEntity().taxCardDocument, isNull);
    });

    test('nationalIdDocument accepts files but not a plain ID number', () {
      expect(
        PharmacyEntity(
          ownerNationalId: 'data:application/pdf;base64,AAAA',
        ).nationalIdDocument,
        'data:application/pdf;base64,AAAA',
      );
      expect(
        PharmacyEntity(ownerNationalId: '29901010101010').nationalIdDocument,
        isNull,
      );
      expect(PharmacyEntity().nationalIdDocument, isNull);
    });
  });

  group('PharmacyEntity.toString', () {
    test('reports image lengths instead of the full base64 strings', () {
      final text = PharmacyEntity(
        id: '1',
        pharmacyName: 'yara',
        logo: 'abcde',
        taxCard: 'ab',
      ).toString();

      expect(text, contains('name: yara'));
      expect(text, contains('logo: 5 chars'));
      expect(text, contains('taxCard: 2 chars'));
      expect(text, isNot(contains('abcde')));
    });

    test('shows 0 chars for missing images', () {
      expect(PharmacyEntity().toString(), contains('logo: 0 chars'));
    });
  });
}
