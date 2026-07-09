class PlaystationModel {
  final int id;
  final String name;
  final String number;
  final String type;
  final String condition;
  final double pricePerHour;
  final String status; // available, rented, maintenance

  PlaystationModel({
    required this.id,
    required this.name,
    required this.number,
    required this.type,
    required this.condition,
    required this.pricePerHour,
    required this.status,
  });

  factory PlaystationModel.fromJson(Map<String, dynamic> json) {
    return PlaystationModel(
      id: json['id'] as int,
      name: json['name'] as String,
      number: json['number'] as String,
      type: json['type'] as String,
      condition: json['condition'] as String,
      pricePerHour: (json['price_per_hour'] as num).toDouble(),
      status: json['status'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'number': number,
      'type': type,
      'condition': condition,
      'price_per_hour': pricePerHour,
      'status': status,
    };
  }

  bool get isAvailable => status == 'available';
  bool get isRented => status == 'rented';
  bool get isMaintenance => status == 'maintenance';
}
