class RentalPackageModel {
  final int id;
  final String name;
  final int durationHours;
  final double price;
  final String? description;

  RentalPackageModel({
    required this.id,
    required this.name,
    required this.durationHours,
    required this.price,
    this.description,
  });

  factory RentalPackageModel.fromJson(Map<String, dynamic> json) {
    return RentalPackageModel(
      id: json['id'] as int,
      name: json['name'] as String,
      durationHours: json['duration_hours'] as int,
      price: (json['price'] as num).toDouble(),
      description: json['description'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'duration_hours': durationHours,
      'price': price,
      'description': description,
    };
  }
}
