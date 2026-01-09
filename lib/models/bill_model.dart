/// Represents a line item in an invoice
class LineItem {
  final String description;
  final String hsnSacCode;
  final double quantity;
  final double rate;
  final double amount;

  LineItem({
    required this.description,
    this.hsnSacCode = '',
    required this.quantity,
    required this.rate,
    required this.amount,
  });

  Map<String, dynamic> toMap() => {
        'description': description,
        'hsnSacCode': hsnSacCode,
        'quantity': quantity,
        'rate': rate,
        'amount': amount,
      };

  factory LineItem.fromMap(Map map) => LineItem(
        description: map['description'] ?? '',
        hsnSacCode: map['hsnSacCode'] ?? '',
        quantity: (map['quantity'] as num?)?.toDouble() ?? 0.0,
        rate: (map['rate'] as num?)?.toDouble() ?? 0.0,
        amount: (map['amount'] as num?)?.toDouble() ?? 0.0,
      );
}

/// Invoice model (No GST calculations)
class BillModel {
  final String id;
  final String template; // 'SAI_LIGHTING' or 'YASHI_DECORS'
  final DateTime createdAt;

  // Invoice metadata
  final int invoiceNumber; // Sequential, persisted
  final DateTime invoiceDate;

  // Customer details
  final String customerName;
  final String customerAddress;

  // Line items
  final List<LineItem> lineItems;

  // Total amount (sum of all line items)
  final double totalAmount;

  // PDF storage
  final String? pdfPath;

  // Flag for soft delete
  final bool isDeleted;

  BillModel({
    required this.id,
    required this.template,
    required this.createdAt,
    required this.invoiceNumber,
    required this.invoiceDate,
    required this.customerName,
    this.customerAddress = '',
    required this.lineItems,
    required this.totalAmount,
    this.pdfPath,
    this.isDeleted = false,
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'template': template,
        'createdAt': createdAt.toIso8601String(),
        'invoiceNumber': invoiceNumber,
        'invoiceDate': invoiceDate.toIso8601String(),
        'customerName': customerName,
        'customerAddress': customerAddress,
        'lineItems': lineItems.map((e) => e.toMap()).toList(),
        'totalAmount': totalAmount,
        'pdfPath': pdfPath,
        'isDeleted': isDeleted,
      };

  factory BillModel.fromMap(Map map) {
    final rawItems = map['lineItems'] as List? ?? [];
    return BillModel(
      id: map['id'] ?? '',
      template: map['template'] ?? 'YASHI_DECORS',
      createdAt: DateTime.tryParse(map['createdAt'] ?? '') ?? DateTime.now(),
      invoiceNumber: map['invoiceNumber'] ?? 1,
      invoiceDate:
          DateTime.tryParse(map['invoiceDate'] ?? '') ?? DateTime.now(),
      customerName: map['customerName'] ?? '',
      customerAddress: map['customerAddress'] ?? '',
      lineItems: rawItems.map((e) => LineItem.fromMap(Map.from(e))).toList(),
      totalAmount: (map['totalAmount'] as num?)?.toDouble() ?? 0.0,
      pdfPath: map['pdfPath'],
      isDeleted: map['isDeleted'] ?? false,
    );
  }

  /// Creates a copy with updated fields
  BillModel copyWith({
    String? id,
    String? template,
    DateTime? createdAt,
    int? invoiceNumber,
    DateTime? invoiceDate,
    String? customerName,
    String? customerAddress,
    List<LineItem>? lineItems,
    double? totalAmount,
    String? pdfPath,
    bool? isDeleted,
  }) {
    return BillModel(
      id: id ?? this.id,
      template: template ?? this.template,
      createdAt: createdAt ?? this.createdAt,
      invoiceNumber: invoiceNumber ?? this.invoiceNumber,
      invoiceDate: invoiceDate ?? this.invoiceDate,
      customerName: customerName ?? this.customerName,
      customerAddress: customerAddress ?? this.customerAddress,
      lineItems: lineItems ?? this.lineItems,
      totalAmount: totalAmount ?? this.totalAmount,
      pdfPath: pdfPath ?? this.pdfPath,
      isDeleted: isDeleted ?? this.isDeleted,
    );
  }
}
