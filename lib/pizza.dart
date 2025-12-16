class Pizza {
  final int id;
  final String name;
  final String description;
  final double price;
  final String category;

  Pizza({required this.id, required this.name, required this.description, required this.price, required this.category});

  factory Pizza.fromJson(Map<String, dynamic> json) {
    return Pizza(
      id: json['id'],
      name: json['name'],
      description: json['description'],
      price: json['price'].toDouble(),
      category: json['category'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'price': price,
      'category': category,
    };
  }
}