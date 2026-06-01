import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/app_state.dart';
import '../theme/app_theme.dart';
import '../screens/dashboard_screen.dart';
import '../screens/customers_screen.dart';
import '../screens/appointments_screen.dart';
import '../screens/reminders_screen.dart';
import '../screens/invoices_screen.dart';
import '../screens/settings_screen.dart';
import '../screens/web_dashboard_screen.dart';

class AppShell extends StatelessWidget {
  const AppShell({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<AppState>(
      builder: (context, state, _) {
        return LayoutBuilder(
          builder: (context, constraints) {
            if (constraints.maxWidth >= 768) {
              return _DesktopShell(state: state);
            }
            return _MobileShell(state: state);
          },
        );
      },
    );
  }
}

class _DesktopShell extends StatelessWidget {
  final AppState state;
  const _DesktopShell({required this.state});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardColor = isDark ? AppTheme.cardDark : AppTheme.cardLight;
    final borderColor = isDark ? AppTheme.borderDark : AppTheme.borderLight;
    final textColor = isDark ? AppTheme.textPrimaryDark : AppTheme.textPrimaryLight;
    final mutedColor = AppTheme.textSecondary;

    return Scaffold(
      body: Row(
        children: [
          Container(
            width: 256,
            decoration: BoxDecoration(
              color: cardColor,
              border: Border(right: BorderSide(color: borderColor)),
            ),
            child: Column(
              children: [
                Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    border: Border(bottom: BorderSide(color: borderColor)),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 48,
                        height: 48,
                        decoration: AppTheme.gradientDecoration(radius: 12),
                        child: const Icon(Icons.ac_unit, color: Colors.white, size: 24),
                      ),
                      const SizedBox(width: 12),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('CoolCare',
                              style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w600,
                                  color: textColor)),
                          Text('AC Service Pro',
                              style: TextStyle(fontSize: 12, color: mutedColor)),
                        ],
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.all(16),
                    children: [
                      ..._navItems(context, state, textColor),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    border: Border(top: BorderSide(color: borderColor)),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        decoration: AppTheme.gradientDecoration(radius: 20),
                        child: Center(
                          child: Text(state.profileInitials,
                              style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w600,
                                  fontSize: 14)),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                                state.profileName.isNotEmpty
                                    ? state.profileName
                                    : 'Your Name',
                                style: TextStyle(
                                    fontWeight: FontWeight.w500,
                                    fontSize: 14,
                                    color: textColor)),
                            Text(
                                state.profileRole.isNotEmpty
                                    ? state.profileRole
                                    : 'Technician',
                                style: TextStyle(
                                    fontSize: 12, color: mutedColor)),
                          ],
                        ),
                      ),
                      IconButton(
                        icon: Icon(Icons.logout_rounded, size: 18, color: mutedColor),
                        onPressed: () => state.logout(),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Expanded(child: _currentScreen(state)),
        ],
      ),
    );
  }
}

class _MobileShell extends StatelessWidget {
  final AppState state;
  const _MobileShell({required this.state});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardColor = isDark ? AppTheme.cardDark : AppTheme.cardLight;
    final textColor = isDark ? AppTheme.textPrimaryDark : AppTheme.textPrimaryLight;
    final mutedColor = AppTheme.textSecondary;

    final bottomNavItems = [
      MainTab.dashboard,
      MainTab.customers,
      MainTab.appointments,
      MainTab.reminders,
      MainTab.invoices,
    ];

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: AppTheme.gradientDecoration(radius: 10),
              child: const Icon(Icons.ac_unit, color: Colors.white, size: 18),
            ),
            const SizedBox(width: 10),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('CoolCare',
                    style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: textColor)),
                Text('AC Service Pro',
                    style: TextStyle(fontSize: 10, color: mutedColor)),
              ],
            ),
          ],
        ),
        actions: [
          Builder(
            builder: (context) => IconButton(
              icon: const Icon(Icons.menu_rounded),
              onPressed: () => Scaffold.of(context).openEndDrawer(),
            ),
          ),
        ],
      ),
      endDrawer: Drawer(
        width: 256,
        backgroundColor: cardColor,
        child: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Menu',
                        style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                            color: textColor)),
                    IconButton(
                      icon: const Icon(Icons.close_rounded),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  children: _navItems(context, state, textColor,
                      closeDrawer: true),
                ),
              ),
            ],
          ),
        ),
      ),
      body: _currentScreen(state),
      bottomNavigationBar: NavigationBar(
        selectedIndex: bottomNavItems.indexOf(state.currentTab).clamp(0, 4),
        onDestinationSelected: (i) => state.setTab(bottomNavItems[i]),
        destinations: const [
          NavigationDestination(
              icon: Icon(Icons.home_outlined),
              selectedIcon: Icon(Icons.home_rounded),
              label: 'Dashboard'),
          NavigationDestination(
              icon: Icon(Icons.people_outline_rounded),
              selectedIcon: Icon(Icons.people_rounded),
              label: 'Customers'),
          NavigationDestination(
              icon: Icon(Icons.calendar_today_outlined),
              selectedIcon: Icon(Icons.calendar_today_rounded),
              label: 'Schedule'),
          NavigationDestination(
              icon: Icon(Icons.notifications_none_rounded),
              selectedIcon: Icon(Icons.notifications_rounded),
              label: 'Reminders'),
          NavigationDestination(
              icon: Icon(Icons.description_outlined),
              selectedIcon: Icon(Icons.description_rounded),
              label: 'Invoices'),
        ],
      ),
    );
  }
}

List<Widget> _navItems(
  BuildContext context,
  AppState state,
  Color textColor, {
  bool closeDrawer = false,
}) {
  final items = [
    (MainTab.dashboard, Icons.home_rounded, 'Dashboard'),
    (MainTab.customers, Icons.people_rounded, 'Customers'),
    (MainTab.appointments, Icons.calendar_today_rounded, 'Schedule'),
    (MainTab.reminders, Icons.notifications_rounded, 'Reminders'),
    (MainTab.invoices, Icons.description_rounded, 'Invoices'),
    (MainTab.settings, Icons.settings_rounded, 'Settings'),
  ];

  return [
    ...items.map((item) {
      final isActive = state.currentTab == item.$1;
      return Padding(
        padding: const EdgeInsets.only(bottom: 4),
        child: Material(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(12),
          child: InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: () {
              state.setTab(item.$1);
              if (closeDrawer) Navigator.pop(context);
            },
            child: Ink(
              decoration: isActive
                  ? AppTheme.gradientDecoration(radius: 12)
                  : BoxDecoration(borderRadius: BorderRadius.circular(12)),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                child: Row(
                  children: [
                    Icon(item.$2,
                        size: 20,
                        color: isActive ? Colors.white : textColor),
                    const SizedBox(width: 12),
                    Text(item.$3,
                        style: TextStyle(
                            color: isActive ? Colors.white : textColor,
                            fontWeight: FontWeight.w500)),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
    }),
    Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: () {
            state.setTab(MainTab.webDashboard);
            if (closeDrawer) Navigator.pop(context);
          },
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              children: [
                Icon(Icons.dashboard_rounded, size: 20, color: textColor),
                const SizedBox(width: 12),
                Text('Web Dashboard',
                    style: TextStyle(
                        color: textColor, fontWeight: FontWeight.w500)),
              ],
            ),
          ),
        ),
      ),
    ),
  ];
}

Widget _currentScreen(AppState state) {
  switch (state.currentTab) {
    case MainTab.dashboard:
      return const DashboardScreen();
    case MainTab.customers:
      return const CustomersScreen();
    case MainTab.appointments:
      return const AppointmentsScreen();
    case MainTab.reminders:
      return const RemindersScreen();
    case MainTab.invoices:
      return const InvoicesScreen();
    case MainTab.settings:
      return const SettingsScreen();
    case MainTab.webDashboard:
      return const WebDashboardScreen();
  }
}
