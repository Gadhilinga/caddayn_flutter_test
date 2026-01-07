import 'package:hive/hive.dart';

@HiveType(typeId: 0)
class CartItemHive {
  @HiveField(0)
  int productId;

  @HiveField(1)
  String title;

  @HiveField(2)
  String image;

  @HiveField(3)
  double price;

  @HiveField(4)
  int quantity;

  CartItemHive({
    required this.productId,
    required this.title,
    required this.image,
    required this.price,
    required this.quantity,
  });
}
