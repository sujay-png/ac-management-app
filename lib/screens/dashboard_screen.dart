import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../providers/app_state.dart';
import '../theme/app_theme.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardColor = isDark ? AppTheme.cardDark : AppTheme.cardLight;
    final borderColor = isDark ? AppTheme.borderDark : AppTheme.borderLight;
    final textColor =
        isDark ? AppTheme.textPrimaryDark : AppTheme.textPrimaryLight;
    final mutedColor = AppTheme.textSecondary;

    final todayStr = DateFormat('yyyy-MM-dd').format(DateTime.now());
    final todayApts =
        state.appointments.where((a) => a.date == todayStr).length;
    final paidRevenue = state.invoices
        .where((inv) => inv.status == 'paid')
        .fold(0.0, (s, inv) => s + inv.total);
    final now = DateTime.now();
    final thisMonthApts = state.appointments.where((a) {
      final d = DateTime.tryParse(a.date);
      return d != null && d.month == now.month && d.year == now.year;
    }).length;

    final stats = [
      _StatItem(
        title: 'Total Customers',
        value: state.customers.length.toString(),
        change: '+12.5%',
        icon: Icons.people_rounded,
        colors: const [Color(0xFF0EA5E9), Color(0xFF06B6D4)],
      ),
      _StatItem(
        title: 'This Month',
        value: thisMonthApts.toString(),
        change: 'services',
        icon: Icons.ac_unit_rounded,
        colors: const [Color(0xFF3B82F6), Color(0xFF8B5CF6)],
      ),
      _StatItem(
        title: 'Revenue (Paid)',
        value: paidRevenue > 0
            ? '₹${NumberFormat('#,##0').format(paidRevenue.toInt())}'
            : '₹0',
        change: '+18.7%',
        icon: Icons.currency_rupee_rounded,
        colors: const [Color(0xFF06B6D4), Color(0xFF0EA5E9)],
      ),
      _StatItem(
        title: 'Today',
        value: todayApts.toString(),
        change: 'appointments',
        icon: Icons.calendar_today_rounded,
        colors: const [Color(0xFF8B5CF6), Color(0xFFEC4899)],
      ),
    ];

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Flexible(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Dashboard',
                            style: TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                                color: textColor)),
                        const SizedBox(height: 4),
                        Text("Welcome back! Here's your overview.",
                            style: TextStyle(
                                color: mutedColor, fontSize: 13),
                            overflow: TextOverflow.ellipsis),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 8),
                    decoration: BoxDecoration(
                      color: cardColor,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: borderColor),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 8,
                          height: 8,
                          decoration: const BoxDecoration(
                            color: Color(0xFF22C55E),
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text('Online',
                            style: TextStyle(
                                fontSize: 13, color: textColor)),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              LayoutBuilder(builder: (context, constraints) {
                if (constraints.maxWidth >= 600) {
                  return IntrinsicHeight(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        for (int i = 0; i < stats.length; i++) ...[
                          if (i > 0) const SizedBox(width: 12),
                          Expanded(child: _StatCard(item: stats[i])),
                        ],
                      ],
                    ),
                  );
                }
                return Column(
                  children: [
                    IntrinsicHeight(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Expanded(child: _StatCard(item: stats[0])),
                          const SizedBox(width: 12),
                          Expanded(child: _StatCard(item: stats[1])),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    IntrinsicHeight(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Expanded(child: _StatCard(item: stats[2])),
                          const SizedBox(width: 12),
                          Expanded(child: _StatCard(item: stats[3])),
                        ],
                      ),
                    ),
                  ],
                );
              }),
              const SizedBox(height: 24),

              _UpcomingServices(
                appointments: state.appointments,
                cardColor: cardColor,
                borderColor: borderColor,
                textColor: textColor,
                mutedColor: mutedColor,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatItem {
  final String title;
  final String value;
  final String change;
  final IconData icon;
  final List<Color> colors;

  const _StatItem({
    required this.title,
    required this.value,
    required this.change,
    required this.icon,
    required this.colors,
  });
}

class _StatCard extends StatelessWidget {
  final _StatItem item;
  const _StatCard({required this.item});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardColor = isDark ? AppTheme.cardDark : AppTheme.cardLight;
    final borderColor = isDark ? AppTheme.borderDark : AppTheme.borderLight;
    final textColor =
        isDark ? AppTheme.textPrimaryDark : AppTheme.textPrimaryLight;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: item.colors,
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: item.colors[0].withValues(alpha: 0.35),
                      blurRadius: 8,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: Icon(item.icon, color: Colors.white, size: 22),
              ),
              if (item.change.contains('%'))
                Row(
                  children: [
                    const Icon(Icons.arrow_upward_rounded,
                        size: 14, color: Color(0xFF22C55E)),
                    Text(item.change,
                        style: const TextStyle(
                            color: Color(0xFF22C55E),
                            fontSize: 12,
                            fontWeight: FontWeight.w500)),
                  ],
                ),
            ],
          ),
          const SizedBox(height: 12),
          Text(item.title,
              style: TextStyle(
                  color: AppTheme.textSecondary, fontSize: 12)),
          const SizedBox(height: 4),
          Text(item.value,
              style: TextStyle(
                  color: textColor,
                  fontSize: 24,
                  fontWeight: FontWeight.bold)),
          if (!item.change.contains('%'))
            Text(item.change,
                style: TextStyle(
                    color: AppTheme.textSecondary, fontSize: 11)),
        ],
      ),
    );
  }
}


class _UpcomingServices extends StatelessWidget {
  final List appointments;
  final Color cardColor;
  final Color borderColor;
  final Color textColor;
  final Color mutedColor;

  const _UpcomingServices({
    required this.appointments,
    required this.cardColor,
    required this.borderColor,
    required this.textColor,
    required this.mutedColor,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    // Show upcoming (today and future) appointments, sorted
    final now = DateTime.now();
    final todayStr = DateFormat('yyyy-MM-dd').format(now);
    final upcoming = appointments
        .where((a) => a.date.compareTo(todayStr) >= 0)
        .toList()
      ..sort((a, b) {
        final cmp = a.date.compareTo(b.date);
        if (cmp != 0) return cmp;
        return a.time.compareTo(b.time);
      });

    final display = upcoming.take(5).toList();

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: borderColor),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Upcoming Services',
                      style: TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 16,
                          color: textColor)),
                  Text('Next appointments',
                      style: TextStyle(color: mutedColor, fontSize: 12)),
                ],
              ),
              TextButton(
                onPressed: () => context
                    .read<AppState>()
                    .setTab(MainTab.appointments),
                child: const Text('View All',
                    style: TextStyle(
                        color: AppTheme.primary,
                        fontWeight: FontWeight.w500)),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (display.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 16),
              child: Center(
                child: Text('No upcoming appointments',
                    style: TextStyle(color: mutedColor)),
              ),
            )
          else
            ...display.map((a) {
              final isConfirmed = a.status == 'completed';
              final dt = DateTime.tryParse(a.date);
              final dateLabel = dt != null
                  ? (a.date == todayStr
                      ? 'Today'
                      : DateFormat('EEE, d MMM').format(dt))
                  : a.date;
              return Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: isDark
                        ? Colors.white.withValues(alpha: 0.04)
                        : Colors.black.withValues(alpha: 0.02),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                        color: borderColor.withValues(alpha: 0.5)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(a.customer,
                              style: TextStyle(
                                  fontWeight: FontWeight.w600,
                                  color: textColor)),
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 2),
                            decoration: BoxDecoration(
                              color: isConfirmed
                                  ? const Color(0xFF22C55E)
                                      .withValues(alpha: 0.15)
                                  : const Color(0xFF3B82F6)
                                      .withValues(alpha: 0.15),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(a.status,
                                style: TextStyle(
                                    fontSize: 11,
                                    color: isConfirmed
                                        ? const Color(0xFF16A34A)
                                        : const Color(0xFF1D4ED8),
                                    fontWeight: FontWeight.w500)),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Wrap(
                        spacing: 8,
                        runSpacing: 2,
                        children: [
                          Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.ac_unit_rounded,
                                    size: 14, color: mutedColor),
                                const SizedBox(width: 4),
                                Text(a.type,
                                    style: TextStyle(
                                        fontSize: 12,
                                        color: mutedColor)),
                              ]),
                          Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.access_time_rounded,
                                    size: 14, color: mutedColor),
                                const SizedBox(width: 4),
                                Text('$dateLabel, ${a.time}',
                                    style: TextStyle(
                                        fontSize: 12,
                                        color: mutedColor)),
                              ]),
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text(a.address,
                          style: TextStyle(
                              fontSize: 11, color: mutedColor)),
                    ],
                  ),
                ),
              );
            }),
        ],
      ),
    );
  }
}
