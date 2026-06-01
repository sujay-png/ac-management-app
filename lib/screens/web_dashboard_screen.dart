import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../providers/app_state.dart';
import '../theme/app_theme.dart';
import '../utils/download_util.dart';

class WebDashboardScreen extends StatefulWidget {
  const WebDashboardScreen({super.key});

  @override
  State<WebDashboardScreen> createState() => _WebDashboardScreenState();
}

class _WebDashboardScreenState extends State<WebDashboardScreen> {
  void _exportReport(BuildContext context) {
    final state = context.read<AppState>();
    final now = DateTime.now();
    final buf = StringBuffer();

    buf.writeln('CoolCare AC Service Management - Business Report');
    buf.writeln('Generated: ${DateFormat('dd MMM yyyy HH:mm').format(now)}');
    buf.writeln('');

    buf.writeln('SUMMARY');
    buf.writeln('Metric,Value');
    buf.writeln('Total Customers,${state.customers.length}');
    buf.writeln('Total Appointments,${state.appointments.length}');
    buf.writeln('Total Invoices,${state.invoices.length}');
    final paidRevenue = state.invoices
        .where((i) => i.status == 'paid')
        .fold(0.0, (s, i) => s + i.total);
    buf.writeln(
        'Paid Revenue,${NumberFormat('#,##0').format(paidRevenue.toInt())}');
    final pendingReminders =
        state.reminders.where((r) => r.status == 'pending').length;
    buf.writeln('Pending Reminders,$pendingReminders');
    buf.writeln('');

    buf.writeln('CUSTOMERS');
    buf.writeln('Name,Phone,Address,AC Brand,AC Type,Last Service,Status');
    for (final c in state.customers) {
      buf.writeln(
          '"${c.name}","${c.phone}","${c.address}","${c.acBrand}","${c.acType}","${c.lastService}","${c.status}"');
    }
    buf.writeln('');

    buf.writeln('APPOINTMENTS');
    buf.writeln('Customer,Type,Date,Time,Address,Status');
    for (final a in state.appointments) {
      buf.writeln(
          '"${a.customer}","${a.type}","${a.date}","${a.time}","${a.address}","${a.status}"');
    }
    buf.writeln('');

    buf.writeln('INVOICES');
    buf.writeln('Invoice No,Customer,Date,Service,Amount,GST,Total,Status');
    for (final inv in state.invoices) {
      buf.writeln(
          '"${inv.invoiceNumber}","${inv.customer}","${inv.date}","${inv.service}","${inv.amount}","${inv.gst}","${inv.total}","${inv.status}"');
    }
    buf.writeln('');

    buf.writeln('REMINDERS');
    buf.writeln('Customer,Phone,Due Date,Last Service,Status');
    for (final r in state.reminders) {
      buf.writeln(
          '"${r.customer}","${r.phone}","${r.dueDate}","${r.lastService}","${r.status}"');
    }

    final filename =
        'coolcare_report_${DateFormat('yyyyMMdd_HHmm').format(now)}.csv';
    downloadCsv(filename, buf.toString());

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Report exported: $filename'),
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 3),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardColor = isDark ? AppTheme.cardDark : AppTheme.cardLight;
    final borderColor = isDark ? AppTheme.borderDark : AppTheme.borderLight;
    final textColor =
        isDark ? AppTheme.textPrimaryDark : AppTheme.textPrimaryLight;
    final muted = AppTheme.textSecondary;

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Admin Dashboard',
                          style: TextStyle(
                              fontSize: 28,
                              fontWeight: FontWeight.bold,
                              color: textColor)),
                      const SizedBox(height: 4),
                      Text('Live Firebase overview of your AC business',
                          style: TextStyle(color: muted, fontSize: 13)),
                    ],
                  ),
                  DecoratedBox(
                    decoration: AppTheme.gradientDecoration(radius: 10),
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.transparent,
                        shadowColor: Colors.transparent,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10)),
                      ),
                      onPressed: () => _exportReport(context),
                      icon: const Icon(Icons.download_outlined,
                          color: Colors.white, size: 16),
                      label: const Text('Export Report',
                          style: TextStyle(color: Colors.white)),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              _AdminStatsGrid(cardColor: cardColor, borderColor: borderColor),
              const SizedBox(height: 24),
              LayoutBuilder(
                builder: (context, constraints) {
                  if (constraints.maxWidth >= 700) {
                    return Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                            child: _TopServiceTypesCard(
                                cardColor: cardColor,
                                borderColor: borderColor)),
                        const SizedBox(width: 16),
                        Expanded(
                            child: _RecentActivityCard(
                                cardColor: cardColor,
                                borderColor: borderColor)),
                      ],
                    );
                  }
                  return Column(
                    children: [
                      _TopServiceTypesCard(
                          cardColor: cardColor, borderColor: borderColor),
                      const SizedBox(height: 16),
                      _RecentActivityCard(
                          cardColor: cardColor, borderColor: borderColor),
                    ],
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AdminStatsGrid extends StatelessWidget {
  final Color cardColor;
  final Color borderColor;

  const _AdminStatsGrid(
      {required this.cardColor, required this.borderColor});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor =
        isDark ? AppTheme.textPrimaryDark : AppTheme.textPrimaryLight;
    final paidRevenue = state.invoices
        .where((i) => i.status == 'paid')
        .fold(0.0, (s, i) => s + i.total);
    final pendingReminders =
        state.reminders.where((r) => r.status == 'pending').length;

    final stats = [
      (
        title: 'Paid Revenue',
        value: 'Rs ${NumberFormat('#,##0').format(paidRevenue.toInt())}',
        subtitle: 'From paid invoices',
        icon: Icons.currency_rupee_rounded,
        colors: [const Color(0xFF0EA5E9), const Color(0xFF06B6D4)],
      ),
      (
        title: 'Total Customers',
        value: state.customers.length.toString(),
        subtitle: 'Live from Firestore',
        icon: Icons.people_rounded,
        colors: [const Color(0xFF3B82F6), const Color(0xFF8B5CF6)],
      ),
      (
        title: 'Services Done',
        value: state.appointments.length.toString(),
        subtitle: 'All appointments',
        icon: Icons.ac_unit_rounded,
        colors: [const Color(0xFF06B6D4), const Color(0xFF0EA5E9)],
      ),
      (
        title: 'Pending Reminders',
        value: pendingReminders.toString(),
        subtitle: 'Need follow-up',
        icon: Icons.notifications_active_rounded,
        colors: [const Color(0xFF8B5CF6), const Color(0xFFEC4899)],
      ),
    ];

    Widget card(dynamic s) => Expanded(
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: cardColor,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: borderColor),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: s.colors,
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(s.icon, color: Colors.white, size: 24),
                ),
                const SizedBox(height: 12),
                Text(s.title,
                    style: const TextStyle(
                        color: AppTheme.textSecondary, fontSize: 12)),
                const SizedBox(height: 4),
                Text(s.value,
                    style: TextStyle(
                        color: textColor,
                        fontSize: 24,
                        fontWeight: FontWeight.bold)),
                const SizedBox(height: 2),
                Text(s.subtitle,
                    style: const TextStyle(
                        color: AppTheme.textSecondary, fontSize: 11)),
              ],
            ),
          ),
        );

    return LayoutBuilder(builder: (context, constraints) {
      if (constraints.maxWidth >= 600) {
        return IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (int i = 0; i < stats.length; i++) ...[
                if (i > 0) const SizedBox(width: 12),
                card(stats[i]),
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
                card(stats[0]),
                const SizedBox(width: 12),
                card(stats[1]),
              ],
            ),
          ),
          const SizedBox(height: 12),
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                card(stats[2]),
                const SizedBox(width: 12),
                card(stats[3]),
              ],
            ),
          ),
        ],
      );
    });
  }
}

class _TopServiceTypesCard extends StatelessWidget {
  final Color cardColor;
  final Color borderColor;

  const _TopServiceTypesCard(
      {required this.cardColor, required this.borderColor});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor =
        isDark ? AppTheme.textPrimaryDark : AppTheme.textPrimaryLight;
    final muted = AppTheme.textSecondary;
    final secBg =
        isDark ? Colors.white.withValues(alpha: 0.05) : Colors.black.withValues(alpha: 0.03);

    final byType = <String, int>{};
    for (final a in state.appointments) {
      byType[a.type] = (byType[a.type] ?? 0) + 1;
    }
    final topTypes = byType.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Top Service Types',
              style: TextStyle(
                  fontWeight: FontWeight.w600, fontSize: 16, color: textColor)),
          Text('Most booked services (live)',
              style: TextStyle(color: muted, fontSize: 12)),
          const SizedBox(height: 16),
          if (topTypes.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 16),
              child: Text('No service data yet',
                  style: TextStyle(color: muted, fontSize: 12)),
            )
          else
            ...topTypes.take(5).map((e) {
              final initials = e.key
                  .split(' ')
                  .where((w) => w.isNotEmpty)
                  .map((w) => w[0].toUpperCase())
                  .join();
              return Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: secBg,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 44,
                        height: 44,
                        decoration: AppTheme.gradientDecoration(radius: 22),
                        child: Center(
                          child: Text(initials,
                              style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w600)),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(e.key,
                            style: TextStyle(
                                fontWeight: FontWeight.w600, color: textColor)),
                      ),
                      Text('${e.value}',
                          style: TextStyle(
                              fontSize: 12,
                              color: muted,
                              fontWeight: FontWeight.w600)),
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

class _RecentActivityCard extends StatelessWidget {
  final Color cardColor;
  final Color borderColor;

  const _RecentActivityCard(
      {required this.cardColor, required this.borderColor});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor =
        isDark ? AppTheme.textPrimaryDark : AppTheme.textPrimaryLight;
    final muted = AppTheme.textSecondary;
    final secBg =
        isDark ? Colors.white.withValues(alpha: 0.05) : Colors.black.withValues(alpha: 0.03);

    final recent = state.appointments.toList()
      ..sort((a, b) {
        final ad = DateTime.tryParse(a.date) ?? DateTime(1970);
        final bd = DateTime.tryParse(b.date) ?? DateTime(1970);
        final byDate = bd.compareTo(ad);
        if (byDate != 0) return byDate;
        return b.time.compareTo(a.time);
      });

    return Container(
      padding: const EdgeInsets.all(20),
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
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Recent Activity',
                      style: TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 16,
                          color: textColor)),
                  Text('Latest appointments from Firebase',
                      style: TextStyle(color: muted, fontSize: 12)),
                ],
              ),
              TextButton(
                onPressed: () =>
                    context.read<AppState>().setTab(MainTab.appointments),
                child: const Text('View All',
                    style: TextStyle(
                        color: AppTheme.primary, fontWeight: FontWeight.w500)),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (recent.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 16),
              child: Text('No recent activity',
                  style: TextStyle(color: muted, fontSize: 12)),
            )
          else
            ...recent.take(6).map((a) {
              Color statusBg;
              Color statusText;
              String statusLabel;
              switch (a.status) {
                case 'completed':
                  statusBg = const Color(0xFFDCFCE7);
                  statusText = const Color(0xFF15803D);
                  statusLabel = 'Completed';
                  break;
                case 'in-progress':
                  statusBg = const Color(0xFFFEF9C3);
                  statusText = const Color(0xFFB45309);
                  statusLabel = 'In Progress';
                  break;
                default:
                  statusBg = const Color(0xFFDBEAFE);
                  statusText = const Color(0xFF1D4ED8);
                  statusLabel = 'Scheduled';
              }

              final initials = a.customer
                  .split(' ')
                  .where((w) => w.isNotEmpty)
                  .map((w) => w[0].toUpperCase())
                  .join();

              return Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: secBg,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 36,
                        height: 36,
                        decoration: AppTheme.gradientDecoration(radius: 18),
                        child: Center(
                          child: Text(initials,
                              style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w600,
                                  fontSize: 12)),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(a.customer,
                                style: TextStyle(
                                    fontWeight: FontWeight.w500,
                                    fontSize: 13,
                                    color: textColor)),
                            Text('${a.type} - ${a.address}',
                                style: TextStyle(fontSize: 11, color: muted)),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: statusBg,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(statusLabel,
                            style: TextStyle(
                                color: statusText,
                                fontSize: 10,
                                fontWeight: FontWeight.w500)),
                      ),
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
