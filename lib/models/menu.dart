class MenuCategory {
  final String categoryId;
  final String name;
  final String? description;
  final String? imageUrl;
  final List<MenuItem> items;

  const MenuCategory({
    required this.categoryId,
    required this.name,
    this.description,
    this.imageUrl,
    this.items = const [],
  });

  factory MenuCategory.fromJson(Map<String, dynamic> j) => MenuCategory(
    categoryId:  j['category_id']?.toString() ?? '',
    name:        j['name'] ?? '',
    description: j['description'],
    imageUrl:    j['image_url'],
    items:       (j['items'] as List? ?? []).map((i) => MenuItem.fromJson(i)).toList(),
  );
}

class MenuItem {
  final String itemId;
  final String name;
  final String? description;
  final double price;
  final String? imageUrl;
  final bool isVeg;
  final bool isFeatured;
  final String? categoryId;

  const MenuItem({
    required this.itemId,
    required this.name,
    this.description,
    required this.price,
    this.imageUrl,
    this.isVeg = true,
    this.isFeatured = false,
    this.categoryId,
  });

  factory MenuItem.fromJson(Map<String, dynamic> j) => MenuItem(
    itemId:      j['item_id']?.toString() ?? '',
    name:        j['name'] ?? '',
    description: j['description'],
    price:       double.tryParse(j['price'].toString()) ?? 0.0,
    imageUrl:    j['image_url'],
    isVeg:       j['is_veg'] ?? true,
    isFeatured:  j['is_featured'] ?? false,
    categoryId:  j['category_id']?.toString(),
  );
}

class CartItem {
  final MenuItem item;
  int quantity;
  String? specialNote;

  CartItem({required this.item, this.quantity = 1, this.specialNote});

  double get totalPrice => item.price * quantity;

  Map<String, dynamic> toOrderJson() => {
    'item_id':  item.itemId,
    'quantity': quantity,
  };
}
