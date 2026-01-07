import 'package:flutter/material.dart';
import 'package:products/common_widgets/common_text_widget.dart';
import 'package:provider/provider.dart';
import 'product_controller.dart';
import 'theme_controller.dart';

class CartScreen extends StatefulWidget {
  const CartScreen({super.key});

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  @override
  Widget build(BuildContext context) {
    final cart = Provider.of<ProductController>(context);
    final themeController = Provider.of<ThemeController>(context);
    return Scaffold(
      appBar: AppBar(
        title: CommonTextWidget(
          color: themeController.isDarkMode ? Colors.white : Colors.black,
          text: 'Cart',
        ),
      ),
      body: cart.cartItems.isEmpty
          ? Center(
              child: CommonTextWidget(
                text: 'Cart is empty',
                fontSize: 15,
                fontWeight: FontWeight.w500,
                color: themeController.isDarkMode ? Colors.white : Colors.black,
              ),
            )
          : Column(
              children: [
                Expanded(
                  child: ListView.builder(
                    itemCount: cart.cartItems.length,
                    itemBuilder: (context, index) {
                      final item = cart.cartItems[index];
                      return Container(
                        decoration: const BoxDecoration(
                          border: Border(
                            bottom: BorderSide(
                              color: Colors.grey,
                              width: 1,
                            ),
                          ),
                        ),
                        child: cartItem(
                          item,
                          cart,
                          themeController,
                        ),
                      );
                    },
                  ),
                ),
                price(
                  context,
                  cart,
                  themeController,
                ),
              ],
            ),
    );
  }

  Widget cartItem(CartItem item, ProductController cart, themeController) {
    return ListTile(
      leading: Image.network(
        item.product.image ?? '',
        width: 40,
        errorBuilder: (_, __, ___) => const Icon(Icons.image),
      ),
      title: CommonTextWidget(
        text: item.product.title ?? '',
        fontSize: 15,
        fontWeight: FontWeight.w500,
        color: themeController.isDarkMode ? Colors.white : Colors.black,
      ),
      subtitle: CommonTextWidget(
        text: "\$${item.product.price}",
        fontSize: 16,
        fontWeight: FontWeight.w500,
        color: themeController.isDarkMode ? Colors.white : Colors.black,
      ),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            icon: const Icon(Icons.remove),
            onPressed: () => cart.decreaseQty(item),
          ),
          CommonTextWidget(
            text: item.quantity.toString(),
            fontWeight: FontWeight.bold,
            color: themeController.isDarkMode ? Colors.white : Colors.black,
          ),
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () => cart.increaseQty(item),
          ),
        ],
      ),
    );
  }

  Widget price(BuildContext context, ProductController cart, themeController) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        border: const Border(
          top: BorderSide(
            color: Colors.grey,
            width: 1,
          ),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          CommonTextWidget(
            text: 'Total',
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: themeController.isDarkMode ? Colors.white : Colors.black,
          ),
          CommonTextWidget(
            text: '\$${cart.totalPrice.toStringAsFixed(2)}',
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Colors.green,
          ),
        ],
      ),
    );
  }
}
