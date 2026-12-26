import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_strings.dart';
import '../../models/book_model.dart';

class BookDetailsScreen extends StatefulWidget {
  final BookModel book;
  final VoidCallback? onLoginRequired;

  const BookDetailsScreen({
    super.key,
    required this.book,
    this.onLoginRequired,
  });

  @override
  State<BookDetailsScreen> createState() =>
      _BookDetailsScreenState();
}

class _BookDetailsScreenState
    extends State<BookDetailsScreen> {
  int selectedQuantity = 1;

  double get totalPrice {
    return widget.book.price * selectedQuantity;
  }

  void increaseQuantity() {
    if (selectedQuantity < widget.book.quantity) {
      setState(() {
        selectedQuantity++;
      });
    }
  }

  void decreaseQuantity() {
    if (selectedQuantity > 1) {
      setState(() {
        selectedQuantity--;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final book = widget.book;

    return Directionality(
      textDirection: AppStrings.textDirection,
      child: Scaffold(
        backgroundColor: AppColors.background,

        appBar: AppBar(
          title: Text(AppStrings.bookDetails),
          backgroundColor: AppColors.primary,
          iconTheme: const IconThemeData(
            color: AppColors.textOnDark,
          ),
        ),

        body: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  height: 260,
                  width: 190,
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: book.image != null
                        ? Image.asset(
                            book.image!,
                            fit: BoxFit.contain,
                            errorBuilder:
                                (context, error, stackTrace) {
                              return const Icon(
                                Icons.auto_stories_rounded,
                                size: 100,
                                color: AppColors.primary,
                              );
                            },
                          )
                        : const Icon(
                            Icons.auto_stories_rounded,
                            size: 100,
                            color: AppColors.primary,
                          ),
                  ),
                ),
              ),

              const SizedBox(height: 24),

              Text(
                book.name,
                style: Theme.of(context)
                    .textTheme
                    .headlineMedium,
              ),

              const SizedBox(height: 6),

              Text(
                book.author,
                style: Theme.of(context)
                    .textTheme
                    .bodyLarge
                    ?.copyWith(
                      color: AppColors.textSecondary,
                    ),
              ),

              const SizedBox(height: 12),

              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  book.category.name,
                  style: const TextStyle(
                    color: AppColors.primary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),

              const SizedBox(height: 20),

              Row(
                children: [
                  Expanded(
                    child: buildInfoCard(
                      icon: Icons.payments_outlined,
                      label: AppStrings.unitPrice,
                      value: book.price.toStringAsFixed(2),
                      valueColor: AppColors.primary,
                    ),
                  ),

                  const SizedBox(width: 8),

                  Expanded(
                    child: buildInfoCard(
                      icon: Icons.library_books_outlined,
                      label: AppStrings.availableQuantity,
                      value: '${book.quantity}',
                      valueColor: book.isAvailable
                          ? AppColors.statusReceived
                          : AppColors.statusUnpaid,
                    ),
                  ),

                  const SizedBox(width: 8),

                  Expanded(
                    child: buildInfoCard(
                      icon: Icons.menu_book_outlined,
                      label: AppStrings.pages,
                      value: '${book.pages}',
                      valueColor: AppColors.primary,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 24),

              Text(
                AppStrings.description,
                style: Theme.of(context)
                    .textTheme
                    .titleLarge,
              ),

              const SizedBox(height: 10),

              Text(
                book.description ??
                    AppStrings.noDescription,
                style: Theme.of(context)
                    .textTheme
                    .bodyMedium
                    ?.copyWith(height: 1.8),
              ),

              const SizedBox(height: 24),

              const Divider(),

              const SizedBox(height: 20),

              Row(
                mainAxisAlignment:
                    MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    AppStrings.requestedQuantity,
                    style: Theme.of(context)
                        .textTheme
                        .titleMedium,
                  ),

                  buildQuantitySelector(),
                ],
              ),

              const SizedBox(height: 20),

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
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),

        bottomNavigationBar: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
              20, 12, 20, 16,
            ),
            child: SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: !book.isAvailable
                    ? null
                    : () {
                        if (widget.onLoginRequired != null) {
                          widget.onLoginRequired!();
                          return;
                        }

                        Navigator.pop(
                          context,
                          selectedQuantity,
                        );
                      },

                icon: const Icon(
                  Icons.shopping_bag_outlined,
                ),

                label: Text(AppStrings.addToCart),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget buildInfoCard({
    required IconData icon,
    required String label,
    required String value,
    required Color valueColor,
  }) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: AppColors.border,
        ),
      ),
      child: Column(
        children: [
          Icon(
            icon,
            color: AppColors.primary,
            size: 26,
          ),

          const SizedBox(height: 8),

          Text(
            label,
            textAlign: TextAlign.center,
            style: Theme.of(context)
                .textTheme
                .bodySmall,
          ),

          const SizedBox(height: 6),

          Text(
            value,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: valueColor,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget buildQuantitySelector() {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: AppColors.border,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            onPressed: selectedQuantity > 1
                ? decreaseQuantity
                : null,
            icon: const Icon(Icons.remove),
          ),

          SizedBox(
            width: 30,
            child: Text(
              '$selectedQuantity',
              textAlign: TextAlign.center,
              style: Theme.of(context)
                  .textTheme
                  .titleMedium,
            ),
          ),

          IconButton(
            onPressed:
                selectedQuantity < widget.book.quantity
                    ? increaseQuantity
                    : null,
            icon: const Icon(Icons.add),
          ),
        ],
      ),
    );
  }
}