import 'package:cloud_firestore/cloud_firestore.dart';

class Customer {
  final String id;
  final String name;
  final String phone;
  final String address;
  final String acBrand;
  final String acType;
  final String installDate;
  final String lastService;
  final String status;

  const Customer({
    required this.id,
    required this.name,
    required this.phone,
    required this.address,
    required this.acBrand,
    required this.acType,
    required this.installDate,
    required this.lastService,
    required this.status,
  });

  String get initials =>
      name.split(' ').map((w) => w.isNotEmpty ? w[0] : '').join('');

  factory Customer.fromFirestore(DocumentSnapshot doc) {
    final d = doc.data() as Map<String, dynamic>;
    return Customer(
      id: doc.id,
      name: d['name'] ?? '',
      phone: d['phone'] ?? '',
      address: d['address'] ?? '',
      acBrand: d['acBrand'] ?? '',
      acType: d['acType'] ?? '',
      installDate: d['installDate'] ?? '',
      lastService: d['lastService'] ?? '',
      status: d['status'] ?? '',
    );
  }

  Map<String, dynamic> toFirestore() => {
        'name': name,
        'phone': phone,
        'address': address,
        'acBrand': acBrand,
        'acType': acType,
        'installDate': installDate,
        'lastService': lastService,
        'status': status,
      };
}

class Appointment {
  final String id;
  final String customer;
  final String type;
  final String date;
  final String time;
  final String address;
  final String status;

  const Appointment({
    required this.id,
    required this.customer,
    required this.type,
    required this.date,
    required this.time,
    required this.address,
    required this.status,
  });

  factory Appointment.fromFirestore(DocumentSnapshot doc) {
    final d = doc.data() as Map<String, dynamic>;
    return Appointment(
      id: doc.id,
      customer: d['customer'] ?? '',
      type: d['type'] ?? '',
      date: d['date'] ?? '',
      time: d['time'] ?? '',
      address: d['address'] ?? '',
      status: d['status'] ?? '',
    );
  }

  Map<String, dynamic> toFirestore() => {
        'customer': customer,
        'type': type,
        'date': date,
        'time': time,
        'address': address,
        'status': status,
      };
}

class InvoiceItem {
  final String description;
  final int quantity;
  final double rate;
  final double amount;

  const InvoiceItem({
    required this.description,
    required this.quantity,
    required this.rate,
    required this.amount,
  });

  factory InvoiceItem.fromMap(Map<String, dynamic> d) => InvoiceItem(
        description: d['description'] ?? '',
        quantity: (d['quantity'] as num?)?.toInt() ?? 0,
        rate: (d['rate'] as num?)?.toDouble() ?? 0,
        amount: (d['amount'] as num?)?.toDouble() ?? 0,
      );

  Map<String, dynamic> toMap() => {
        'description': description,
        'quantity': quantity,
        'rate': rate,
        'amount': amount,
      };
}

class Invoice {
  final String id;
  final String invoiceNumber;
  final String customer;
  final String date;
  final String service;
  final double amount;
  final double gst;
  final double total;
  final String status;
  final List<InvoiceItem> items;

  const Invoice({
    required this.id,
    required this.invoiceNumber,
    required this.customer,
    required this.date,
    required this.service,
    required this.amount,
    required this.gst,
    required this.total,
    required this.status,
    required this.items,
  });

  factory Invoice.fromFirestore(DocumentSnapshot doc) {
    final d = doc.data() as Map<String, dynamic>;
    final rawItems = d['items'] as List<dynamic>? ?? [];
    return Invoice(
      id: doc.id,
      invoiceNumber: d['invoiceNumber'] ?? '',
      customer: d['customer'] ?? '',
      date: d['date'] ?? '',
      service: d['service'] ?? '',
      amount: (d['amount'] as num?)?.toDouble() ?? 0,
      gst: (d['gst'] as num?)?.toDouble() ?? 0,
      total: (d['total'] as num?)?.toDouble() ?? 0,
      status: d['status'] ?? '',
      items: rawItems
          .map((i) => InvoiceItem.fromMap(i as Map<String, dynamic>))
          .toList(),
    );
  }

  Map<String, dynamic> toFirestore() => {
        'invoiceNumber': invoiceNumber,
        'customer': customer,
        'date': date,
        'service': service,
        'amount': amount,
        'gst': gst,
        'total': total,
        'status': status,
        'items': items.map((i) => i.toMap()).toList(),
      };
}

class Reminder {
  final String id;
  final String customer;
  final String phone;
  final String dueDate;
  final String lastService;
  final String status;
  final String message;

  const Reminder({
    required this.id,
    required this.customer,
    required this.phone,
    required this.dueDate,
    required this.lastService,
    required this.status,
    required this.message,
  });

  factory Reminder.fromFirestore(DocumentSnapshot doc) {
    final d = doc.data() as Map<String, dynamic>;
    return Reminder(
      id: doc.id,
      customer: d['customer'] ?? '',
      phone: d['phone'] ?? '',
      dueDate: d['dueDate'] ?? '',
      lastService: d['lastService'] ?? '',
      status: d['status'] ?? '',
      message: d['message'] ?? '',
    );
  }

  Map<String, dynamic> toFirestore() => {
        'customer': customer,
        'phone': phone,
        'dueDate': dueDate,
        'lastService': lastService,
        'status': status,
        'message': message,
      };
}

class RevenueData {
  final String month;
  final double revenue;
  final int services;
  final int customers;

  const RevenueData({
    required this.month,
    required this.revenue,
    required this.services,
    this.customers = 0,
  });
}

class TechnicianData {
  final String name;
  final int services;
  final double revenue;
  final double rating;

  const TechnicianData({
    required this.name,
    required this.services,
    required this.revenue,
    required this.rating,
  });

  String get initials =>
      name.split(' ').map((w) => w.isNotEmpty ? w[0] : '').join('');
}

class RecentCustomerActivity {
  final String id;
  final String name;
  final String phone;
  final String address;
  final String service;
  final String date;
  final String status;

  const RecentCustomerActivity({
    required this.id,
    required this.name,
    required this.phone,
    required this.address,
    required this.service,
    required this.date,
    required this.status,
  });

  String get initials =>
      name.split(' ').map((w) => w.isNotEmpty ? w[0] : '').join('');
}
