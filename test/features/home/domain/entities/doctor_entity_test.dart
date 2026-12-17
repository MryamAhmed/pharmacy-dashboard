/// Unit tests for [DoctorEntity]: `isBlocked`, defaults and `toString`.
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:pharmacy_app/features/home/domain/entities/doctor_entity.dart';

void main() {
  group('DoctorEntity.isBlocked', () {
    test('is true for "Blocked" in any case', () {
      expect(const DoctorEntity(status: 'Blocked').isBlocked, isTrue);
      expect(const DoctorEntity(status: 'blocked').isBlocked, isTrue);
      expect(const DoctorEntity(status: 'BLOCKED').isBlocked, isTrue);
    });

    test('is false for the numeric "0" status and other values', () {
      expect(const DoctorEntity(status: '0').isBlocked, isFalse);
      expect(const DoctorEntity(status: 'Active').isBlocked, isFalse);
      expect(const DoctorEntity(status: ' Blocked').isBlocked, isFalse);
    });

    test('is false for null status', () {
      expect(const DoctorEntity().isBlocked, isFalse);
    });
  });

  group('DoctorEntity defaults', () {
    test('collections default to empty and scalars to null', () {
      const doctor = DoctorEntity();

      expect(doctor.id, isNull);
      expect(doctor.languages, isEmpty);
      expect(doctor.workExperience, isEmpty);
      expect(doctor.skills, isEmpty);
      expect(doctor.ratings, isEmpty);
    });
  });

  test('toString is readable (not "Instance of ...")', () {
    const doctor = DoctorEntity(id: 'd1', username: 'yara', status: '0');

    expect(doctor.toString(), contains('id: d1'));
    expect(doctor.toString(), contains('username: yara'));
  });
}
