class GameModel {
  final int id;
  final String name;
  final String genre;
  final String? cover;
  final String? coverUrl;
  final double additionalPrice;
  final String status; // active, inactive

  GameModel({
    required this.id,
    required this.name,
    required this.genre,
    this.cover,
    this.coverUrl,
    required this.additionalPrice,
    required this.status,
  });

  factory GameModel.fromJson(Map<String, dynamic> json) {
    return GameModel(
      id: json['id'] as int,
      name: json['name'] as String,
      genre: json['genre'] as String,
      cover: json['cover'] as String?,
      coverUrl: json['cover_url'] as String?,
      additionalPrice: (json['additional_price'] as num).toDouble(),
      status: json['status'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'genre': genre,
      'cover': cover,
      'cover_url': coverUrl,
      'additional_price': additionalPrice,
      'status': status,
    };
  }

  bool get isActive => status == 'active';
}
