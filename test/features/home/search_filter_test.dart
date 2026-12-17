import 'package:flutter_test/flutter_test.dart';
import 'package:pharmacy_app/core/enums/pharmacy_filter.dart';
import 'package:pharmacy_app/features/home/domain/entities/doctor_entity.dart';
import 'package:pharmacy_app/features/home/domain/entities/pharmacy_entity.dart';
import 'package:pharmacy_app/features/home/presentation/doctors_tab/doctors/cubit/doctors_state.dart';
import 'package:pharmacy_app/features/home/presentation/pharmacy_management_tab/pharmcy/cubit/pharmacy_states.dart';

/// Search on the Pharmacy and Users tabs filters the loaded list.
void main() {
  final pharmacies = [
    PharmacyEntity(
      id: '1',
      pharmacyName: 'Yara',
      ownerName: 'Hassan',
      status: 'Pending',
    ),
    PharmacyEntity(
      id: '2',
      pharmacyName: 'Egy',
      ownerName: 'Yara M',
      status: 'Approved',
    ),
    PharmacyEntity(
      id: '3',
      pharmacyName: 'Test',
      ownerName: 'Aya',
      status: 'Pending',
    ),
  ];

  group('PharmacyState.filteredPharmacy', () {
    test('empty query keeps everything under the chip', () {
      final state = PharmacyState(pharmacies: pharmacies);
      expect(state.filteredPharmacy.length, 3);
    });

    test('matches pharmacy or owner name, case-insensitive', () {
      final state = PharmacyState(pharmacies: pharmacies, query: ' yARA ');
      expect(state.filteredPharmacy.map((p) => p.id), ['1', '2']);
    });

    test('combines with the status chip', () {
      final state = PharmacyState(
        pharmacies: pharmacies,
        query: 'yara',
        selectedFilter: PharmacyFilter.pending,
      );
      expect(state.filteredPharmacy.map((p) => p.id), ['1']);
    });
  });

  test('DoctorsState.visibleDoctors filters by name', () {
    const state = DoctorsState(
      doctors: [
        DoctorEntity(username: 'Maryam'),
        DoctorEntity(username: 'aya'),
      ],
      query: 'MAR',
    );
    expect(state.visibleDoctors.map((d) => d.username), ['Maryam']);
  });
}
