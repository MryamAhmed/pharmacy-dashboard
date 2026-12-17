/// Guards the tab enums whose `index` is relied on by screens (tab order must
/// match the bottom-nav / TabBar children).
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:pharmacy_app/core/enums/doctor_details_tab.dart';
import 'package:pharmacy_app/core/enums/home_shell_tab.dart';
import 'package:pharmacy_app/core/enums/pharmacy_details_tab.dart';

void main() {
  test('HomeShellTab order matches the bottom nav items', () {
    expect(HomeShellTab.values, [
      HomeShellTab.home,
      HomeShellTab.pharmacies,
      HomeShellTab.rates,
      HomeShellTab.users,
    ]);
    expect(HomeShellTab.home.index, 0);
    expect(HomeShellTab.users.index, 3);
  });

  test('DoctorDetailsTab has about then rating', () {
    expect(DoctorDetailsTab.values, [
      DoctorDetailsTab.about,
      DoctorDetailsTab.rating,
    ]);
  });

  test('PharmacyDetailsTab has owner then pharmacy', () {
    expect(PharmacyDetailsTab.values, [
      PharmacyDetailsTab.owner,
      PharmacyDetailsTab.pharmacy,
    ]);
  });
}
