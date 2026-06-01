import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../models/models.dart';
import '../providers/app_state.dart';
import '../theme/app_theme.dart';

class CustomersScreen extends StatefulWidget {
  const CustomersScreen({super.key});

  @override
  State<CustomersScreen> createState() => _CustomersScreenState();
}

class _CustomersScreenState extends State<CustomersScreen> {
  final _searchController = TextEditingController();
  String _selectedStatus = 'all';
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _searchController.addListener(() {
      setState(() => _searchQuery = _searchController.text);
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<Customer> _filtered(List<Customer> all) {
    return all.where((c) {
      final q = _searchQuery.toLowerCase();
      final matchSearch = q.isEmpty ||
          c.name.toLowerCase().contains(q) ||
          c.phone.contains(q) ||
          c.address.toLowerCase().contains(q);
      final matchStatus =
          _selectedStatus == 'all' || c.status == _selectedStatus;
      return matchSearch && matchStatus;
    }).toList();
  }

  ({Color bg, Color text, Color dot, String label}) _statusConfig(
      String status) {
    switch (status) {
      case 'due-soon':
        return (
          bg: const Color(0xFFFEF9C3),
          text: const Color(0xFFB45309),
          dot: const Color(0xFFF59E0B),
          label: 'Due Soon',
        );
      case 'overdue':
        return (
          bg: const Color(0xFFFEE2E2),
          text: const Color(0xFFB91C1C),
          dot: const Color(0xFFEF4444),
          label: 'Overdue',
        );
      default:
        return (
          bg: const Color(0xFFDCFCE7),
          text: const Color(0xFF15803D),
          dot: const Color(0xFF22C55E),
          label: 'Completed',
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final customers = state.customers;
    final loading = !state.customersLoaded;
    final filtered = _filtered(customers);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor =
        isDark ? AppTheme.textPrimaryDark : AppTheme.textPrimaryLight;
    final cardColor = isDark ? AppTheme.cardDark : AppTheme.cardLight;
    final borderColor = isDark ? AppTheme.borderDark : AppTheme.borderLight;
    final mutedColor = AppTheme.textSecondary;
    final secBg =
        isDark ? const Color(0xFF1E293B) : const Color(0xFFF1F5F9);

    final filters = [
      ('all', 'All'),
      ('completed', 'Completed'),
      ('due-soon', 'Due Soon'),
      ('overdue', 'Overdue'),
    ];

    return Scaffold(
      body: SafeArea(
        child: Column(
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
                        Text('Customers',
                            style: TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                                color: textColor)),
                        Text('${filtered.length} total customers',
                            style:
                                TextStyle(color: mutedColor, fontSize: 13),
                            overflow: TextOverflow.ellipsis),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  DecoratedBox(
                    decoration: AppTheme.gradientDecoration(radius: 12),
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.transparent,
                        shadowColor: Colors.transparent,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 14, vertical: 10),
                      ),
                      onPressed: () => _showForm(context, null),
                      icon: const Icon(Icons.add_rounded,
                          color: Colors.white, size: 18),
                      label: const Text('Add',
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
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: cardColor,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: borderColor),
                ),
                child: Column(
                  children: [
                    TextField(
                      controller: _searchController,
                      decoration: InputDecoration(
                        hintText: 'Search by name, phone, or address...',
                        prefixIcon:
                            const Icon(Icons.search_rounded, size: 20),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(color: borderColor),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(color: borderColor),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(
                              color: AppTheme.primary, width: 2),
                        ),
                        fillColor: secBg,
                        filled: true,
                        contentPadding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 12),
                      ),
                    ),
                    const SizedBox(height: 10),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: filters.map((f) {
                          final isActive = _selectedStatus == f.$1;
                          return Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: DecoratedBox(
                              decoration: isActive
                                  ? AppTheme.gradientDecoration(radius: 8)
                                  : BoxDecoration(
                                      color: secBg,
                                      borderRadius:
                                          BorderRadius.circular(8),
                                    ),
                              child: InkWell(
                                onTap: () => setState(
                                    () => _selectedStatus = f.$1),
                                borderRadius: BorderRadius.circular(8),
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 14, vertical: 8),
                                  child: Text(f.$2,
                                      style: TextStyle(
                                          color: isActive
                                              ? Colors.white
                                              : textColor,
                                          fontSize: 13,
                                          fontWeight: FontWeight.w500)),
                                ),
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            Expanded(
              child: loading
                  ? const Center(child: CircularProgressIndicator())
                  : filtered.isEmpty
                  ? Center(
                      child: Text('No customers found',
                          style: TextStyle(color: mutedColor)))
                  : ListView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      itemCount: filtered.length,
                      itemBuilder: (context, i) {
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: _CustomerCard(
                            customer: filtered[i],
                            onTap: () => _showDetail(context, filtered[i]),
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

  void _showDetail(BuildContext context, Customer c) {
    final config = _statusConfig(c.status);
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
        initialChildSize: 0.75,
        maxChildSize: 0.92,
        minChildSize: 0.4,
        builder: (_, scrollController) => Container(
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
                    Text('Customer Details',
                        style: TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 18,
                            color: textColor)),
                    Row(
                      children: [
                        IconButton(
                          icon: const Icon(Icons.edit_outlined, size: 20),
                          color: AppTheme.primary,
                          tooltip: 'Edit',
                          onPressed: () {
                            Navigator.pop(context);
                            _showForm(context, c);
                          },
                        ),
                        IconButton(
                          icon: const Icon(Icons.delete_outline, size: 20),
                          color: const Color(0xFFEF4444),
                          tooltip: 'Delete',
                          onPressed: () =>
                              _confirmDelete(context, c),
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
                  controller: scrollController,
                  padding: const EdgeInsets.all(20),
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 64,
                          height: 64,
                          decoration:
                              AppTheme.gradientDecoration(radius: 32),
                          child: Center(
                            child: Text(c.initials,
                                style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 22)),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(c.name,
                                style: TextStyle(
                                    fontSize: 22,
                                    fontWeight: FontWeight.bold,
                                    color: textColor)),
                            const SizedBox(height: 4),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: config.bg,
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Container(
                                    width: 6,
                                    height: 6,
                                    decoration: BoxDecoration(
                                        color: config.dot,
                                        shape: BoxShape.circle),
                                  ),
                                  const SizedBox(width: 6),
                                  Text(config.label,
                                      style: TextStyle(
                                          color: config.text,
                                          fontSize: 12,
                                          fontWeight: FontWeight.w500)),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),
                    _detailRow('Phone', c.phone, muted, textColor),
                    _detailRow('Address', c.address, muted, textColor),
                    Row(
                      children: [
                        Expanded(
                            child: _detailRow(
                                'AC Brand', c.acBrand, muted, textColor)),
                        const SizedBox(width: 16),
                        Expanded(
                            child: _detailRow(
                                'AC Type', c.acType, muted, textColor)),
                      ],
                    ),
                    Row(
                      children: [
                        Expanded(
                            child: _detailRow(
                                'Install Date',
                                _formatDate(c.installDate),
                                muted,
                                textColor)),
                        const SizedBox(width: 16),
                        Expanded(
                            child: _detailRow(
                                'Last Service',
                                c.lastService.isEmpty
                                    ? 'N/A'
                                    : _formatDate(c.lastService),
                                muted,
                                textColor)),
                      ],
                    ),
                    const SizedBox(height: 24),
                    Row(
                      children: [
                        Expanded(
                          child: DecoratedBox(
                            decoration:
                                AppTheme.gradientDecoration(radius: 12),
                            child: ElevatedButton.icon(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.transparent,
                                shadowColor: Colors.transparent,
                                shape: RoundedRectangleBorder(
                                    borderRadius:
                                        BorderRadius.circular(12)),
                                padding: const EdgeInsets.symmetric(
                                    vertical: 14),
                              ),
                              onPressed: () {
                                Navigator.pop(context);
                                context
                                    .read<AppState>()
                                    .setTab(MainTab.appointments);
                              },
                              icon: const Icon(Icons.calendar_today_rounded,
                                  color: Colors.white, size: 16),
                              label: const Text('Schedule Service',
                                  style: TextStyle(color: Colors.white)),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: OutlinedButton.icon(
                            style: OutlinedButton.styleFrom(
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12)),
                              padding: const EdgeInsets.symmetric(
                                  vertical: 14),
                            ),
                            onPressed: () {
                              Navigator.pop(context);
                              _showForm(context, c);
                            },
                            icon: Icon(Icons.edit_outlined,
                                size: 16, color: textColor),
                            label: Text('Edit Customer',
                                style: TextStyle(color: textColor)),
                          ),
                        ),
                      ],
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

  void _confirmDelete(BuildContext context, Customer c) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor =
        isDark ? AppTheme.textPrimaryDark : AppTheme.textPrimaryLight;

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Delete Customer', style: TextStyle(color: textColor)),
        content: Text(
            'Are you sure you want to delete ${c.name}? This cannot be undone.',
            style: TextStyle(color: textColor)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              // Capture before any Navigator.pop disposes the contexts
              final state = context.read<AppState>();
              final messenger = ScaffoldMessenger.of(context);
              Navigator.pop(ctx);     // close dialog
              Navigator.pop(context); // close detail sheet
              try {
                await state.deleteCustomer(c.id)
                    .timeout(const Duration(seconds: 15));
                messenger.showSnackBar(SnackBar(
                  content: Text('${c.name} deleted'),
                  behavior: SnackBarBehavior.floating,
                ));
              } catch (e) {
                messenger.showSnackBar(const SnackBar(
                  content: Text('Delete failed. Please try again.'),
                  backgroundColor: Color(0xFFEF4444),
                  behavior: SnackBarBehavior.floating,
                ));
              }
            },
            child: const Text('Delete',
                style: TextStyle(color: Color(0xFFEF4444))),
          ),
        ],
      ),
    );
  }

  void _showForm(BuildContext context, Customer? customer) {
    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (_) => _CustomerFormSheet(initial: customer),
    );
  }

  Widget _detailRow(
      String label, String value, Color muted, Color textColor) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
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

  String _formatDate(String date) {
    try {
      return DateFormat('d MMM yyyy').format(DateTime.parse(date));
    } catch (_) {
      return date;
    }
  }
}

// ─── Customer Form Sheet ──────────────────────────────────────────────────────

class _CustomerFormSheet extends StatefulWidget {
  final Customer? initial;
  const _CustomerFormSheet({this.initial});

  @override
  State<_CustomerFormSheet> createState() => _CustomerFormSheetState();
}

class _CustomerFormSheetState extends State<_CustomerFormSheet> {
  late final TextEditingController _nameCtrl;
  late final TextEditingController _phoneCtrl;
  late final TextEditingController _addressCtrl;
  late final TextEditingController _dateCtrl;
  late String _brand;
  late String _type;
  late String _status;
  String? _errorMsg;

  static const _brands = [
    'Daikin', 'LG', 'Samsung', 'Voltas', 'Blue Star', 'Other'
  ];
  static const _types = [
    'Split AC 1 Ton',
    'Split AC 1.5 Ton',
    'Split AC 2 Ton',
    'Window AC 1 Ton',
    'Cassette AC 3 Ton',
  ];

  @override
  void initState() {
    super.initState();
    final c = widget.initial;
    _nameCtrl = TextEditingController(text: c?.name ?? '');
    _phoneCtrl = TextEditingController(text: c?.phone ?? '');
    _addressCtrl = TextEditingController(text: c?.address ?? '');
    _dateCtrl = TextEditingController(text: c?.installDate ?? '');
    _brand = (c != null && _brands.contains(c.acBrand)) ? c.acBrand : _brands[0];
    _type = (c != null && _types.contains(c.acType)) ? c.acType : _types[1];
    _status = c?.status ?? 'due-soon';
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    _addressCtrl.dispose();
    _dateCtrl.dispose();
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

  Future<void> _save() async {
    final name = _nameCtrl.text.trim();
    if (name.isEmpty) {
      setState(() => _errorMsg = 'Customer name is required');
      return;
    }

    // Capture everything needed before closing the form
    final state = context.read<AppState>();
    final messenger = ScaffoldMessenger.of(context);
    final customerId = widget.initial?.id;
    final lastService = widget.initial?.lastService ?? '';
    final data = {
      'name': name,
      'phone': _phoneCtrl.text.trim(),
      'address': _addressCtrl.text.trim(),
      'acBrand': _brand,
      'acType': _type,
      'installDate': _dateCtrl.text.trim(),
      'lastService': lastService,
      'status': _status,
    };

    // Close form immediately — don't block the user waiting for network
    Navigator.pop(context);

    try {
      if (customerId != null) {
        await state.updateCustomer(customerId, data)
            .timeout(const Duration(seconds: 15));
      } else {
        await state.addCustomer(data)
            .timeout(const Duration(seconds: 15));
      }
      messenger.showSnackBar(SnackBar(
        content: Text(customerId != null ? 'Customer updated' : 'Customer added'),
        behavior: SnackBarBehavior.floating,
      ));
    } catch (e) {
      messenger.showSnackBar(SnackBar(
        content: Text(e.toString().contains('TimeoutException')
            ? 'Connection timed out. Check your internet and try again.'
            : 'Save failed. Please try again.'),
        backgroundColor: const Color(0xFFEF4444),
        behavior: SnackBarBehavior.floating,
      ));
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardBg = isDark ? AppTheme.cardDark : AppTheme.cardLight;
    final textColor =
        isDark ? AppTheme.textPrimaryDark : AppTheme.textPrimaryLight;
    final borderColor = isDark ? AppTheme.borderDark : AppTheme.borderLight;
    final isEdit = widget.initial != null;

    return Dialog(
      backgroundColor: cardBg,
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420),
        child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Header
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 8, 0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(isEdit ? 'Edit Customer' : 'Add New Customer',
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
          // Scrollable form body
          Flexible(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _field('Full Name', 'Enter customer name', _nameCtrl),
                  const SizedBox(height: 14),
                  _field('Phone Number', 'Enter phone number', _phoneCtrl,
                      type: TextInputType.phone),
                  const SizedBox(height: 14),
                  _field('Address', 'Enter full address', _addressCtrl,
                      lines: 2),
                  const SizedBox(height: 14),
                  _dropdown('AC Brand', _brands, _brand,
                      (v) => setState(() => _brand = v!)),
                  const SizedBox(height: 14),
                  _dropdown('AC Type', _types, _type,
                      (v) => setState(() => _type = v!)),
                  const SizedBox(height: 14),
                  _label('Installation Date'),
                  const SizedBox(height: 6),
                  _pickerField(
                    controller: _dateCtrl,
                    hintText: 'Tap to select date',
                    onTap: _pickDate,
                    prefixIcon: Icons.calendar_month_rounded,
                    suffixIcon: Icons.calendar_today_outlined,
                  ),
                  if (isEdit) ...[
                    const SizedBox(height: 14),
                    _dropdown(
                      'Status',
                      const ['due-soon', 'overdue', 'completed'],
                      _status,
                      (v) => setState(() => _status = v!),
                      displayNames: const {
                        'due-soon': 'Due Soon',
                        'overdue': 'Overdue',
                        'completed': 'Completed',
                      },
                    ),
                  ],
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
                              padding:
                                  const EdgeInsets.symmetric(vertical: 14),
                            ),
                            onPressed: _save,
                            child: Text(
                              isEdit ? 'Update Customer' : 'Add Customer',
                              style: const TextStyle(color: Colors.white),
                            ),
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
      {TextInputType type = TextInputType.text, int lines = 1}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _label(label),
        const SizedBox(height: 6),
        TextField(
          controller: ctrl,
          keyboardType: type,
          maxLines: lines,
          decoration: InputDecoration(hintText: hint),
        ),
      ],
    );
  }

  Widget _pickerField({
    required TextEditingController controller,
    required String hintText,
    required VoidCallback onTap,
    required IconData prefixIcon,
    IconData? suffixIcon,
  }) {
    return TextField(
      controller: controller,
      readOnly: true,
      onTap: onTap,
      decoration: InputDecoration(
        hintText: hintText,
        prefixIcon: Icon(prefixIcon, size: 20),
        suffixIcon: suffixIcon == null ? null : Icon(suffixIcon, size: 18),
      ),
    );
  }

  Widget _dropdown(
    String label,
    List<String> options,
    String value,
    ValueChanged<String?> onChanged, {
    Map<String, String>? displayNames,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _label(label),
        const SizedBox(height: 6),
        DropdownButtonFormField<String>(
          initialValue: value,
          decoration: const InputDecoration(),
          items: options
              .map((o) => DropdownMenuItem(
                  value: o,
                  child: Text(displayNames?[o] ?? o,
                      style: const TextStyle(fontSize: 13))))
              .toList(),
          onChanged: onChanged,
        ),
      ],
    );
  }
}

// ─── Customer Card ────────────────────────────────────────────────────────────

class _CustomerCard extends StatelessWidget {
  final Customer customer;
  final VoidCallback onTap;

  const _CustomerCard({required this.customer, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardColor = isDark ? AppTheme.cardDark : AppTheme.cardLight;
    final borderColor = isDark ? AppTheme.borderDark : AppTheme.borderLight;
    final textColor =
        isDark ? AppTheme.textPrimaryDark : AppTheme.textPrimaryLight;
    final muted = AppTheme.textSecondary;

    Color dot;
    Color bg;
    Color txt;
    String label;

    switch (customer.status) {
      case 'due-soon':
        dot = const Color(0xFFF59E0B);
        bg = const Color(0xFFFEF9C3);
        txt = const Color(0xFFB45309);
        label = 'Due Soon';
        break;
      case 'overdue':
        dot = const Color(0xFFEF4444);
        bg = const Color(0xFFFEE2E2);
        txt = const Color(0xFFB91C1C);
        label = 'Overdue';
        break;
      default:
        dot = const Color(0xFF22C55E);
        bg = const Color(0xFFDCFCE7);
        txt = const Color(0xFF15803D);
        label = 'Completed';
    }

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
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 44,
                        height: 44,
                        decoration: AppTheme.gradientDecoration(radius: 22),
                        child: Center(
                          child: Text(customer.initials,
                              style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w600)),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(customer.name,
                                style: TextStyle(
                                    fontWeight: FontWeight.w600,
                                    fontSize: 16,
                                    color: textColor)),
                            const SizedBox(height: 4),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 8, vertical: 2),
                              decoration: BoxDecoration(
                                color: bg,
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Container(
                                    width: 5,
                                    height: 5,
                                    decoration: BoxDecoration(
                                        color: dot,
                                        shape: BoxShape.circle),
                                  ),
                                  const SizedBox(width: 4),
                                  Text(label,
                                      style: TextStyle(
                                          color: txt,
                                          fontSize: 11,
                                          fontWeight: FontWeight.w500)),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 16,
                    runSpacing: 6,
                    children: [
                      _info(Icons.phone_outlined, customer.phone, muted),
                      _info(Icons.location_on_outlined,
                          customer.address, muted),
                      _info(Icons.ac_unit_outlined,
                          '${customer.acBrand} - ${customer.acType}', muted),
                      _info(Icons.calendar_today_outlined,
                          'Last: ${_fmt(customer.lastService)}', muted),
                    ],
                  ),
                ],
              ),
            ),
            Icon(Icons.chevron_right_rounded, color: muted),
          ],
        ),
      ),
    );
  }

  Widget _info(IconData icon, String text, Color muted) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14, color: muted),
        const SizedBox(width: 4),
        Text(text, style: TextStyle(fontSize: 12, color: muted)),
      ],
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
