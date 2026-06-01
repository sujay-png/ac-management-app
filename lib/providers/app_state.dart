import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';
import '../models/models.dart';

enum AppView { splash, login, main }

enum MainTab {
  dashboard,
  customers,
  appointments,
  reminders,
  invoices,
  settings,
  webDashboard,
}

class AppState extends ChangeNotifier {
  AppView _currentView = AppView.splash;
  MainTab _currentTab = MainTab.dashboard;
  bool _isDarkMode = false;
  bool _isLoading = false;
  bool _customersLoaded = false;
  bool _appointmentsLoaded = false;
  bool _invoicesLoaded = false;
  bool _remindersLoaded = false;
  bool _remindersGenerated = false;
  String? _error;

  // Profile
  String profileName = '';
  String profileEmail = '';
  String profileRole = '';

  String get profileInitials {
    final parts = profileName.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty || profileName.isEmpty) return '?';
    if (parts.length == 1) return parts[0][0].toUpperCase();
    return (parts[0][0] + parts[1][0]).toUpperCase();
  }

  AppView get currentView => _currentView;
  MainTab get currentTab => _currentTab;
  bool get isDarkMode => _isDarkMode;
  bool get isLoading => _isLoading;
  bool get customersLoaded => _customersLoaded;
  bool get appointmentsLoaded => _appointmentsLoaded;
  bool get invoicesLoaded => _invoicesLoaded;
  bool get remindersLoaded => _remindersLoaded;
  String? get error => _error;

  List<Customer> customers = [];
  List<Appointment> appointments = [];
  List<Invoice> invoices = [];
  List<Reminder> reminders = [];

  final _auth = FirebaseAuth.instance;
  final _db = FirebaseFirestore.instance;

  StreamSubscription? _customersSub;
  StreamSubscription? _appointmentsSub;
  StreamSubscription? _invoicesSub;
  StreamSubscription? _remindersSub;
  StreamSubscription? _profileSub;

  CollectionReference<Map<String, dynamic>> _userCollection(String name) {
    final uid = _auth.currentUser?.uid;
    if (uid == null) {
      throw StateError('User is not authenticated.');
    }
    return _db.collection('users').doc(uid).collection(name);
  }

  void navigate(AppView view) {
    _currentView = view;
    notifyListeners();
  }

  void setTab(MainTab tab) {
    _currentTab = tab;
    notifyListeners();
  }

  void toggleDarkMode() {
    _isDarkMode = !_isDarkMode;
    notifyListeners();
  }

  // Called from the splash screen. If a Firebase Auth session already exists,
  // skip the login screen and start listening to Firestore immediately.
  Future<void> checkAuthState() async {
    final user = _auth.currentUser;
    if (user != null) {
      _customersLoaded = false;
      _appointmentsLoaded = false;
      _invoicesLoaded = false;
      _remindersLoaded = false;
      _remindersGenerated = false;
      _currentView = AppView.main;
      notifyListeners();
      _startListening();
    } else {
      _currentView = AppView.login;
      notifyListeners();
    }
  }

  Future<void> login(String email, String password) async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      await _auth
          .signInWithEmailAndPassword(email: email, password: password)
          .timeout(const Duration(seconds: 15));
      _customersLoaded = false;
      _appointmentsLoaded = false;
      _invoicesLoaded = false;
      _remindersLoaded = false;
      _currentView = AppView.main;
      _isLoading = false;
      notifyListeners();
      _startListening();
    } on FirebaseAuthException catch (e) {
      _error = _authError(e.code);
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = 'Connection timed out. Check your internet and try again.';
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> register(String email, String password, String name) async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      final cred = await _auth
          .createUserWithEmailAndPassword(email: email, password: password)
          .timeout(const Duration(seconds: 15));
      await cred.user?.updateDisplayName(name);
      _customersLoaded = false;
      _appointmentsLoaded = false;
      _invoicesLoaded = false;
      _remindersLoaded = false;
      _remindersGenerated = false;
      _currentView = AppView.main;
      _isLoading = false;
      notifyListeners();
      _startListening();
    } on FirebaseAuthException catch (e) {
      _error = _authError(e.code);
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = 'Connection timed out. Check your internet and try again.';
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<String?> forgotPassword(String email) async {
    final trimmed = email.trim();
    if (trimmed.isEmpty) return 'Please enter your email address.';
    try {
      await _auth.sendPasswordResetEmail(email: trimmed);
      return null; // null = success
    } on FirebaseAuthException catch (e) {
      if (e.code == 'user-not-found') {
        return 'No account found with this email. Please register first.';
      }
      return _authError(e.code);
    } catch (_) {
      return 'Failed to send reset email. Please try again.';
    }
  }

  Future<void> logout() async {
    _cancelSubscriptions();
    await _auth.signOut();
    customers = [];
    appointments = [];
    invoices = [];
    reminders = [];
    _customersLoaded = false;
    _appointmentsLoaded = false;
    _invoicesLoaded = false;
    _remindersLoaded = false;
    _remindersGenerated = false;
    _error = null;
    _currentView = AppView.login;
    _currentTab = MainTab.dashboard;
    notifyListeners();
  }

  static String _nameFromEmail(String email) {
    if (email.isEmpty) return '';
    final local = email.split('@').first;
    // Split on dots/underscores/hyphens and capitalise each part
    return local
        .split(RegExp(r'[._\-]'))
        .where((p) => p.isNotEmpty)
        .map((p) => p[0].toUpperCase() + p.substring(1))
        .join(' ');
  }

  void _startListening() {
    _cancelSubscriptions();
    final uid = _auth.currentUser?.uid;
    if (uid != null) {
      _profileSub = _db.collection('users').doc(uid).snapshots().listen(
        (snap) {
          final d = snap.data() ?? {};
          final authEmail = _auth.currentUser?.email ?? '';

          profileName = (d['name'] as String?)?.trim().isNotEmpty == true
              ? d['name'] as String
              : (_auth.currentUser?.displayName?.trim().isNotEmpty == true
                  ? _auth.currentUser!.displayName!
                  : _nameFromEmail(authEmail));
          profileEmail = (d['email'] as String?)?.trim().isNotEmpty == true
              ? d['email'] as String
              : authEmail;
          profileRole = (d['role'] as String?) ?? '';

          // Seed Firestore on first login so the profile is always persisted
          if (!snap.exists || d['email'] == null) {
            _db.collection('users').doc(uid).set(
              {
                'name': profileName,
                'email': profileEmail,
                'role': profileRole,
              },
              SetOptions(merge: true),
            );
          }

          notifyListeners();
        },
      );
    }
    _customersSub = _userCollection('customers').snapshots().listen(
      (snap) {
        customers = snap.docs.map((d) => Customer.fromFirestore(d)).toList();
        _customersLoaded = true;
        notifyListeners();
        if (_remindersLoaded) _autoGenerateReminders();
      },
      onError: (_) {
        _customersLoaded = true;
        notifyListeners();
      },
    );
    _appointmentsSub = _userCollection('appointments').snapshots().listen(
      (snap) {
        appointments =
            snap.docs.map((d) => Appointment.fromFirestore(d)).toList();
        _appointmentsLoaded = true;
        notifyListeners();
      },
      onError: (_) {
        _appointmentsLoaded = true;
        notifyListeners();
      },
    );
    _invoicesSub = _userCollection('invoices').snapshots().listen(
      (snap) {
        invoices = snap.docs.map((d) => Invoice.fromFirestore(d)).toList();
        _invoicesLoaded = true;
        notifyListeners();
      },
      onError: (_) {
        _invoicesLoaded = true;
        notifyListeners();
      },
    );
    _remindersSub = _userCollection('reminders').snapshots().listen(
      (snap) {
        reminders = snap.docs.map((d) => Reminder.fromFirestore(d)).toList();
        _remindersLoaded = true;
        notifyListeners();
        if (_customersLoaded) _autoGenerateReminders();
      },
      onError: (_) {
        _remindersLoaded = true;
        notifyListeners();
      },
    );
  }

  void _cancelSubscriptions() {
    _profileSub?.cancel();
    _customersSub?.cancel();
    _appointmentsSub?.cancel();
    _invoicesSub?.cancel();
    _remindersSub?.cancel();
  }

  String _authError(String code) {
    switch (code) {
      case 'user-not-found':
        return 'No account found with this email.';
      case 'wrong-password':
      case 'invalid-credential':
        return 'Incorrect email or password.';
      case 'invalid-email':
        return 'Please enter a valid email address.';
      case 'too-many-requests':
        return 'Too many attempts. Please try again later.';
      case 'email-already-in-use':
        return 'An account already exists with this email.';
      case 'weak-password':
        return 'Password must be at least 6 characters.';
      case 'network-request-failed':
        return 'Network error. Check your connection.';
      default:
        return 'Something went wrong. Please try again.';
    }
  }

  @override
  void dispose() {
    _cancelSubscriptions();
    super.dispose();
  }

  // CRUD - Customers
  Future<void> addCustomer(Map<String, dynamic> data) =>
      _userCollection('customers').add(data);

  Future<void> updateCustomer(String id, Map<String, dynamic> data) =>
      _userCollection('customers').doc(id).update(data);

  Future<void> deleteCustomer(String id) =>
      _userCollection('customers').doc(id).delete();

  // CRUD - Appointments
  Future<void> addAppointment(Map<String, dynamic> data) =>
      _userCollection('appointments').add(data);

  Future<void> updateAppointment(String id, Map<String, dynamic> data) =>
      _userCollection('appointments').doc(id).update(data);

  Future<void> deleteAppointment(String id) =>
      _userCollection('appointments').doc(id).delete();

  // CRUD - Invoices
  Future<void> addInvoice(Map<String, dynamic> data) =>
      _userCollection('invoices').add(data);

  Future<void> updateInvoice(String id, Map<String, dynamic> data) =>
      _userCollection('invoices').doc(id).update(data);

  Future<void> deleteInvoice(String id) =>
      _userCollection('invoices').doc(id).delete();

  // CRUD - Reminders
  Future<void> _autoGenerateReminders() async {
    if (_remindersGenerated) return;
    _remindersGenerated = true;

    final fmt = DateFormat('yyyy-MM-dd');
    final ref = _userCollection('reminders');

    for (final customer in customers) {
      // Use lastService date if available, otherwise installDate
      final baseDateStr = customer.lastService.isNotEmpty
          ? customer.lastService
          : customer.installDate;
      if (baseDateStr.isEmpty) continue;

      final baseDate = DateTime.tryParse(baseDateStr);
      if (baseDate == null) continue;

      // Service is due 6 months after last service / install date
      final dueDate = DateTime(
        baseDate.year,
        baseDate.month + 6,
        baseDate.day,
      );

      // Skip if there is already a pending or sent reminder for this customer
      final hasActive = reminders.any((r) =>
          r.customer.toLowerCase() == customer.name.toLowerCase() &&
          (r.status == 'pending' || r.status == 'sent'));
      if (hasActive) continue;

      await ref.add({
        'customer': customer.name,
        'phone': customer.phone,
        'dueDate': fmt.format(dueDate),
        'lastService': baseDateStr,
        'status': 'pending',
        'message':
            'Hi ${customer.name}, your AC (${customer.acBrand} ${customer.acType}) '
            'is due for its 6-month maintenance service. '
            'Please confirm your appointment. - CoolCare AC Services',
      });
    }
  }

  Future<void> addReminder(Map<String, dynamic> data) =>
      _userCollection('reminders').add(data);

  Future<void> updateReminder(String id, Map<String, dynamic> data) =>
      _userCollection('reminders').doc(id).update(data);

  Future<void> deleteReminder(String id) =>
      _userCollection('reminders').doc(id).delete();

  Future<void> sendAllPendingReminders() async {
    final batch = _db.batch();
    final remindersRef = _userCollection('reminders');
    for (final r in reminders.where((r) => r.status == 'pending')) {
      batch.update(remindersRef.doc(r.id), {'status': 'sent'});
    }
    await batch.commit();
  }

  Future<void> updateProfile({
    required String name,
    required String email,
    required String role,
  }) async {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return;
    await _db.collection('users').doc(uid).set(
      {'name': name, 'email': email, 'role': role},
      SetOptions(merge: true),
    );
    if (name.isNotEmpty) await _auth.currentUser?.updateDisplayName(name);
  }

  String nextInvoiceNumber() {
    final year = DateTime.now().year;
    final n = (invoices.length + 1).toString().padLeft(3, '0');
    return 'INV-$year-$n';
  }
}
