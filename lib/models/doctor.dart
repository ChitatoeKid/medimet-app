class Doctor {
  final String id;
  final String name;
  final String specialty;
  final String availableTime;
  final double rating;
  final int price;
  final String? photoAsset;

  Doctor({
    required this.id,
    required this.name,
    required this.specialty,
    required this.availableTime,
    this.rating = 4.5,
    this.price = 150,
    this.photoAsset,
  });

  factory Doctor.fromMap(String id, Map<String, dynamic> data) => Doctor(
        id: id,
        name: data['name'] ?? '',
        specialty: data['specialty'] ?? '',
        availableTime: data['availableTime'] ?? '',
        rating: (data['rating'] ?? 4.5).toDouble(),
        price: (data['price'] ?? 150).toInt(),
        photoAsset: data['photoAsset'],
      );

  Map<String, dynamic> toMap() => {
        'name': name,
        'specialty': specialty,
        'availableTime': availableTime,
        'rating': rating,
        'price': price,
        if (photoAsset != null) 'photoAsset': photoAsset,
      };
}
