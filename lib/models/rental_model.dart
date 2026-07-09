import 'user_model.dart';
import 'playstation_model.dart';
import 'rental_package_model.dart';
import 'game_model.dart';
import 'payment_model.dart';

class RentalModel {
  final int id;
  final String transactionNumber;
  final UserModel? customer;
  final PlaystationModel? playstation;
  final RentalPackageModel? package;
  final int rentDuration;
  final String rentDate;
  final String returnDate;
  final String? actualReturnDate;
  final double totalPrice;
  final double fine;
  final String status; // pending, processed, ongoing, completed, cancelled
  final UserModel? cashier;
  final List<GameModel>? games;
  final PaymentModel? payment;
  final String? createdAt;

  RentalModel({
    required this.id,
    required this.transactionNumber,
    this.customer,
    this.playstation,
    this.package,
    required this.rentDuration,
    required this.rentDate,
    required this.returnDate,
    this.actualReturnDate,
    required this.totalPrice,
    required this.fine,
    required this.status,
    this.cashier,
    this.games,
    this.payment,
    this.createdAt,
  });

  factory RentalModel.fromJson(Map<String, dynamic> json) {
    return RentalModel(
      id: json['id'] as int,
      transactionNumber: json['transaction_number'] as String,
      customer: json['customer'] != null ? UserModel.fromJson(json['customer']) : null,
      playstation: json['playstation'] != null ? PlaystationModel.fromJson(json['playstation']) : null,
      package: json['package'] != null ? RentalPackageModel.fromJson(json['package']) : null,
      rentDuration: json['rent_duration'] as int,
      rentDate: json['rent_date'] as String,
      returnDate: json['return_date'] as String,
      actualReturnDate: json['actual_return_date'] as String?,
      totalPrice: (json['total_price'] as num).toDouble(),
      fine: (json['fine'] as num).toDouble(),
      status: json['status'] as String,
      cashier: json['cashier'] != null ? UserModel.fromJson(json['cashier']) : null,
      games: json['games'] != null 
          ? (json['games'] as List).map((i) => GameModel.fromJson(i)).toList() 
          : null,
      payment: json['payment'] != null ? PaymentModel.fromJson(json['payment']) : null,
      createdAt: json['created_at'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'transaction_number': transactionNumber,
      'customer': customer?.toJson(),
      'playstation': playstation?.toJson(),
      'package': package?.toJson(),
      'rent_duration': rentDuration,
      'rent_date': rentDate,
      'return_date': returnDate,
      'actual_return_date': actualReturnDate,
      'total_price': totalPrice,
      'fine': fine,
      'status': status,
      'cashier': cashier?.toJson(),
      'games': games?.map((i) => i.toJson()).toList(),
      'payment': payment?.toJson(),
      'created_at': createdAt,
    };
  }

  bool get isPending => status == 'pending';
  bool get isProcessed => status == 'processed';
  bool get isOngoing => status == 'ongoing';
  bool get isCompleted => status == 'completed';
  bool get isCancelled => status == 'cancelled';
}
