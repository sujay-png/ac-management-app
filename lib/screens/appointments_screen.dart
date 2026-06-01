import 'package:flutter/material.dart';
import 'package:table_calendar/table_calendar.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../models/models.dart';
import '../providers/app_state.dart';
import '../theme/app_theme.dart';

class AppointmentsScreen extends StatefulWidget {
  const AppointmentsScreen({super.key});

  @override
  State<AppointmentsScreen> createState() => _AppointmentsScreenState();
}

class _AppointmentsScreenState extends State<AppointmentsScreen> {
  DateTime _focusedDay = DateTime.now();
  DateTime? _selectedDay;
  bool _isCalendarView = false;

  List<Appointment> _getForDay(DateTime day, List<Appointment> appointments) {
    final dateStr = DateFormat('yyyy-MM-dd').format(day);
    return appointments.where((a) => a.date == dateStr).toList();
  }

  Map<String, List<Appointment>> _grouped(List<Appointment> appointments) {
    final map = <String, List<Appointment>>{};
    for (final a in appointments) {
      map.putIfAbsent(a.date, () => []).add(a);
    }
    return map;
  }

  Color _statusColor(String s) {
    switch (s) {
      case 'scheduled':
        return const Color(0xFF3B82F6);
      case 'in-progress':
        return const Color(0xFFF59E0B);
      case 'completed':
        return const Color(0xFF22C55E);
      default:
        return Colors.grey;
    }
  }

  Color _statusBg(String s) {
    switch (s) {
      case 'scheduled':
        return const Color(0xFFDBEAFE);
      case 'in-progress':
        return const Color(0xFFFEF9C3);
      case 'completed':
        return const Color(0xFFDCFCE7);
      default:
        return Colors.grey.shade100;
    }
  }

  String _statusLabel(String s) {
    switch (s) {
      case 'scheduled':
        return 'Scheduled';
      case 'in-progress':
        return 'In Progress';
      case 'completed':
        return 'Completed';
      default:
        return s;
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final appointments = state.appointments;
    final loading = !state.appointmentsLoaded;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor =
        isDark ? AppTheme.textPrimaryDark : AppTheme.textPrimaryLight;
    final cardColor = isDark ? AppTheme.cardDark : AppTheme.cardLight;
    final borderColor = isDark ? AppTheme.borderDark : AppTheme.borderLight;
    final mutedColor = AppTheme.textSecondary;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Appointments',
                          style: TextStyle(
                              fontSize: 28,
                              fontWeight: FontWeight.bold,
                              color: textColor)),
                      Text('${appointments.length} total appointments',
                          style:
                              TextStyle(color: mutedColor, fontSize: 14)),
                    ],
                  ),
                  DecoratedBox(
                    decoration: AppTheme.gradientDecoration(radius: 12),
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.transparent,
                        shadowColor: Colors.transparent,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12)),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 14, vertical: 10),
                      ),
                      onPressed: () => _showAddSheet(context),
                      icon: const Icon(Icons.add_rounded,
                          color: Colors.white, size: 18),
                      label: const Text('New',
                          style: TextStyle(color: Colors.white)),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: cardColor,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: borderColor),
                ),
                child: Row(
                  children: [
                    _viewBtn('List View', !_isCalendarView, () {
                      setState(() => _isCalendarView = false);
                    }),
                    _viewBtn('Calendar View', _isCalendarView, () {
                      setState(() => _isCalendarView = true);
                    }),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            Expanded(
              child: loading
                  ? const Center(child: CircularProgressIndicator())
                  : _isCalendarView
                      ? _buildCalendar(appointments, cardColor, borderColor,
                          textColor, mutedColor, isDark)
                      : _buildList(appointments, cardColor, borderColor,
                          textColor, mutedColor),
            ),
          ],
        ),
      ),
    );
  }

  Widget _viewBtn(String label, bool active, VoidCallback onTap) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: active
              ? AppTheme.gradientDecoration(radius: 10)
              : const BoxDecoration(),
          child: Center(
            child: Text(
              label,
              style: TextStyle(
                color: active ? Colors.white : AppTheme.textSecondary,
                fontWeight: FontWeight.w500,
                fontSize: 13,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCalendar(
    List<Appointment> appointments,
    Color cardColor,
    Color borderColor,
    Color textColor,
    Color mutedColor,
    bool isDark,
  ) {
    final selected = _selectedDay;
    final selectedApts =
        selected != null ? _getForDay(selected, appointments) : <Appointment>[];

    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: cardColor,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: borderColor),
            ),
            child: TableCalendar<Appointment>(
              firstDay: DateTime.utc(2020, 1, 1),
              lastDay: DateTime.utc(2030, 12, 31),
              focusedDay: _focusedDay,
              selectedDayPredicate: (d) => isSameDay(_selectedDay, d),
              onDaySelected: (selected, focused) {
                setState(() {
                  _selectedDay = selected;
                  _focusedDay = focused;
                });
              },
              onPageChanged: (f) => setState(() => _focusedDay = f),
              eventLoader: (day) => _getForDay(day, appointments),
              calendarStyle: CalendarStyle(
                todayDecoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [AppTheme.primary, AppTheme.primaryDark],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  shape: BoxShape.circle,
                ),
                selectedDecoration: BoxDecoration(
                  color: AppTheme.primary.withValues(alpha: 0.25),
                  shape: BoxShape.circle,
                ),
                markerDecoration: const BoxDecoration(
                  color: AppTheme.primary,
                  shape: BoxShape.circle,
                ),
                outsideDaysVisible: false,
                defaultTextStyle: TextStyle(color: textColor),
                weekendTextStyle: TextStyle(color: textColor),
                selectedTextStyle: TextStyle(
                    color: isDark ? AppTheme.primary : Colors.black87),
                todayTextStyle: const TextStyle(color: Colors.white),
              ),
              headerStyle: HeaderStyle(
                formatButtonVisible: false,
                titleCentered: true,
                titleTextStyle: TextStyle(
                    color: textColor,
                    fontSize: 16,
                    fontWeight: FontWeight.w600),
                leftChevronIcon:
                    Icon(Icons.chevron_left_rounded, color: textColor),
                rightChevronIcon:
                    Icon(Icons.chevron_right_rounded, color: textColor),
              ),
              daysOfWeekStyle: DaysOfWeekStyle(
                weekdayStyle: TextStyle(
                    color: mutedColor,
                    fontSize: 12,
                    fontWeight: FontWeight.w600),
                weekendStyle: TextStyle(
                    color: mutedColor,
                    fontSize: 12,
                    fontWeight: FontWeight.w600),
              ),
            ),
          ),
          if (selected != null && selectedApts.isNotEmpty) ...[
            const SizedBox(height: 16),
            ...selectedApts.map((a) => Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: _AppointmentCard(
                    appointment: a,
                    cardColor: cardColor,
                    borderColor: borderColor,
                    textColor: textColor,
                    mutedColor: mutedColor,
                    statusColor: _statusColor(a.status),
                    statusBg: _statusBg(a.status),
                    statusLabel: _statusLabel(a.status),
                    onTap: () => _showDetail(context, a),
                  ),
                )),
          ] else if (selected != null) ...[
            const SizedBox(height: 24),
            Text('No appointments on this day',
                style: TextStyle(color: mutedColor)),
          ],
        ],
      ),
    );
  }

  Widget _buildList(
    List<Appointment> appointments,
    Color cardColor,
    Color borderColor,
    Color textColor,
    Color mutedColor,
  ) {
    if (appointments.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.calendar_today_outlined,
                size: 48, color: mutedColor),
            const SizedBox(height: 12),
            Text('No appointments yet',
                style: TextStyle(color: mutedColor, fontSize: 16)),
            const SizedBox(height: 8),
            TextButton.icon(
              onPressed: () => _showAddSheet(context),
              icon: const Icon(Icons.add_rounded, size: 18),
              label: const Text('Add your first appointment'),
            ),
          ],
        ),
      );
    }
    final grouped = _grouped(appointments);
    final sortedDates = grouped.keys.toList()..sort();

    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      itemCount: sortedDates.length,
      itemBuilder: (context, i) {
        final date = sortedDates[i];
        final apts = grouped[date]!;
        final dt = DateTime.tryParse('${date}T00:00:00');
        final label =
            dt != null ? DateFormat('EEEE, MMMM d').format(dt) : date;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Text(label,
                  style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: textColor)),
            ),
            ...apts.map((a) => Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: _AppointmentCard(
                    appointment: a,
                    cardColor: cardColor,
                    borderColor: borderColor,
                    textColor: textColor,
                    mutedColor: mutedColor,
                    statusColor: _statusColor(a.status),
                    statusBg: _statusBg(a.status),
                    statusLabel: _statusLabel(a.status),
                    onTap: () => _showDetail(context, a),
                  ),
                )),
            const SizedBox(height: 8),
          ],
        );
      },
    );
  }

  void _showAddSheet(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => const _AddAppointmentSheet(),
    );
  }

  void _showDetail(BuildContext context, Appointment a) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardBg = isDark ? AppTheme.cardDark : AppTheme.cardLight;
    final textColor =
        isDark ? AppTheme.textPrimaryDark : AppTheme.textPrimaryLight;
    final borderColor = isDark ? AppTheme.borderDark : AppTheme.borderLight;
    final muted = AppTheme.textSecondary;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => DraggableScrollableSheet(
        initialChildSize: 0.55,
        maxChildSize: 0.75,
        minChildSize: 0.4,
        builder: (_, sc) => Container(
          decoration: BoxDecoration(
            color: cardBg,
            borderRadius:
                const BorderRadius.vertical(top: Radius.circular(24)),
          ),
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 8, 0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Appointment Details',
                        style: TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 18,
                            color: textColor)),
                    Row(
                      children: [
                        IconButton(
                          icon: const Icon(Icons.delete_outline, size: 20),
                          color: const Color(0xFFEF4444),
                          onPressed: () => _deleteConfirm(context, a),
                        ),
                        IconButton(
                          icon: const Icon(Icons.close_rounded),
                          onPressed: () => Navigator.pop(context),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              Divider(color: borderColor),
              Expanded(
                child: ListView(
                  controller: sc,
                  padding: const EdgeInsets.all(20),
                  children: [
                    _row('Customer', a.customer, muted, textColor),
                    _row('Service Type', a.type, muted, textColor),
                    Row(
                      children: [
                        Expanded(
                            child: _row('Date',
                                _fmtDate(a.date), muted, textColor)),
                        const SizedBox(width: 16),
                        Expanded(
                            child: _row(
                                'Time', a.time, muted, textColor)),
                      ],
                    ),
                    _row('Address', a.address, muted, textColor),
                    const SizedBox(height: 8),
                    Text('Update Status',
                        style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                            color: muted)),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      children: ['scheduled', 'in-progress', 'completed']
                          .map((s) {
                        final isActive = a.status == s;
                        return ChoiceChip(
                          label: Text(_statusLabel(s)),
                          selected: isActive,
                          selectedColor:
                              _statusColor(s).withValues(alpha: 0.2),
                          labelStyle: TextStyle(
                              color: isActive
                                  ? _statusColor(s)
                                  : muted,
                              fontWeight: FontWeight.w500),
                          onSelected: (_) async {
                            await context
                                .read<AppState>()
                                .updateAppointment(
                                    a.id, {'status': s});
                            if (context.mounted) Navigator.pop(context);
                          },
                        );
                      }).toList(),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _deleteConfirm(BuildContext context, Appointment a) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Appointment'),
        content: Text(
            'Delete appointment for ${a.customer} on ${_fmtDate(a.date)}?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancel')),
          TextButton(
            onPressed: () async {
              Navigator.pop(ctx);
              Navigator.pop(context);
              await context.read<AppState>().deleteAppointment(a.id);
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                      content: Text('Appointment deleted'),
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

  Widget _row(String label, String value, Color muted, Color textColor) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label,
              style: TextStyle(fontSize: 12, color: muted)),
          const SizedBox(height: 2),
          Text(value,
              style: TextStyle(
                  fontWeight: FontWeight.w500, color: textColor)),
        ],
      ),
    );
  }

  String _fmtDate(String d) {
    try {
      return DateFormat('d MMM yyyy').format(DateTime.parse(d));
    } catch (_) {
      return d;
    }
  }
}

// ─── Add Appointment Sheet ────────────────────────────────────────────────────

class _AddAppointmentSheet extends StatefulWidget {
  const _AddAppointmentSheet();

  @override
  State<_AddAppointmentSheet> createState() => _AddAppointmentSheetState();
}

class _AddAppointmentSheetState extends State<_AddAppointmentSheet> {
  // Autocomplete manages its own controller; we capture the ref here.
  TextEditingController? _customerFieldCtrl;
  final _addressCtrl = TextEditingController();
  final _dateCtrl = TextEditingController();
  final _timeCtrl = TextEditingController();
  String _type = 'Maintenance';
  String _status = 'scheduled';
  bool _loading = false;
  String? _errorMsg;

  static const _types = ['Maintenance', 'Installation', 'Repair', 'Gas Refill'];

  @override
  void dispose() {
    _addressCtrl.dispose();
    _dateCtrl.dispose();
    _timeCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    FocusScope.of(context).unfocus();
    final now = DateUtils.dateOnly(DateTime.now());
    final firstDate = DateTime(2000, 1, 1);
    final lastDate = DateTime(2100, 12, 31);
    final initial = DateTime.tryParse(_dateCtrl.text);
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
      _dateCtrl.text = DateFormat('yyyy-MM-dd').format(picked);
    }
  }

  Future<void> _pickTime() async {
    FocusScope.of(context).unfocus();
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
      useRootNavigator: true,
    );
    if (picked != null && mounted) {
      _timeCtrl.text = picked.format(context);
    }
  }

  Future<void> _save() async {
    final customerName = _customerFieldCtrl?.text.trim() ?? '';
    if (customerName.isEmpty || _dateCtrl.text.isEmpty) {
      setState(() => _errorMsg = 'Customer name and date are required');
      return;
    }
    setState(() { _loading = true; _errorMsg = null; });
    try {
      await context.read<AppState>().addAppointment({
        'customer': customerName,
        'type': _type,
        'date': _dateCtrl.text.trim(),
        'time': _timeCtrl.text.trim(),
        'address': _addressCtrl.text.trim(),
        'status': _status,
      });
      if (mounted) Navigator.pop(context);
    } catch (e) {
      if (mounted) {
        setState(() {
          _errorMsg = 'Save failed: $e';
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

    final customers = context.watch<AppState>().customers;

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
                  Text('New Appointment',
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
                  _label('Customer Name'),
                  const SizedBox(height: 6),
                  Autocomplete<Customer>(
                    displayStringForOption: (c) => c.name,
                    optionsBuilder: (textValue) {
                      if (textValue.text.isEmpty) return const [];
                      final q = textValue.text.toLowerCase();
                      return customers.where(
                          (c) => c.name.toLowerCase().contains(q));
                    },
                    fieldViewBuilder: (ctx, ctrl, focusNode, onSubmit) {
                      _customerFieldCtrl = ctrl;
                      return TextField(
                        controller: ctrl,
                        focusNode: focusNode,
                        decoration: const InputDecoration(
                            hintText: 'Enter customer name'),
                      );
                    },
                    optionsViewBuilder: (ctx, onSelect, options) {
                      return Align(
                        alignment: Alignment.topLeft,
                        child: Material(
                          elevation: 4,
                          borderRadius: BorderRadius.circular(12),
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(
                                maxHeight: 200, maxWidth: 360),
                            child: ListView.builder(
                              padding: EdgeInsets.zero,
                              shrinkWrap: true,
                              itemCount: options.length,
                              itemBuilder: (_, i) {
                                final c = options.elementAt(i);
                                return ListTile(
                                  dense: true,
                                  leading: CircleAvatar(
                                    radius: 16,
                                    backgroundColor:
                                        AppTheme.primary.withValues(alpha: 0.15),
                                    child: Text(c.initials,
                                        style: TextStyle(
                                            fontSize: 11,
                                            color: AppTheme.primary,
                                            fontWeight: FontWeight.w600)),
                                  ),
                                  title: Text(c.name,
                                      style: const TextStyle(fontSize: 13)),
                                  subtitle: c.phone.isNotEmpty
                                      ? Text(c.phone,
                                          style: const TextStyle(fontSize: 11))
                                      : null,
                                  onTap: () {
                                    onSelect(c);
                                    if (_addressCtrl.text.isEmpty &&
                                        c.address.isNotEmpty) {
                                      _addressCtrl.text = c.address;
                                    }
                                  },
                                );
                              },
                            ),
                          ),
                        ),
                      );
                    },
                    onSelected: (c) {
                      if (_addressCtrl.text.isEmpty && c.address.isNotEmpty) {
                        setState(() => _addressCtrl.text = c.address);
                      }
                    },
                  ),
                  const SizedBox(height: 16),
                  _label('Service Type'),
                  const SizedBox(height: 6),
                  DropdownButtonFormField<String>(
                    initialValue: _type,
                    decoration: const InputDecoration(),
                    items: _types
                        .map((t) => DropdownMenuItem(
                            value: t,
                            child: Text(t,
                                style: const TextStyle(fontSize: 13))))
                        .toList(),
                    onChanged: (v) =>
                        setState(() => _type = v ?? _type),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _label('Date'),
                            const SizedBox(height: 6),
                            _pickerField(
                              controller: _dateCtrl,
                              onTap: _pickDate,
                              decoration: const InputDecoration(
                                hintText: 'Tap to pick date',
                                prefixIcon: Icon(
                                    Icons.calendar_month_rounded,
                                    size: 20),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _label('Time'),
                            const SizedBox(height: 6),
                            _pickerField(
                              controller: _timeCtrl,
                              onTap: _pickTime,
                              decoration: const InputDecoration(
                                hintText: 'Tap to pick time',
                                prefixIcon: Icon(
                                    Icons.access_time_rounded,
                                    size: 20),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  _field('Address', 'Enter address', _addressCtrl,
                      lines: 2),
                  const SizedBox(height: 16),
                  _label('Status'),
                  const SizedBox(height: 6),
                  DropdownButtonFormField<String>(
                    initialValue: _status,
                    decoration: const InputDecoration(),
                    items: const [
                      DropdownMenuItem(
                          value: 'scheduled',
                          child: Text('Scheduled',
                              style: TextStyle(fontSize: 13))),
                      DropdownMenuItem(
                          value: 'in-progress',
                          child: Text('In Progress',
                              style: TextStyle(fontSize: 13))),
                      DropdownMenuItem(
                          value: 'completed',
                          child: Text('Completed',
                              style: TextStyle(fontSize: 13))),
                    ],
                    onChanged: (v) =>
                        setState(() => _status = v ?? _status),
                  ),
                  if (_errorMsg != null) ...[
                    const SizedBox(height: 16),
                    _ErrorBanner(message: _errorMsg!),
                  ],
                  const SizedBox(height: 16),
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
                                  borderRadius:
                                      BorderRadius.circular(12)),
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
                                : const Text('Save Appointment',
                                    style:
                                        TextStyle(color: Colors.white)),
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
      {int lines = 1}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _label(label),
        const SizedBox(height: 6),
        TextField(
          controller: ctrl,
          maxLines: lines,
          decoration: InputDecoration(hintText: hint),
        ),
      ],
    );
  }

  Widget _pickerField({
    required TextEditingController controller,
    required VoidCallback onTap,
    required InputDecoration decoration,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: IgnorePointer(
        child: TextField(
          controller: controller,
          readOnly: true,
          decoration: decoration,
        ),
      ),
    );
  }
}

// ─── Appointment Card ─────────────────────────────────────────────────────────

class _AppointmentCard extends StatelessWidget {
  final Appointment appointment;
  final Color cardColor;
  final Color borderColor;
  final Color textColor;
  final Color mutedColor;
  final Color statusColor;
  final Color statusBg;
  final String statusLabel;
  final VoidCallback onTap;

  const _AppointmentCard({
    required this.appointment,
    required this.cardColor,
    required this.borderColor,
    required this.textColor,
    required this.mutedColor,
    required this.statusColor,
    required this.statusBg,
    required this.statusLabel,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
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
              decoration: AppTheme.gradientDecoration(radius: 12),
              child: const Icon(Icons.ac_unit_rounded,
                  color: Colors.white, size: 22),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(appointment.customer,
                                style: TextStyle(
                                    fontWeight: FontWeight.w600,
                                    fontSize: 16,
                                    color: textColor)),
                            Text(appointment.type,
                                style: TextStyle(
                                    fontSize: 12, color: mutedColor)),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: statusBg,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(statusLabel,
                            style: TextStyle(
                                color: statusColor,
                                fontSize: 11,
                                fontWeight: FontWeight.w500)),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Icon(Icons.access_time_rounded,
                          size: 14, color: mutedColor),
                      const SizedBox(width: 4),
                      Text(appointment.time,
                          style: TextStyle(
                              fontSize: 12, color: mutedColor)),
                      const SizedBox(width: 12),
                      Icon(Icons.location_on_outlined,
                          size: 14, color: mutedColor),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(appointment.address,
                            style: TextStyle(
                                fontSize: 12, color: mutedColor),
                            overflow: TextOverflow.ellipsis),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            Icon(Icons.chevron_right_rounded, color: mutedColor),
          ],
        ),
      ),
    );
  }
}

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
