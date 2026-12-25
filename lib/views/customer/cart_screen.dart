import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_strings.dart';
import '../../core/theme/kitabi_typography.dart';
import '../../models/cart_item_model.dart';

class CartScreen extends StatefulWidget {
  final List<CartItemModel> cartItems;
  final ValueChanged<CartItemModel> onRemove;
  final VoidCallback onContinueOrder;

  const CartScreen({
    super.key,
    required this.cartItems,
    required this.onRemove,
    required this.onContinueOrder,
  });

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  @override
  Widget build(BuildContext context) {
    return KitabiTypography(
      builder: _buildWithKitabiTypography,
    );
  }

  Widget _buildWithKitabiTypography(BuildContext context) {
    final totalPrice = widget.cartItems.fold<double>(
      0,
      (sum, item) => sum + item.totalPrice,
    );

    return Directionality(
      textDirection: AppStrings.textDirection,

      child: Scaffold(
        backgroundColor: AppColors.background,

        // ================= HEADER =================

        appBar: AppBar(
          title: Text(
            AppStrings.cart,

            style: TextStyle(
              color: const Color(0xFFF8EBD9),
              fontFamily: KitabiTypography.headingFamily,
              fontFamilyFallback:
                  KitabiTypography.headingFallback,
              fontSize: 22,
              fontWeight: FontWeight.w700,
            ),
          ),

          backgroundColor: AppColors.darkBurgundy,

          foregroundColor: const Color(0xFFF8EBD9),

          surfaceTintColor: Colors.transparent,

          elevation: 0,

          scrolledUnderElevation: 0,

          centerTitle: true,

          iconTheme: const IconThemeData(
            color: Color(0xFFF8EBD9),
            size: 24,
          ),
        ),

        // ================= CART CONTENT =================

        body: widget.cartItems.isEmpty
            ? Center(
                child: Text(
                  AppStrings.emptyCart,

                  style:
                      Theme.of(context).textTheme.titleLarge,
                ),
              )
            : Column(
                children: [
                  Expanded(
                    child: ListView.builder(
                      padding: const EdgeInsets.all(16),

                      itemCount: widget.cartItems.length,

                      itemBuilder: (context, index) {
                        final item = widget.cartItems[index];
                        final book = item.book;

                        return Card(
                          color: AppColors.surface,

                          margin: const EdgeInsets.only(
                            bottom: 12,
                          ),

                          child: Padding(
                            padding: const EdgeInsets.all(12),

                            child: Row(
                              children: [
                                // Book cover

                                SizedBox(
                                  width: 75,

                                  height: 100,

                                  child: book.image != null
                                      ? Image.asset(
                                          book.image!,

                                          fit: BoxFit.contain,

                                          errorBuilder: (_, __, ___) =>
                                              const Icon(
                                            Icons.auto_stories,
                                            size: 40,
                                            color: AppColors.primary,
                                          ),
                                        )
                                      : const Icon(
                                          Icons.auto_stories,
                                          size: 40,
                                          color: AppColors.primary,
                                        ),
                                ),

                                const SizedBox(width: 12),

                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,

                                    children: [
                                      Text(
                                        book.name,

                                        style: Theme.of(context)
                                            .textTheme
                                            .titleMedium,
                                      ),

                                      const SizedBox(height: 5),

                                      Text(book.author),

                                      const SizedBox(height: 8),

                                      Text(
                                        '${AppStrings.quantity}: ${item.quantity}',
                                      ),

                                      const SizedBox(height: 5),

                                      Text(
                                        item.totalPrice
                                            .toStringAsFixed(2),

                                        style: const TextStyle(
                                          color: AppColors.primary,

                                          fontWeight:
                                              FontWeight.bold,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),

                                // Remove book

                                IconButton(
                                  onPressed: () {
                                    setState(() {
                                      widget.onRemove(item);
                                    });
                                  },

                                  icon: const Icon(
                                    Icons.delete_outline,

                                    color: AppColors.primary,
                                  ),

                                  tooltip:
                                      AppStrings.removeFromCart,
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),

                  // ================= TOTAL =================

                  Container(
                    width: double.infinity,

                    padding: const EdgeInsets.all(20),

                    color: AppColors.surface,

                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment:
                              MainAxisAlignment.spaceBetween,

                          children: [
                            Text(
                              AppStrings.total,

                              style: Theme.of(context)
                                  .textTheme
                                  .titleLarge,
                            ),

                            Text(
                              totalPrice.toStringAsFixed(2),

                              style: const TextStyle(
                                color: AppColors.primary,
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 15),

                        SizedBox(
                          width: double.infinity,

                          child: ElevatedButton(
                            onPressed: widget.onContinueOrder,

                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.primary,

                              foregroundColor: AppColors.textOnDark,

                              padding: const EdgeInsets.all(15),
                            ),

                            child: Text(
                              AppStrings.continueOrder,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}