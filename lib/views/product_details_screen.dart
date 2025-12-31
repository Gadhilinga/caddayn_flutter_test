import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../common_widgets/common_text_widget.dart';
import 'product_controller.dart';

class ProductDetailsScreen extends StatefulWidget {
  final int prductId;
  const ProductDetailsScreen({super.key, required this.prductId});

  @override
  State<ProductDetailsScreen> createState() => _ProductDetailsScreenState();
}

class _ProductDetailsScreenState extends State<ProductDetailsScreen> {
  @override
  void initState() {
    super.initState();

    // Fetch product details when screen loads
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<ProductController>(context, listen: false).getProductDetailsListAPIFunction(widget.prductId);
    });
  }

  @override
  Widget build(BuildContext context) {
    final productController = Provider.of<ProductController>(context);

    return Scaffold(
      appBar: AppBar(
        title: const CommonTextWidget(
          text: 'Product Details',
        ),
      ),
      body: productController.isDetailsLoad
          ? const Center(
              child: CircularProgressIndicator(
                color: Colors.black,
              ),
            )
          : productController.productDetailsList.isEmpty
              ? const Center(
                  child: CommonTextWidget(
                    text: 'No details found',
                  ),
                )
              : SingleChildScrollView(
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        image(productController),
                        const SizedBox(height: 16),
                        productDetailesTitle(productController),
                        const SizedBox(height: 8),
                        productDetailesPrice(productController),
                        const SizedBox(height: 12),
                        productDetailesDescription(productController),
                      ],
                    ),
                  ),
                ),
    );
  }

  Widget productDetailesDescription(ProductController productController) {
    return CommonTextWidget(
      text: productController.productDetailsList[0].description ?? '',
      fontSize: 15,
      fontWeight: FontWeight.w400,
    );
  }

  Widget productDetailesPrice(ProductController productController) {
    return CommonTextWidget(
      text: "\$${productController.productDetailsList[0].price?.toString() ?? ''}",
      fontSize: 18,
      fontWeight: FontWeight.w600,
      color: Colors.black,
    );
  }

  Widget productDetailesTitle(ProductController productController) {
    return CommonTextWidget(
      text: productController.productDetailsList[0].title ?? '',
      fontWeight: FontWeight.w600,
      fontSize: 16,
    );
  }

  Widget image(ProductController productController) {
    return Center(
      child: Image.network(
        productController.productDetailsList[0].image ?? '',
        height: 300,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) => const Icon(Icons.image_not_supported, size: 100),
      ),
    );
  }
}
