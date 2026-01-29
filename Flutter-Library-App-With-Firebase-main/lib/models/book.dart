class Book {
  final String id;
  final String title;
  final String author;
  final String description;
  final String categoryId;         
  final double? rating;
  final String? image;
  final bool isAvailable; // new field
  final double price;

  Book({
    required this.id,
    required this.title,
    required this.author,
    required this.description,
    required this.categoryId,
    required this.price, // ⬅⬅⬅ DODANO
    this.rating,
    this.image,
    this.isAvailable = true,
  });


  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'author': author,
      'description': description,
      'categoryId': categoryId,
      'price': price, // ⬅⬅⬅ DODANO
      'rating': rating,
      'image': image,
      'isAvailable': isAvailable,
    };
  }


  factory Book.fromMap(Map<String, dynamic> data, String documentId) {
    return Book(
      id: documentId,
      title: data['title'] ?? '',
      author: data['author'] ?? '',
      description: data['description'] ?? '',
      categoryId: data['categoryId'] ?? '',
      price: (data['price'] ?? 0).toDouble(), // ⬅⬅⬅ DODANO
      rating: data['rating'] != null
          ? (data['rating'] as num).toDouble()
          : null,
      image: data['image'],
      isAvailable: data['isAvailable'] ?? true,
    );
  }

}
