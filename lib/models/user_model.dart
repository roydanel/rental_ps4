class UserModel {
  final int id;
  final String name;
  final String email;
  final String? phone;
  final String? address;
  final String role; // admin, cashier, customer

  UserModel({
    required this.id,
    required this.name,
    required this.email,
    this.phone,
    this.address,
    required this.role,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] as int,
      name: json['name'] as String,
      email: json['email'] as String,
      phone: json['phone'] as String?,
      address: json['address'] as String?,
      role: json['role'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'phone': phone,
      'address': address,
      'role': role,
    };
  }

  bool get isAdmin => role == 'admin';
  bool get isCashier => role == 'cashier';
  bool get isCustomer => role == 'customer';
}
