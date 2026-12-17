// Flutter imports:
import 'package:flutter/material.dart';

// Project imports:
import '../../../../../core/constants/test_keys.dart';
import '../../../../../shared/presentation/widgets/app_scaffold.dart';
import '../../doctors_tab/doctors/screens/doctors_screen.dart';
import '../../home_tab/screens/home_tab_screen.dart';
import '../../pharmacy_management_tab/pharmcy/screens/pharmacy_management_screen.dart';
import '../../rate_modules_tab/rate/screens/rate_screen.dart';
import '../widgets/home_bottom_nav_bar.dart';

/// Bottom-navigation shell for the home module.
///
/// Hosts the four tabs (Home, Pharmacy Management, Rate, User Management) in
/// an [IndexedStack] so switching tabs preserves each tab's scroll position
/// and state instead of rebuilding it from scratch.
///
/// [HomeTabCubit] and [RateCubit] are provided once by the `home` [GoRoute]
/// (see `app_router.dart`'s `MultiBlocProvider`), not per-tab here — both
/// tabs' `BlocBuilder`s simply resolve them from that ancestor context.
class HomeShellScreen extends StatefulWidget {
  const HomeShellScreen({required Key key}) : super(key: key);

  @override
  State<HomeShellScreen> createState() => _HomeShellScreenState();
}

class _HomeShellScreenState extends State<HomeShellScreen> {
  int _currentIndex = 0;

  // Built once — each tab keeps its own state across tab switches.
  // Order must match HomeShellTab, whose `index` is used by the quick
  // actions to switch tabs.
  late final List<Widget> _tabs = [
    HomeTabScreen(
      key: const Key(TestKeys.homeTabPage),
      onOpenTab: (tab) => _onTabTapped(tab.index),
    ),
    const PharmacyManagementScreen(key: Key(TestKeys.pharmacyManagementPage)),
    const RateScreen(key: Key(TestKeys.ratePage)),
    // Users (profile) tab is 4th — keep in sync with HomeBottomNavBar's
    // item order.
    const DoctorsScreen(key: Key(TestKeys.doctorsPage)),
  ];

  void _onTabTapped(int index) => setState(() => _currentIndex = index);

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      key: const Key(TestKeys.homeShellScaffold),
      mobileBody: IndexedStack(index: _currentIndex, children: _tabs),
      bottomNavigationBar: HomeBottomNavBar(
        currentIndex: _currentIndex,
        onTap: _onTabTapped,
      ),
    );
  }
}
