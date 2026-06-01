import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../models/models.dart';
import '../providers/app_state.dart';
import '../theme/app_theme.dart';

class RemindersScreen extends StatefulWidget {
  const RemindersScreen({super.key});

  @override
  State<RemindersScreen> createState() => _RemindersScreenState();
}

class _RemindersScreenState extends State<RemindersScreen> {
  String _selectedStatus = 'all';

  List<Reminder> _filtered(List<Reminder> all) {
    if (_selectedStatus == 'all') return all;
    return all.where((r) => r.status == _selectedStatus).toList();
  }

  ({Color bg, Color text, Color dot, String label, IconData icon})
      _statusConfig(String s) {
    switch (s) {
      case 'pending':
        return (
          bg: const Color(0xFFFEF9C3),
          text: const Color(0xFFB45309),
          dot: const Color(0xFFF59E0B),
          label: 'Pending',
          icon: Icons.access_time_rounded,
        );
      case 'sent':
        return (
          bg: const Color(0xFFDBEAFE),
          text: const Color(0xFF1D4ED8),
          dot: const Color(0xFF3B82F6),
          label: 'Sent',
          icon: Icons.send_rounded,
        );
      case 'confirmed':
        return (
          bg: const Color(0xFFDCFCE7),
          text: const Color(0xFF15803D),
          dot: const Color(0xFF22C55E),
          label: 'Confirmed',
          icon: Icons.check_circle_outline_rounded,
        );
      case 'cancelled':
        return (
          bg: const Color(0xFFFEE2E2),
          text: const Color(0xFFB91C1C),
          dot: const Color(0xFFEF4444),
          label: 'Cancelled',
          icon: Icons.cancel_outlined,
        );
      default:
        return (
          bg: Colors.grey.shade100,
          text: Colors.grey.shade700,
          dot: Colors.grey,
          label: 'Unknown',
          icon: Icons.notifications_outlined,
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final reminders = state.reminders;
    final loading = !state.remindersLoaded;
    final filtered = _filtered(reminders);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor =
        isDark ? AppTheme.textPrimaryDark : AppTheme.textPrimaryLight;
    final cardColor = isDark ? AppTheme.cardDark : AppTheme.cardLight;
    final borderColor = isDark ? AppTheme.borderDark : AppTheme.borderLight;
    final muted = AppTheme.textSecondary;

    final counts = {
      'all': reminders.length,
      'pending': reminders.where((r) => r.status == 'pending').length,
      'sent': reminders.where((r) => r.status == 'sent').length,
      'confirmed': reminders.where((r) => r.status == 'confirmed').length,
      'cancelled': reminders.where((r) => r.status == 'cancelled').length,
    };

    final statCards = [
      ('all', 'All', [const Color(0xFF0EA5E9), const Color(0xFF06B6D4)]),
      ('pending', 'Pending',
          [const Color(0xFFF59E0B), const Color(0xFFF97316)]),
      ('sent', 'Sent', [const Color(0xFF3B82F6), const Color(0xFF8B5CF6)]),
      ('confirmed', 'Confirmed',
          [const Color(0xFF10B981), const Color(0xFF06B6D4)]),
      ('cancelled', 'Cancelled',
          [const Color(0xFFEF4444), const Color(0xFFF97316)]),
    ];

    final pendingCount =
        reminders.where((r) => r.status == 'pending').length;

    return Scaffold(
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Flexible(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Service Reminders',
                            style: TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.bold,
                                color: textColor),
                            overflow: TextOverflow.ellipsis),
                        Text('Automatic 6-month maintenance reminders',
                            style: TextStyle(color: muted, fontSize: 12),
                            overflow: TextOverflow.ellipsis),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Row(
                    children: [
                      if (pendingCount > 0)
                        OutlinedButton.icon(
                          style: OutlinedButton.styleFrom(
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12)),
                            padding: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 10),
                          ),
                          onPressed: () => _sendAll(context),
                          icon: Icon(Icons.send_rounded,
                              size: 16, color: textColor),
                          label: Text('Send All ($pendingCount)',
                              style: TextStyle(
                                  color: textColor, fontSize: 12)),
                        ),
                      const SizedBox(width: 8),
                      DecoratedBox(
                        decoration: AppTheme.gradientDecoration(radius: 12),
                        child: ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.transparent,
                            shadowColor: Colors.transparent,
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12)),
                            padding: const EdgeInsets.symmetric(
                                horizontal: 12, vertical: 10),
                          ),
                          onPressed: () => _showAddSheet(context),
                          icon: const Icon(Icons.add_rounded,
                              color: Colors.white, size: 16),
                          label: const Text('New',
                              style: TextStyle(
                                  color: Colors.white, fontSize: 12)),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 90,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: statCards.length,
                itemBuilder: (context, i) {
                  final s = statCards[i];
                  final isActive = _selectedStatus == s.$1;
                  return Padding(
                    padding: const EdgeInsets.only(right: 10),
                    child: GestureDetector(
                      onTap: () =>
                          setState(() => _selectedStatus = s.$1),
                      child: Container(
                        width: 100,
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: cardColor,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: isActive
                                ? AppTheme.primary
                                : borderColor,
                            width: isActive ? 1.5 : 1,
                          ),
                          boxShadow: isActive
                              ? [
                                  BoxShadow(
                                    color: AppTheme.primary
                                        .withValues(alpha: 0.15),
                                    blurRadius: 8,
                                    offset: const Offset(0, 3),
                                  )
                                ]
                              : null,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(s.$2,
                                style: TextStyle(
                                    color: muted, fontSize: 11)),
                            const SizedBox(height: 4),
                            Text('${counts[s.$1]}',
                                style: TextStyle(
                                    color: textColor,
                                    fontSize: 22,
                                    fontWeight: FontWeight.bold)),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 12),
            Expanded(
              child: loading
                  ? const Center(child: CircularProgressIndicator())
                  : filtered.isEmpty
                  ? Center(
                      child: Text('No reminders found',
                          style: TextStyle(color: muted)))
                  : ListView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      itemCount: filtered.length,
                      itemBuilder: (context, i) {
                        final r = filtered[i];
                        final cfg = _statusConfig(r.status);
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: _ReminderCard(
                            reminder: r,
                            config: cfg,
                            cardColor: cardColor,
                            borderColor: borderColor,
                            textColor: textColor,
                            muted: muted,
                            onSendTap: () =>
                                _showWhatsApp(context, r),
                            onDelete: () =>
                                _deleteConfirm(context, r),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _sendAll(BuildContext context) async {
    final state = context.read<AppState>();
    final pending =
        state.reminders.where((r) => r.status == 'pending').toList();
    if (pending.isEmpty) return;

    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Send All Reminders'),
        content: Text(
            'Send WhatsApp reminders to ${pending.length} pending customer(s)?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancel')),
          TextButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Send All')),
        ],
      ),
    );

    if (confirm == true && context.mounted) {
      await state.sendAllPendingReminders();
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content: Text(
                  'Reminders marked as sent for ${pending.length} customer(s)'),
              behavior: SnackBarBehavior.floating),
        );
      }
    }
  }

  void _deleteConfirm(BuildContext context, Reminder r) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Reminder'),
        content: Text('Delete reminder for ${r.customer}?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancel')),
          TextButton(
            onPressed: () async {
              Navigator.pop(ctx);
              await context.read<AppState>().deleteReminder(r.id);
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                      content: Text('Reminder deleted'),
                      behavior: SnackBarBehavior.floating),
                );
              }
            },
            child: const Text('Delete',
                style: TextStyle(color: Color(0xFFEF4444))),
          ),
        ],
      ),
    );
  }

  void _showWhatsApp(BuildContext context, Reminder r) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardBg = isDark ? AppTheme.cardDark : AppTheme.cardLight;
    final textColor =
        isDark ? AppTheme.textPrimaryDark : AppTheme.textPrimaryLight;
    final state = context.read<AppState>();
    final screenH = MediaQuery.of(context).size.height;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => Container(
        // Cap at 85% screen height — always fits, always shows buttons
        constraints: BoxConstraints(maxHeight: screenH * 0.85),
        decoration: BoxDecoration(
          color: cardBg,
          borderRadius:
              const BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // ── Gradient header ──────────────────────────────────────
            Container(
              padding: const EdgeInsets.fromLTRB(20, 20, 12, 20),
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [AppTheme.primary, AppTheme.primaryDark],
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                ),
                borderRadius:
                    BorderRadius.vertical(top: Radius.circular(24)),
              ),
              child: Row(
                children: [
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('WhatsApp Message Preview',
                            style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w600,
                                fontSize: 18)),
                        SizedBox(height: 4),
                        Text('Review before sending',
                            style: TextStyle(
                                color: Colors.white70, fontSize: 13)),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close_rounded,
                        color: Colors.white70),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
            ),

            // ── Scrollable message content ───────────────────────────
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('To',
                        style: TextStyle(
                            fontSize: 12, color: AppTheme.textSecondary)),
                    const SizedBox(height: 4),
                    Text('${r.customer} (${r.phone})',
                        style: TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 15,
                            color: textColor)),
                    const SizedBox(height: 20),
                    Text('Message',
                        style: TextStyle(
                            fontSize: 12, color: AppTheme.textSecondary)),
                    const SizedBox(height: 10),
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: isDark
                            ? const Color(0xFF14532D).withValues(alpha: 0.3)
                            : const Color(0xFFF0FDF4),
                        borderRadius: const BorderRadius.only(
                          topRight: Radius.circular(16),
                          bottomLeft: Radius.circular(16),
                          bottomRight: Radius.circular(16),
                        ),
                        border: Border.all(
                          color: isDark
                              ? const Color(0xFF166534).withValues(alpha: 0.5)
                              : const Color(0xFFBBF7D0),
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(r.message,
                              style: TextStyle(
                                  color: textColor, height: 1.5)),
                          const SizedBox(height: 10),
                          Text('- CoolCare AC Services',
                              style: TextStyle(
                                  fontSize: 12,
                                  color: AppTheme.textSecondary,
                                  fontStyle: FontStyle.italic)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // ── Buttons — always visible at the bottom ───────────────
            SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
                child: Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        style: OutlinedButton.styleFrom(
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14)),
                          padding:
                              const EdgeInsets.symmetric(vertical: 14),
                        ),
                        onPressed: () => Navigator.pop(context),
                        child: Text('Cancel',
                            style: TextStyle(color: textColor)),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: DecoratedBox(
                        decoration:
                            AppTheme.gradientDecoration(radius: 14),
                        child: ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.transparent,
                            shadowColor: Colors.transparent,
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14)),
                            padding: const EdgeInsets.symmetric(
                                vertical: 14),
                          ),
                          onPressed: () async {
                            // Normalise phone: strip non-digits, prepend 91 if 10 digits
                            final digits = r.phone.replaceAll(RegExp(r'\D'), '');
                            final phone = digits.length == 10 ? '91$digits' : digits;
                            final encodedMsg = Uri.encodeComponent(r.message);
                            final waUrl = Uri.parse('https://wa.me/$phone?text=$encodedMsg');
                            if (await canLaunchUrl(waUrl)) {
                              await launchUrl(waUrl,
                                  mode: LaunchMode.externalApplication);
                              await state.updateReminder(
                                  r.id, {'status': 'sent'});
                              if (context.mounted) Navigator.pop(context);
                            } else {
                              // Fallback: copy message
                              Clipboard.setData(ClipboardData(text: r.message));
                              if (context.mounted) {
                                Navigator.pop(context);
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                      content: Text(
                                          'Could not open WhatsApp — message copied to clipboard'),
                                      behavior: SnackBarBehavior.floating),
                                );
                              }
                            }
                          },
                          icon: const Icon(Icons.send_rounded,
                              color: Colors.white, size: 18),
                          label: const Text('Send Now',
                              style: TextStyle(color: Colors.white)),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showAddSheet(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => const _AddReminderSheet(),
    );
  }
}

// ─── Add Reminder Sheet ───────────────────────────────────────────────────────

class _AddReminderSheet extends StatefulWidget {
  const _AddReminderSheet();

  @override
  State<_AddReminderSheet> createState() => _AddReminderSheetState();
}

class _AddReminderSheetState extends State<_AddReminderSheet> {
  final _customerCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _dueDateCtrl = TextEditingController();
  final _lastServiceCtrl = TextEditingController();
  final _messageCtrl = TextEditingController();
  bool _loading = false;
  String? _errorMsg;

  @override
  void initState() {
    super.initState();
    _messageCtrl.text =
        'Hi {name}, your AC is due for maintenance. Please confirm your appointment. - CoolCare AC Services';
    _customerCtrl.addListener(_updateMessage);
  }

  void _updateMessage() {
    final name = _customerCtrl.text.trim();
    if (name.isNotEmpty) {
      _messageCtrl.text =
          'Hi $name, your AC is due for maintenance. Please confirm your appointment. - CoolCare AC Services';
    }
  }

  @override
  void dispose() {
    _customerCtrl.removeListener(_updateMessage);
    _customerCtrl.dispose();
    _phoneCtrl.dispose();
    _dueDateCtrl.dispose();
    _lastServiceCtrl.dispose();
    _messageCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickDate(TextEditingController ctrl, bool future) async {
    FocusScope.of(context).unfocus();
    final now = DateUtils.dateOnly(DateTime.now());
    final firstDate = DateTime(2000, 1, 1);
    final lastDate = DateTime(2100, 12, 31);
    final initial = DateTime.tryParse(ctrl.text);
    var initialDate = initial != null ? DateUtils.dateOnly(initial) : now;
    if (initialDate.isBefore(firstDate)) initialDate = firstDate;
    if (initialDate.isAfter(lastDate)) initialDate = lastDate;

    final picked = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: firstDate,
      lastDate: lastDate,
      useRootNavigator: true,
    );
    if (picked != null && mounted) {
      ctrl.text = DateFormat('yyyy-MM-dd').format(picked);
    }
  }

  Future<void> _save() async {
    if (_customerCtrl.text.trim().isEmpty) {
      setState(() => _errorMsg = 'Customer name is required');
      return;
    }
    setState(() { _loading = true; _errorMsg = null; });
    try {
      await context.read<AppState>().addReminder({
        'customer': _customerCtrl.text.trim(),
        'phone': _phoneCtrl.text.trim(),
        'dueDate': _dueDateCtrl.text.trim(),
        'lastService': _lastServiceCtrl.text.trim(),
        'status': 'pending',
        'message': _messageCtrl.text.trim(),
      }).timeout(const Duration(seconds: 15));
      if (mounted) Navigator.pop(context);
    } catch (e) {
      if (mounted) {
        setState(() {
          _errorMsg = e.toString().contains('TimeoutException')
              ? 'Connection timed out. Check your internet and try again.'
              : 'Save failed: $e';
          _loading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardBg = isDark ? AppTheme.cardDark : AppTheme.cardLight;
    final textColor =
        isDark ? AppTheme.textPrimaryDark : AppTheme.textPrimaryLight;
    final borderColor = isDark ? AppTheme.borderDark : AppTheme.borderLight;

    return Dialog(
      backgroundColor: cardBg,
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 8, 0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('New Reminder',
                      style: TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 18,
                          color: textColor)),
                  IconButton(
                    icon: const Icon(Icons.close_rounded),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
            ),
            Divider(color: borderColor, height: 1),
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _field('Customer Name', 'Enter customer name',
                        _customerCtrl),
                    const SizedBox(height: 14),
                    _field('Phone Number', 'Enter phone number', _phoneCtrl,
                        type: TextInputType.phone),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        Expanded(
                          child: _datePicker(
                              'Due Date', _dueDateCtrl, true),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _datePicker(
                              'Last Service Date', _lastServiceCtrl, false),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    _label('Message'),
                    const SizedBox(height: 6),
                    TextField(
                      controller: _messageCtrl,
                      maxLines: 4,
                      decoration: const InputDecoration(
                          hintText: 'Enter reminder message'),
                    ),
                    if (_errorMsg != null) ...[
                      const SizedBox(height: 14),
                      _ErrorBanner(message: _errorMsg!),
                    ],
                    const SizedBox(height: 20),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            style: OutlinedButton.styleFrom(
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12)),
                              padding:
                                  const EdgeInsets.symmetric(vertical: 14),
                            ),
                            onPressed: () => Navigator.pop(context),
                            child: Text('Cancel',
                                style: TextStyle(color: textColor)),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: DecoratedBox(
                            decoration:
                                AppTheme.gradientDecoration(radius: 12),
                            child: ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.transparent,
                                shadowColor: Colors.transparent,
                                shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12)),
                                padding: const EdgeInsets.symmetric(
                                    vertical: 14),
                              ),
                              onPressed: _loading ? null : _save,
                              child: _loading
                                  ? const SizedBox(
                                      width: 20,
                                      height: 20,
                                      child: CircularProgressIndicator(
                                          color: Colors.white,
                                          strokeWidth: 2))
                                  : const Text('Add Reminder',
                                      style: TextStyle(color: Colors.white)),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _label(String text) => Text(text,
      style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500));

  Widget _field(String label, String hint, TextEditingController ctrl,
      {TextInputType type = TextInputType.text}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _label(label),
        const SizedBox(height: 6),
        TextField(
          controller: ctrl,
          keyboardType: type,
          decoration: InputDecoration(hintText: hint),
        ),
      ],
    );
  }

  Widget _datePicker(
      String label, TextEditingController ctrl, bool future) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _label(label),
        const SizedBox(height: 6),
        InkWell(
          onTap: () => _pickDate(ctrl, future),
          borderRadius: BorderRadius.circular(12),
          child: IgnorePointer(
            child: TextField(
              controller: ctrl,
              readOnly: true,
              decoration: const InputDecoration(
                hintText: 'Tap to pick date',
                prefixIcon:
                    Icon(Icons.calendar_month_rounded, size: 20),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

// ─── Reminder Card ────────────────────────────────────────────────────────────

class _ReminderCard extends StatelessWidget {
  final Reminder reminder;
  final ({Color bg, Color text, Color dot, String label, IconData icon}) config;
  final Color cardColor;
  final Color borderColor;
  final Color textColor;
  final Color muted;
  final VoidCallback? onSendTap;
  final VoidCallback? onDelete;

  const _ReminderCard({
    required this.reminder,
    required this.config,
    required this.cardColor,
    required this.borderColor,
    required this.textColor,
    required this.muted,
    this.onSendTap,
    this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: borderColor),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: config.bg,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(config.icon, color: config.text, size: 22),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(reminder.customer,
                              style: TextStyle(
                                  fontWeight: FontWeight.w600,
                                  fontSize: 15,
                                  color: textColor),
                              overflow: TextOverflow.ellipsis),
                          Text(reminder.phone,
                              style:
                                  TextStyle(fontSize: 12, color: muted)),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: config.bg,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(config.label,
                          style: TextStyle(
                              color: config.text,
                              fontSize: 11,
                              fontWeight: FontWeight.w500)),
                    ),
                    if (onDelete != null)
                      GestureDetector(
                        onTap: onDelete,
                        child: const Padding(
                          padding: EdgeInsets.only(left: 4),
                          child: Icon(Icons.close_rounded,
                              size: 16, color: Color(0xFFEF4444)),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 10,
                  runSpacing: 2,
                  children: [
                    Row(mainAxisSize: MainAxisSize.min, children: [
                      Icon(Icons.calendar_today_outlined,
                          size: 13, color: muted),
                      const SizedBox(width: 4),
                      Text(
                          'Due: ${_fmt(reminder.dueDate)}',
                          style: TextStyle(fontSize: 12, color: muted)),
                    ]),
                    if (reminder.lastService.isNotEmpty)
                      Row(mainAxisSize: MainAxisSize.min, children: [
                        Icon(Icons.access_time_rounded,
                            size: 13, color: muted),
                        const SizedBox(width: 4),
                        Text('Last: ${_fmt(reminder.lastService)}',
                            style:
                                TextStyle(fontSize: 12, color: muted)),
                      ]),
                  ],
                ),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Theme.of(context).brightness == Brightness.dark
                        ? Colors.white.withValues(alpha: 0.05)
                        : Colors.black.withValues(alpha: 0.03),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(Icons.message_outlined,
                          size: 14, color: muted),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(reminder.message,
                            style: TextStyle(
                                fontSize: 12, color: textColor)),
                      ),
                    ],
                  ),
                ),
                if (reminder.status == 'pending' && onSendTap != null) ...[
                  const SizedBox(height: 10),
                  SizedBox(
                    width: double.infinity,
                    child: DecoratedBox(
                      decoration: AppTheme.gradientDecoration(radius: 10),
                      child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.transparent,
                          shadowColor: Colors.transparent,
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10)),
                          padding:
                              const EdgeInsets.symmetric(vertical: 10),
                        ),
                        onPressed: onSendTap,
                        icon: const Icon(Icons.send_rounded,
                            color: Colors.white, size: 16),
                        label: const Text('Send on WhatsApp',
                            style: TextStyle(
                                color: Colors.white, fontSize: 13)),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _fmt(String date) {
    if (date.isEmpty) return 'N/A';
    try {
      return DateFormat('d MMM yyyy').format(DateTime.parse(date));
    } catch (_) {
      return date;
    }
  }
}

// ─── Shared inline error banner ───────────────────────────────────────────────

class _ErrorBanner extends StatelessWidget {
  final String message;
  const _ErrorBanner({required this.message});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: const Color(0xFFFEE2E2),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFFFCA5A5)),
      ),
      child: Row(
        children: [
          const Icon(Icons.error_outline_rounded,
              color: Color(0xFFDC2626), size: 18),
          const SizedBox(width: 8),
          Expanded(
            child: Text(message,
                style: const TextStyle(
                    color: Color(0xFFDC2626),
                    fontSize: 13,
                    fontWeight: FontWeight.w500)),
          ),
        ],
      ),
    );
  }
}
