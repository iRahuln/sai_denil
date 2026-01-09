class BillModel {
  final String id;
  final String stallNumber;
  final String itemType;
  final double price;
  final String template; // one of 4 templates
  final DateTime createdAt;

  // New fields for Bill 1
  final int quantity;
  final int days;
  final String venue;
  final DateTime programDate;
  final String invoiceNo;
  final String? pdfPath; // local path to saved PDF

  BillModel({
    required this.id,
    required this.stallNumber,
    required this.itemType,
    required this.price,
    required this.template,
    required this.createdAt,
    this.quantity = 1,
    this.days = 1,
    this.venue = '',
    DateTime? programDate,
    this.invoiceNo = '',
    this.pdfPath,
  }) : programDate = programDate ?? DateTime.now();

  Map<String, dynamic> toMap() => {
        'id': id,
        'stallNumber': stallNumber,
        'itemType': itemType,
        'price': price,
        'template': template,
        'createdAt': createdAt.toIso8601String(),
        'quantity': quantity,
        'days': days,
        'venue': venue,
        'programDate': programDate.toIso8601String(),
        'invoiceNo': invoiceNo,
        'pdfPath': pdfPath,
      };

  factory BillModel.fromMap(Map map) => BillModel(
        id: map['id'],
        stallNumber: map['stallNumber'],
        itemType: map['itemType'],
        price: (map['price'] as num).toDouble(),
        template: map['template'],
        createdAt: DateTime.parse(map['createdAt']),
        quantity: map['quantity'] ?? 1,
        days: map['days'] ?? 1,
        venue: map['venue'] ?? '',
        programDate: DateTime.tryParse(map['programDate'] ?? '') ?? DateTime.now(),
        invoiceNo: map['invoiceNo'] ?? '',
        pdfPath: map['pdfPath'],
      );
}
