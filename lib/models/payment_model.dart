class PaymentModel {
  final int id;
  final int rentalId;
  final String paymentMethod; // cash, transfer, qris
  final String paymentStatus; // unpaid, dp, paid
  final double amountPaid;
  final String? paymentDate;
  final String? createdAt;

  PaymentModel({
    required this.id,
    required this.rentalId,
    required this.paymentMethod,
    required this.paymentStatus,
    required this.amountPaid,
    this.paymentDate,
    this.createdAt,
  });

  factory PaymentModel.fromJson(Map<String, dynamic> json) {
    return PaymentModel(
      id: json['id'] as int,
      rentalId: json['rental_id'] as int,
      paymentMethod: json['payment_method'] as String,
      paymentStatus: json['payment_status'] as String,
      amountPaid: (json['amount_paid'] as num).toDouble(),
      paymentDate: json['payment_date'] as String?,
      createdAt: json['created_at'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'rental_id': rentalId,
      'payment_method': paymentMethod,
      'payment_status': paymentStatus,
      'amount_paid': amountPaid,
      'payment_date': paymentDate,
      'created_at': createdAt,
    };
  }

  bool get isPaid => paymentStatus == 'paid';
  bool get isDp => paymentStatus == 'dp';
  bool get isUnpaid => paymentStatus == 'unpaid';
}
