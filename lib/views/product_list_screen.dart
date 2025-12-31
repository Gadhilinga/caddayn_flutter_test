import 'package:flutter/material.dart';

import 'package:provider/provider.dart';
import '../common_widgets/common_text_widget.dart';
import '../models/producet_list_model.dart';
import 'product_controller.dart';
import 'product_details_screen.dart';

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

    return Scaffold(
      appBar: AppBar(title: const Text('Products')),
      body: productController.loading
          ? const Center(
              child: CircularProgressIndicator(),
            )
          : ListView.builder(
              itemCount: productController.products.length,
              itemBuilder: (context, index) {
                final product = productController.products[index];
                return InkWell(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => ProductDetailsScreen(
                          prductId: product.id ?? 0,
                        ),
                      ),
                    );
                  },
                  child: productContainer(product),
                );
              },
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
