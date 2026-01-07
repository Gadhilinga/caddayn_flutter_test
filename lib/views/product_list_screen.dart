import 'package:flutter/material.dart';

import 'package:provider/provider.dart';
import '../common_widgets/common_text_widget.dart';
import '../models/producet_list_model.dart';
import 'add_to_cart_screen.dart';
import 'product_controller.dart';
import 'theme_controller.dart';

class ProductListScreen extends StatefulWidget {
  const ProductListScreen({super.key});

  @override
  State<ProductListScreen> createState() => _ProductListScreenState();
}

class _ProductListScreenState extends State<ProductListScreen> {
  @override
  void initState() {
    super.initState();

    // Fetch products automatically when screen loads
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<ProductController>(context, listen: false).getProductListAPIFunction();
    });
  }

  @override
  Widget build(BuildContext context) {
    final productController = Provider.of<ProductController>(context);
    final themeController = Provider.of<ThemeController>(context);
    return Scaffold(
      appBar: AppBar(
        title: CommonTextWidget(
          text: 'Products',
          color: themeController.isDarkMode ? Colors.white : Colors.black,
        ),
        actions: [
          addToCartIcon(),
          dartkMood(),
        ],
      ),
      body: Column(
        children: [
          Row(
            children: [
              searchField(context),
              sorting(context),
            ],
          ),
          Expanded(
            child: productController.loading
                ? const Center(
                    child: CircularProgressIndicator(),
                  )
                : productController.isDisplayListEmpty
                    ? Center(
                        child: CommonTextWidget(
                          text: 'No products found',
                          fontSize: 15,
                          fontWeight: FontWeight.w500,
                          color: themeController.isDarkMode ? Colors.white : Colors.black,
                        ),
                      )
                    : ListView.builder(
                        itemCount: productController.displayProducts.length,
                        itemBuilder: (context, index) {
                          final product = productController.displayProducts[index];
                          return InkWell(
                            onTap: () {
                              Provider.of<ProductController>(context, listen: false).addToCart(product);
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  duration: Duration(seconds: 1),
                                  content: CommonTextWidget(text: 'Added to cart'),
                                ),
                              );
                            },
                            child: productContainer(product),
                          );
                        },
                      ),
          )
        ],
      ),
    );
  }

  Widget dartkMood() {
    return Consumer<ThemeController>(
      builder: (context, themeController, _) {
        return Transform.scale(
          scale: 0.8,
          child: Switch(
            activeColor: Colors.green,
            inactiveThumbColor: Colors.grey,
            value: themeController.isDarkMode,
            onChanged: themeController.toggleTheme,
          ),
        );
      },
    );
  }

  Widget addToCartIcon() {
    return Consumer<ProductController>(
      builder: (context, cartController, _) {
        return Stack(
          alignment: Alignment.topRight,
          children: [
            IconButton(
              icon: const Icon(Icons.shopping_cart),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const CartScreen()),
                );
              },
            ),
            if (cartController.cartCount > 0) ...[
              cartCount(cartController),
            ]
          ],
        );
      },
    );
  }

  Widget sorting(BuildContext context) {
    return PopupMenuButton<String>(
      tooltip: '',
      offset: const Offset(0, 10),
      padding: EdgeInsets.zero,
      color: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      constraints: const BoxConstraints(maxWidth: 500),
      position: PopupMenuPosition.under,
      icon: const Icon(Icons.sort),
      onSelected: (value) {
        final controller = Provider.of<ProductController>(context, listen: false);

        if (value == 'all') {
          controller.resetSorting();
        } else if (value == 'low') {
          controller.sortByLowPrice();
        } else if (value == 'high') {
          controller.sortByHighPrice();
        }
      },
      itemBuilder: (context) => [
        const PopupMenuItem(
          height: 30,
          value: 'all',
          child: CommonTextWidget(text: 'All'),
        ),
        const PopupMenuItem(
          height: 30,
          value: 'low',
          child: CommonTextWidget(text: 'Price: Low to High'),
        ),
        const PopupMenuItem(
          height: 30,
          value: 'high',
          child: CommonTextWidget(text: 'Price: High to Low'),
        ),
      ],
    );
  }

  Widget searchField(BuildContext context) {
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.all(8.0),
        child: TextField(
          decoration: InputDecoration(
            hintText: 'Search products',
            prefixIcon: const Icon(Icons.search),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
          onChanged: (value) {
            Provider.of<ProductController>(context, listen: false).searchProducts(value);
          },
        ),
      ),
    );
  }

  Widget cartCount(ProductController cartController) {
    return Positioned(
      right: 6,
      top: 6,
      child: Container(
        padding: const EdgeInsets.all(4),
        decoration: const BoxDecoration(
          color: Colors.red,
          shape: BoxShape.circle,
        ),
        child: CommonTextWidget(
          text: cartController.cartCount.toString(),
          color: Colors.white,
          fontSize: 10,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget productContainer(GetAllProductModel product) {
    return Container(
      margin: const EdgeInsets.all(6),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(5),
        color: const Color.fromARGB(255, 228, 227, 227),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          image(product),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                productTitle(product),
                const SizedBox(height: 4),
                productPrice(product),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget productPrice(GetAllProductModel product) {
    return CommonTextWidget(
      text: "\$${product.price}",
      fontSize: 14,
      color: const Color.fromARGB(255, 126, 126, 126),
    );
  }

  Widget productTitle(GetAllProductModel product) {
    return CommonTextWidget(
      text: '${product.title}',
      fontWeight: FontWeight.bold,
      fontSize: 16,
      maxLines: 2,
    );
  }

  Widget image(GetAllProductModel product) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(5),
      child: Image.network(
        '${product.image}',
        height: 60,
        width: 60,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) => const SizedBox(
          height: 60,
          width: 60,
          child: Icon(Icons.image_not_supported),
        ),
      ),
    );
  }
}
