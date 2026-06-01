import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../models/models.dart';
import '../providers/app_state.dart';
import '../theme/app_theme.dart';

class InvoicesScreen extends StatefulWidget {
  const InvoicesScreen({super.key});

  @override
  State<InvoicesScreen> createState() => _InvoicesScreenState();
}

class _InvoicesScreenState extends State<InvoicesScreen> {
  final _searchController = TextEditingController();
  String _selectedStatus = 'all';
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _searchController.addListener(
        () => setState(() => _searchQuery = _searchController.text));
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<Invoice> _filtered(List<Invoice> all) {
    return all.where((inv) {
      final q = _searchQuery.toLowerCase();
      final matchSearch = q.isEmpty ||
          inv.customer.toLowerCase().contains(q) ||
          inv.invoiceNumber.toLowerCase().contains(q);
      final matchStatus =
          _selectedStatus == 'all' || inv.status == _selectedStatus;
      return matchSearch && matchStatus;
    }).toList();
  }

  ({Color bg, Color text, Color dot, String label}) _statusConfig(String s) {
    switch (s) {
      case 'paid':
        return (
          bg: const Color(0xFFDCFCE7),
          text: const Color(0xFF15803D),
          dot: const Color(0xFF22C55E),
          label: 'Paid',
        );
      case 'pending':
        return (
          bg: const Color(0xFFFEF9C3),
          text: const Color(0xFFB45309),
          dot: const Color(0xFFF59E0B),
          label: 'Pending',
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
          bg: Colors.grey.shade100,
          text: Colors.grey.shade700,
          dot: Colors.grey,
          label: 'Unknown',
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final invoices = state.invoices;
    final loading = !state.invoicesLoaded;
    final filtered = _filtered(invoices);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor =
        isDark ? AppTheme.textPrimaryDark : AppTheme.textPrimaryLight;
    final cardColor = isDark ? AppTheme.cardDark : AppTheme.cardLight;
    final borderColor = isDark ? AppTheme.borderDark : AppTheme.borderLight;
    final muted = AppTheme.textSecondary;
    final secBg =
        isDark ? const Color(0xFF1E293B) : const Color(0xFFF1F5F9);

    final totalRevenue = invoices.fold(0.0, (s, inv) => s + inv.total);
    final paidAmount = invoices
        .where((inv) => inv.status == 'paid')
        .fold(0.0, (s, inv) => s + inv.total);
    final pendingAmount = invoices
        .where((inv) => inv.status == 'pending' || inv.status == 'overdue')
        .fold(0.0, (s, inv) => s + inv.total);

    final statData = [
      (
        label: 'Total Revenue',
        value: '₹${_fmtCur(totalRevenue)}',
        icon: Icons.currency_rupee_rounded,
        colors: [const Color(0xFF0EA5E9), const Color(0xFF06B6D4)],
        valueColor: textColor,
      ),
      (
        label: 'Paid',
        value: '₹${_fmtCur(paidAmount)}',
        icon: Icons.check_circle_outline_rounded,
        colors: [const Color(0xFF10B981), const Color(0xFF06B6D4)],
        valueColor: const Color(0xFF16A34A),
      ),
      (
        label: 'Pending',
        value: '₹${_fmtCur(pendingAmount)}',
        icon: Icons.description_outlined,
        colors: [const Color(0xFFF59E0B), const Color(0xFFF97316)],
        valueColor: const Color(0xFFCA8A04),
      ),
    ];

    final filters = [
      ('all', 'All'),
      ('paid', 'Paid'),
      ('pending', 'Pending'),
      ('overdue', 'Overdue'),
    ];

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
                        Text('Invoices',
                            style: TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                                color: textColor)),
                        Text('${invoices.length} total invoices',
                            style: TextStyle(color: muted, fontSize: 13),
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
            SizedBox(
              height: 86,
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  children: statData.map((s) {
                    return Container(
                      width: 148,
                      margin: const EdgeInsets.only(right: 10),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: cardColor,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: borderColor),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(s.label,
                                    style: TextStyle(
                                        color: muted, fontSize: 11),
                                    overflow: TextOverflow.ellipsis),
                              ),
                              const SizedBox(width: 4),
                              Container(
                                width: 28,
                                height: 28,
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                      colors: s.colors,
                                      begin: Alignment.topLeft,
                                      end: Alignment.bottomRight),
                                  borderRadius: BorderRadius.circular(7),
                                ),
                                child: Icon(s.icon,
                                    color: Colors.white, size: 14),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Text(s.value,
                              style: TextStyle(
                                  color: s.valueColor,
                                  fontSize: 15,
                                  fontWeight: FontWeight.bold),
                              overflow: TextOverflow.ellipsis),
                        ],
                      ),
                    );
                  }).toList(),
                ),
              ),
            ),
            const SizedBox(height: 12),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: cardColor,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: borderColor),
                ),
                child: Column(
                  children: [
                    TextField(
                      controller: _searchController,
                      decoration: InputDecoration(
                        hintText: 'Search invoices...',
                        prefixIcon:
                            const Icon(Icons.search_rounded, size: 20),
                        fillColor: secBg,
                        filled: true,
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
                            child: GestureDetector(
                              onTap: () =>
                                  setState(() => _selectedStatus = f.$1),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 14, vertical: 8),
                                decoration: isActive
                                    ? AppTheme.gradientDecoration(radius: 8)
                                    : BoxDecoration(
                                        color: secBg,
                                        borderRadius:
                                            BorderRadius.circular(8),
                                      ),
                                child: Text(f.$2,
                                    style: TextStyle(
                                        color: isActive
                                            ? Colors.white
                                            : textColor,
                                        fontSize: 13,
                                        fontWeight: FontWeight.w500)),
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
                      child: Text('No invoices found',
                          style: TextStyle(color: muted)))
                  : ListView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      itemCount: filtered.length,
                      itemBuilder: (context, i) {
                        final inv = filtered[i];
                        final cfg = _statusConfig(inv.status);
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: _InvoiceCard(
                            invoice: inv,
                            config: cfg,
                            cardColor: cardColor,
                            borderColor: borderColor,
                            textColor: textColor,
                            muted: muted,
                            onTap: () => _showDetail(context, inv),
                            onDownload: () => _downloadPdf(context, inv),
                            onWhatsApp: () => _showWhatsApp(context, inv),
                            onMarkPaid: inv.status != 'paid'
                                ? () => context
                                    .read<AppState>()
                                    .updateInvoice(inv.id, {'status': 'paid'})
                                : null,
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

  String _fmtCur(double v) =>
      NumberFormat('#,##0').format(v.toInt());

  void _showAddSheet(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => const _AddInvoiceSheet(),
    );
  }

  // ── Shared PDF builder ────────────────────────────────────────────────────
  static Future<Uint8List> _buildInvoicePdfBytes(Invoice inv) async {
    final doc = pw.Document();
    const primary = PdfColor(0.055, 0.647, 0.914);
    const grey = PdfColor(0.4, 0.4, 0.4);
    const lightGrey = PdfColor(0.95, 0.95, 0.95);

    doc.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(40),
        build: (pw.Context ctx) {
          final rows = inv.items.isNotEmpty
              ? inv.items
              : [
                  InvoiceItem(
                    description: inv.service,
                    quantity: 1,
                    rate: inv.amount,
                    amount: inv.amount,
                  )
                ];

          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Text('CoolCare',
                          style: pw.TextStyle(
                              fontSize: 26,
                              fontWeight: pw.FontWeight.bold,
                              color: primary)),
                      pw.Text('AC Service Pro',
                          style: pw.TextStyle(fontSize: 11, color: grey)),
                    ],
                  ),
                  pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.end,
                    children: [
                      pw.Text('INVOICE',
                          style: pw.TextStyle(
                              fontSize: 20,
                              fontWeight: pw.FontWeight.bold,
                              color: primary)),
                      pw.Text(inv.invoiceNumber,
                          style: pw.TextStyle(fontSize: 12, color: grey)),
                    ],
                  ),
                ],
              ),
              pw.SizedBox(height: 6),
              pw.Divider(color: primary, thickness: 2),
              pw.SizedBox(height: 16),
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Text('BILL TO',
                          style: pw.TextStyle(
                              fontSize: 9,
                              color: grey,
                              fontWeight: pw.FontWeight.bold,
                              letterSpacing: 1)),
                      pw.SizedBox(height: 4),
                      pw.Text(inv.customer,
                          style: pw.TextStyle(
                              fontSize: 14,
                              fontWeight: pw.FontWeight.bold)),
                    ],
                  ),
                  pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.end,
                    children: [
                      pw.Text('Date: ${inv.date}',
                          style: const pw.TextStyle(fontSize: 11)),
                      pw.SizedBox(height: 4),
                      pw.Container(
                        padding: const pw.EdgeInsets.symmetric(
                            horizontal: 10, vertical: 4),
                        decoration: pw.BoxDecoration(
                          color: inv.status == 'paid'
                              ? PdfColor(0.086, 0.706, 0.369)
                              : PdfColor(0.957, 0.620, 0.067),
                          borderRadius: pw.BorderRadius.circular(4),
                        ),
                        child: pw.Text(
                          inv.status.toUpperCase(),
                          style: pw.TextStyle(
                              fontSize: 9,
                              color: PdfColors.white,
                              fontWeight: pw.FontWeight.bold),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              pw.SizedBox(height: 24),
              pw.Table(
                columnWidths: const {
                  0: pw.FlexColumnWidth(4),
                  1: pw.FixedColumnWidth(50),
                  2: pw.FixedColumnWidth(80),
                  3: pw.FixedColumnWidth(80),
                },
                children: [
                  pw.TableRow(
                    decoration: const pw.BoxDecoration(color: primary),
                    children: [
                      _pdfHeaderCell('Description'),
                      _pdfHeaderCell('Qty', center: true),
                      _pdfHeaderCell('Rate', center: true),
                      _pdfHeaderCell('Amount', center: true),
                    ],
                  ),
                  ...rows.asMap().entries.map((e) {
                    final item = e.value;
                    final isEven = e.key.isEven;
                    return pw.TableRow(
                      decoration: pw.BoxDecoration(
                          color: isEven ? lightGrey : PdfColors.white),
                      children: [
                        _pdfCell(item.description),
                        _pdfCell(item.quantity.toString(), center: true),
                        _pdfCell('Rs.${item.rate.toStringAsFixed(0)}',
                            center: true),
                        _pdfCell('Rs.${item.amount.toStringAsFixed(0)}',
                            center: true),
                      ],
                    );
                  }),
                ],
              ),
              pw.SizedBox(height: 16),
              pw.Align(
                alignment: pw.Alignment.centerRight,
                child: pw.Container(
                  width: 220,
                  child: pw.Column(
                    children: [
                      _pdfTotalRow(
                          'Subtotal', 'Rs.${inv.amount.toStringAsFixed(0)}'),
                      _pdfTotalRow(
                          'GST', 'Rs.${inv.gst.toStringAsFixed(0)}'),
                      pw.Divider(color: primary),
                      _pdfTotalRow(
                          'Total (incl. GST)',
                          'Rs.${inv.total.toStringAsFixed(0)}',
                          bold: true,
                          color: primary),
                    ],
                  ),
                ),
              ),
              pw.Spacer(),
              pw.Divider(color: lightGrey),
              pw.SizedBox(height: 6),
              pw.Center(
                child: pw.Text(
                  'Thank you for your business! — CoolCare AC Services',
                  style: pw.TextStyle(fontSize: 10, color: grey),
                ),
              ),
            ],
          );
        },
      ),
    );

    return Uint8List.fromList(await doc.save());
  }

  // ── Download (print/save dialog) ──────────────────────────────────────────
  Future<void> _downloadPdf(BuildContext context, Invoice inv) async {
    final messenger = ScaffoldMessenger.of(context);
    messenger.showSnackBar(SnackBar(
      content: Text('Generating PDF for ${inv.invoiceNumber}...'),
      behavior: SnackBarBehavior.floating,
      duration: const Duration(seconds: 2),
    ));
    try {
      final bytes = await _buildInvoicePdfBytes(inv);
      await Printing.layoutPdf(
        onLayout: (_) async => bytes,
        name: '${inv.invoiceNumber}.pdf',
      );
    } catch (e) {
      messenger.showSnackBar(SnackBar(
        content: Text('Failed to generate PDF: $e'),
        behavior: SnackBarBehavior.floating,
      ));
    }
  }

  static pw.Widget _pdfHeaderCell(String text, {bool center = false}) =>
      pw.Padding(
        padding: const pw.EdgeInsets.symmetric(horizontal: 8, vertical: 6),
        child: pw.Text(text,
            textAlign:
                center ? pw.TextAlign.center : pw.TextAlign.left,
            style: pw.TextStyle(
                fontSize: 10,
                fontWeight: pw.FontWeight.bold,
                color: PdfColors.white)),
      );

  static pw.Widget _pdfCell(String text, {bool center = false}) =>
      pw.Padding(
        padding: const pw.EdgeInsets.symmetric(horizontal: 8, vertical: 6),
        child: pw.Text(text,
            textAlign:
                center ? pw.TextAlign.center : pw.TextAlign.left,
            style: const pw.TextStyle(fontSize: 10)),
      );

  static pw.Widget _pdfTotalRow(String label, String value,
      {bool bold = false, PdfColor? color}) =>
      pw.Padding(
        padding: const pw.EdgeInsets.symmetric(vertical: 3),
        child: pw.Row(
          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
          children: [
            pw.Text(label,
                style: pw.TextStyle(
                    fontSize: 11,
                    fontWeight:
                        bold ? pw.FontWeight.bold : pw.FontWeight.normal,
                    color: color)),
            pw.Text(value,
                style: pw.TextStyle(
                    fontSize: 11,
                    fontWeight:
                        bold ? pw.FontWeight.bold : pw.FontWeight.normal,
                    color: color)),
          ],
        ),
      );

  Future<void> _showWhatsApp(BuildContext context, Invoice inv) async {
    final messenger = ScaffoldMessenger.of(context);

    try {
      final customers = context.read<AppState>().customers;
      final match = customers.firstWhere(
        (c) => c.name.toLowerCase() == inv.customer.toLowerCase(),
        orElse: () => const Customer(
          id: '', name: '', phone: '', address: '',
          acBrand: '', acType: '', installDate: '',
          lastService: '', status: '',
        ),
      );
      final digits = match.phone.replaceAll(RegExp(r'\D'), '');
      final phone = digits.length == 10 ? '91$digits' : digits;

      if (phone.isEmpty) {
        messenger.showSnackBar(const SnackBar(
          content: Text('No phone number found for this customer.'),
          behavior: SnackBarBehavior.floating,
        ));
        return;
      }

      final msg = Uri.encodeComponent(
          'Hi ${inv.customer}, your invoice ${inv.invoiceNumber} '
          'for ₹${_fmtCur(inv.total)} (${inv.service}) is ready. '
          'Thank you! - CoolCare AC Services');
      final waUrl = Uri.parse('https://wa.me/$phone?text=$msg');
      await launchUrl(waUrl, mode: LaunchMode.externalApplication);
    } catch (e) {
      messenger.showSnackBar(SnackBar(
        content: Text('Failed to open WhatsApp: $e'),
        behavior: SnackBarBehavior.floating,
      ));
    }
  }

  void _showDetail(BuildContext context, Invoice inv) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardBg = isDark ? AppTheme.cardDark : AppTheme.cardLight;
    final textColor =
        isDark ? AppTheme.textPrimaryDark : AppTheme.textPrimaryLight;
    final borderColor = isDark ? AppTheme.borderDark : AppTheme.borderLight;
    final muted = AppTheme.textSecondary;
    final cfg = _statusConfig(inv.status);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => DraggableScrollableSheet(
        initialChildSize: 0.8,
        maxChildSize: 0.95,
        minChildSize: 0.4,
        builder: (_, controller) => Container(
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
                    Text('Invoice Details',
                        style: TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 18,
                            color: textColor)),
                    Row(
                      children: [
                        if (inv.status != 'paid')
                          IconButton(
                            icon: const Icon(Icons.check_circle_outline,
                                size: 20),
                            color: const Color(0xFF16A34A),
                            tooltip: 'Mark as Paid',
                            onPressed: () async {
                              await context
                                  .read<AppState>()
                                  .updateInvoice(inv.id, {'status': 'paid'});
                              if (context.mounted) Navigator.pop(context);
                            },
                          ),
                        IconButton(
                          icon:
                              const Icon(Icons.delete_outline, size: 20),
                          color: const Color(0xFFEF4444),
                          tooltip: 'Delete',
                          onPressed: () =>
                              _deleteConfirm(context, inv),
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
                  controller: controller,
                  padding: const EdgeInsets.all(20),
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('CoolCare',
                                style: TextStyle(
                                    fontSize: 22,
                                    fontWeight: FontWeight.bold,
                                    color: textColor)),
                            Text('AC Service Management',
                                style: TextStyle(
                                    fontSize: 12, color: muted)),
                            Text('Bangalore, India',
                                style: TextStyle(
                                    fontSize: 12, color: muted)),
                          ],
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(inv.invoiceNumber,
                                style: TextStyle(
                                    fontWeight: FontWeight.w600,
                                    fontSize: 16,
                                    color: textColor)),
                            Text(_fmtDate(inv.date),
                                style: TextStyle(
                                    fontSize: 12, color: muted)),
                            const SizedBox(height: 4),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 8, vertical: 3),
                              decoration: BoxDecoration(
                                color: cfg.bg,
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(cfg.label,
                                  style: TextStyle(
                                      color: cfg.text,
                                      fontSize: 11,
                                      fontWeight: FontWeight.w500)),
                            ),
                          ],
                        ),
                      ],
                    ),
                    Divider(color: borderColor, height: 32),
                    Text('Bill To',
                        style: TextStyle(fontSize: 12, color: muted)),
                    const SizedBox(height: 4),
                    Text(inv.customer,
                        style: TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 16,
                            color: textColor)),
                    const SizedBox(height: 20),
                    Text('Items',
                        style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                            color: muted)),
                    const SizedBox(height: 8),
                    ...inv.items.map((item) => Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.start,
                                  children: [
                                    Text(item.description,
                                        style: TextStyle(
                                            fontWeight: FontWeight.w500,
                                            color: textColor)),
                                    Text(
                                        '${item.quantity} × ₹${_fmtCur(item.rate)}',
                                        style: TextStyle(
                                            fontSize: 12, color: muted)),
                                  ],
                                ),
                              ),
                              Text('₹${_fmtCur(item.amount)}',
                                  style: TextStyle(
                                      fontWeight: FontWeight.w600,
                                      color: textColor)),
                            ],
                          ),
                        )),
                    Divider(color: borderColor),
                    const SizedBox(height: 8),
                    _totalRow('Subtotal', '₹${_fmtCur(inv.amount)}',
                        muted, textColor),
                    const SizedBox(height: 6),
                    _totalRow('GST (18%)', '₹${_fmtCur(inv.gst)}',
                        muted, textColor),
                    const SizedBox(height: 8),
                    Divider(color: borderColor),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Total',
                            style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 18,
                                color: textColor)),
                        Text('₹${_fmtCur(inv.total)}',
                            style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 18,
                                color: textColor)),
                      ],
                    ),
                    const SizedBox(height: 24),
                    Row(
                      children: [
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
                              _downloadPdf(context, inv);
                            },
                            icon: Icon(Icons.download_outlined,
                                size: 18, color: textColor),
                            label: Text('Download PDF',
                                style: TextStyle(color: textColor)),
                          ),
                        ),
                        const SizedBox(width: 12),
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
                                _showWhatsApp(context, inv);
                              },
                              icon: const Icon(Icons.share_outlined,
                                  color: Colors.white, size: 18),
                              label: const Text('WhatsApp',
                                  style: TextStyle(color: Colors.white)),
                            ),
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

  void _deleteConfirm(BuildContext context, Invoice inv) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Invoice'),
        content: Text('Delete ${inv.invoiceNumber}? This cannot be undone.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancel')),
          TextButton(
            onPressed: () async {
              Navigator.pop(ctx);
              Navigator.pop(context);
              await context.read<AppState>().deleteInvoice(inv.id);
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                      content: Text('${inv.invoiceNumber} deleted'),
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

  Widget _totalRow(
      String label, String value, Color muted, Color textColor) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: TextStyle(color: muted, fontSize: 13)),
        Text(value,
            style: TextStyle(
                fontWeight: FontWeight.w500,
                color: textColor,
                fontSize: 13)),
      ],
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

// ─── Add Invoice Sheet ────────────────────────────────────────────────────────

class _AddInvoiceSheet extends StatefulWidget {
  const _AddInvoiceSheet();

  @override
  State<_AddInvoiceSheet> createState() => _AddInvoiceSheetState();
}

class _AddInvoiceSheetState extends State<_AddInvoiceSheet> {
  final _customerCtrl = TextEditingController();
  String _service = 'AC Maintenance';
  String _status = 'pending';
  bool _loading = false;
  String? _errorMsg;

  final List<_ItemRow> _items = [];

  static const _services = [
    'AC Maintenance',
    'AC Installation',
    'AC Repair',
    'Gas Refill',
    'Other',
  ];

  @override
  void initState() {
    super.initState();
    _items.add(_ItemRow());
  }

  @override
  void dispose() {
    _customerCtrl.dispose();
    for (final r in _items) {
      r.dispose();
    }
    super.dispose();
  }

  double get _subtotal =>
      _items.fold(0.0, (s, r) => s + r.amount);

  double get _gst => _subtotal * 0.18;

  double get _total => _subtotal + _gst;

  Future<void> _save() async {
    if (_customerCtrl.text.trim().isEmpty) {
      setState(() => _errorMsg = 'Customer name is required');
      return;
    }
    setState(() { _loading = true; _errorMsg = null; });
    try {
      final state = context.read<AppState>();
      final items = _items
          .map((r) => {
                'description': r.descCtrl.text.trim(),
                'quantity': int.tryParse(r.qtyCtrl.text) ?? 1,
                'rate': double.tryParse(r.rateCtrl.text) ?? 0,
                'amount': r.amount,
              })
          .toList();
      await state.addInvoice({
        'invoiceNumber': state.nextInvoiceNumber(),
        'customer': _customerCtrl.text.trim(),
        'date': DateFormat('yyyy-MM-dd').format(DateTime.now()),
        'service': _service,
        'amount': _subtotal,
        'gst': _gst,
        'total': _total,
        'status': _status,
        'items': items,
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
    final muted = AppTheme.textSecondary;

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
                  Text('New Invoice',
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
                  TextField(
                    controller: _customerCtrl,
                    decoration:
                        const InputDecoration(hintText: 'Enter customer name'),
                  ),
                  const SizedBox(height: 16),
                  _label('Service'),
                  const SizedBox(height: 6),
                  DropdownButtonFormField<String>(
                    initialValue: _service,
                    decoration: const InputDecoration(),
                    items: _services
                        .map((s) => DropdownMenuItem(
                            value: s,
                            child: Text(s,
                                style: const TextStyle(fontSize: 13))))
                        .toList(),
                    onChanged: (v) =>
                        setState(() => _service = v ?? _service),
                  ),
                  const SizedBox(height: 16),
                  _label('Status'),
                  const SizedBox(height: 6),
                  DropdownButtonFormField<String>(
                    initialValue: _status,
                    decoration: const InputDecoration(),
                    items: const [
                      DropdownMenuItem(
                          value: 'pending',
                          child: Text('Pending',
                              style: TextStyle(fontSize: 13))),
                      DropdownMenuItem(
                          value: 'paid',
                          child: Text('Paid',
                              style: TextStyle(fontSize: 13))),
                      DropdownMenuItem(
                          value: 'overdue',
                          child: Text('Overdue',
                              style: TextStyle(fontSize: 13))),
                    ],
                    onChanged: (v) =>
                        setState(() => _status = v ?? _status),
                  ),
                  const SizedBox(height: 20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Items',
                          style: TextStyle(
                              fontWeight: FontWeight.w600,
                              fontSize: 15,
                              color: textColor)),
                      TextButton.icon(
                        onPressed: () =>
                            setState(() => _items.add(_ItemRow())),
                        icon: const Icon(Icons.add_rounded, size: 16),
                        label: const Text('Add Item'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  ...List.generate(_items.length, (i) {
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: _ItemRowWidget(
                        row: _items[i],
                        onDelete: _items.length > 1
                            ? () => setState(() {
                                  _items[i].dispose();
                                  _items.removeAt(i);
                                })
                            : null,
                        onChanged: () => setState(() {}),
                      ),
                    );
                  }),
                  Divider(color: borderColor),
                  const SizedBox(height: 8),
                  _totRow('Subtotal',
                      '₹${NumberFormat('#,##0').format(_subtotal.toInt())}',
                      muted, textColor),
                  const SizedBox(height: 4),
                  _totRow('GST (18%)',
                      '₹${NumberFormat('#,##0').format(_gst.toInt())}',
                      muted, textColor),
                  const SizedBox(height: 8),
                  Divider(color: borderColor),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Total',
                          style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                              color: textColor)),
                      Text(
                          '₹${NumberFormat('#,##0').format(_total.toInt())}',
                          style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                              color: textColor)),
                    ],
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
                                : const Text('Create Invoice',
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

  Widget _totRow(
      String label, String value, Color muted, Color textColor) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: TextStyle(color: muted, fontSize: 13)),
        Text(value,
            style: TextStyle(
                fontWeight: FontWeight.w500,
                color: textColor,
                fontSize: 13)),
      ],
    );
  }
}

class _ItemRow {
  final descCtrl = TextEditingController();
  final qtyCtrl = TextEditingController(text: '1');
  final rateCtrl = TextEditingController();

  double get amount {
    final q = int.tryParse(qtyCtrl.text) ?? 0;
    final r = double.tryParse(rateCtrl.text) ?? 0;
    return q * r;
  }

  void dispose() {
    descCtrl.dispose();
    qtyCtrl.dispose();
    rateCtrl.dispose();
  }
}

class _ItemRowWidget extends StatelessWidget {
  final _ItemRow row;
  final VoidCallback? onDelete;
  final VoidCallback onChanged;

  const _ItemRowWidget(
      {required this.row, this.onDelete, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final borderColor = isDark ? AppTheme.borderDark : AppTheme.borderLight;
    final textColor =
        isDark ? AppTheme.textPrimaryDark : AppTheme.textPrimaryLight;

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: borderColor),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: row.descCtrl,
                  onChanged: (_) => onChanged(),
                  decoration: const InputDecoration(
                    hintText: 'Description',
                    contentPadding: EdgeInsets.symmetric(
                        horizontal: 12, vertical: 10),
                    isDense: true,
                  ),
                ),
              ),
              if (onDelete != null) ...[
                const SizedBox(width: 8),
                GestureDetector(
                  onTap: onDelete,
                  child: const Icon(Icons.remove_circle_outline,
                      color: Color(0xFFEF4444), size: 20),
                ),
              ],
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: row.qtyCtrl,
                  onChanged: (_) => onChanged(),
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    hintText: 'Qty',
                    labelText: 'Qty',
                    contentPadding: EdgeInsets.symmetric(
                        horizontal: 12, vertical: 10),
                    isDense: true,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: TextField(
                  controller: row.rateCtrl,
                  onChanged: (_) => onChanged(),
                  keyboardType: const TextInputType.numberWithOptions(
                      decimal: true),
                  decoration: const InputDecoration(
                    hintText: '0.00',
                    labelText: 'Rate (₹)',
                    contentPadding: EdgeInsets.symmetric(
                        horizontal: 12, vertical: 10),
                    isDense: true,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                  '₹${NumberFormat('#,##0').format(row.amount.toInt())}',
                  style: TextStyle(
                      fontWeight: FontWeight.w600, color: textColor)),
            ],
          ),
        ],
      ),
    );
  }
}

// ─── Invoice Card ─────────────────────────────────────────────────────────────

class _InvoiceCard extends StatelessWidget {
  final Invoice invoice;
  final ({Color bg, Color text, Color dot, String label}) config;
  final Color cardColor;
  final Color borderColor;
  final Color textColor;
  final Color muted;
  final VoidCallback onTap;
  final VoidCallback onDownload;
  final VoidCallback onWhatsApp;
  final VoidCallback? onMarkPaid;

  const _InvoiceCard({
    required this.invoice,
    required this.config,
    required this.cardColor,
    required this.borderColor,
    required this.textColor,
    required this.muted,
    required this.onTap,
    required this.onDownload,
    required this.onWhatsApp,
    this.onMarkPaid,
  });

  String _fmtCur(double v) => NumberFormat('#,##0').format(v.toInt());

  String _fmtDate(String d) {
    try {
      return DateFormat('d MMM yyyy').format(DateTime.parse(d));
    } catch (_) {
      return d;
    }
  }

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
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: AppTheme.gradientDecoration(radius: 12),
                  child: const Icon(Icons.description_rounded,
                      color: Colors.white, size: 22),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(invoice.invoiceNumber,
                              style: TextStyle(
                                  fontWeight: FontWeight.w600,
                                  fontSize: 15,
                                  color: textColor)),
                          Text(invoice.customer,
                              style:
                                  TextStyle(fontSize: 12, color: muted)),
                        ],
                      ),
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
                _detail('Service', invoice.service, muted, textColor),
                _detail('Date', _fmtDate(invoice.date), muted, textColor),
                _detail('Amount', '₹${_fmtCur(invoice.amount)}',
                    muted, textColor),
                _detail('Total (incl. GST)',
                    '₹${_fmtCur(invoice.total)}', muted, textColor),
              ],
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 8),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10)),
                  ),
                  onPressed: onDownload,
                  icon: Icon(Icons.download_outlined,
                      size: 16, color: textColor),
                  label: Text('Download',
                      style: TextStyle(color: textColor, fontSize: 12)),
                ),
                DecoratedBox(
                  decoration: AppTheme.gradientDecoration(radius: 10),
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.transparent,
                      shadowColor: Colors.transparent,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 8),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10)),
                    ),
                    onPressed: onWhatsApp,
                    icon: const Icon(Icons.share_outlined,
                        color: Colors.white, size: 16),
                    label: const Text('WhatsApp',
                        style: TextStyle(color: Colors.white, fontSize: 12)),
                  ),
                ),
                if (invoice.status != 'paid' && onMarkPaid != null)
                  ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF16A34A),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 8),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10)),
                      elevation: 0,
                    ),
                    onPressed: onMarkPaid,
                    icon: const Icon(Icons.check_circle_outline,
                        size: 16, color: Colors.white),
                    label: const Text('Mark as Paid',
                        style: TextStyle(fontSize: 12)),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _detail(
      String label, String value, Color muted, Color textColor) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: TextStyle(fontSize: 11, color: muted)),
        Text(value,
            style: TextStyle(
                fontWeight: FontWeight.w500,
                fontSize: 13,
                color: textColor)),
      ],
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
