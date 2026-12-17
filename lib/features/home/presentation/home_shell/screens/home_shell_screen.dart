// Flutter imports:
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

// Project imports:
import '../../../../../core/constants/test_keys.dart';
import '../../../../../shared/presentation/widgets/app_scaffold.dart';
import '../../doctors_tab/doctors/cubit/doctors_cubit.dart';
import '../../doctors_tab/doctors/screens/doctors_screen.dart';
import '../../home_tab/cubit/home_tab_cubit.dart';
import '../../home_tab/screens/home_tab_screen.dart';
import '../../pharmacy_management_tab/pharmcy/cubit/pharmacy_cubit.dart';
import '../../pharmacy_management_tab/pharmcy/screens/pharmacy_management_screen.dart';
import '../../rate_modules_tab/rate/cubit/rate_cubit.dart';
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

  @override
  void initState() {
    super.initState();
    // The Home tab is the landing tab — load it right away.
    _loadTab(0);
  }

  /// Asks the tab's cubit to fetch its data. Each cubit's `load()` is
  /// idempotent, so only the first visit hits the API — the other tabs'
  /// requests no longer all fire right after login.
  void _loadTab(int index) {
    switch (index) {
      case 0:
        context.read<HomeTabCubit>().load();
      case 1:
        context.read<PharmacyCubit>().load();
      case 2:
        context.read<RateCubit>().load();
      case 3:
        context.read<DoctorsCubit>().load();
    }
  }

  void _onTabTapped(int index) {
    setState(() => _currentIndex = index);
    _loadTab(index);
  }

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
