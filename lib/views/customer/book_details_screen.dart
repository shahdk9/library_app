import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_strings.dart';
import '../../core/theme/kitabi_typography.dart';
import '../../models/book_model.dart';

const _cream = Color(0xFFF8EBD9);

class BookDetailsScreen extends StatefulWidget {
  final BookModel book;

  const BookDetailsScreen({
    super.key,
    required this.book,
  });

  @override
  State<BookDetailsScreen> createState() =>
      _BookDetailsScreenState();
}

class _BookDetailsScreenState extends State<BookDetailsScreen> {
  int selectedQuantity = 1;

  double get totalPrice =>
      widget.book.price * selectedQuantity;

  void increaseQuantity() {
    if (selectedQuantity < widget.book.quantity) {
      setState(() => selectedQuantity++);
    }
  }

  void decreaseQuantity() {
    if (selectedQuantity > 1) {
      setState(() => selectedQuantity--);
    }
  }

  @override
  Widget build(BuildContext context) {
    return KitabiTypography(
      builder: _buildWithKitabiTypography,
    );
  }

  Widget _buildWithKitabiTypography(BuildContext context) {
    final book = widget.book;
    final arabic = AppStrings.isArabic;
    final theme = Theme.of(context);

    return Directionality(
      textDirection: AppStrings.textDirection,

      child: Scaffold(
        backgroundColor: _cream,

        // ================= LIGHT HEADER =================

        appBar: AppBar(
          backgroundColor: _cream,

          foregroundColor: AppColors.darkBurgundy,

          surfaceTintColor: Colors.transparent,

          elevation: 0,

          scrolledUnderElevation: 0,

          centerTitle: true,

          title: Text(
            AppStrings.bookDetails,

            style: TextStyle(
              color: AppColors.darkBurgundy,
              fontFamily: KitabiTypography.headingFamily,
              fontFamilyFallback:
                  KitabiTypography.headingFallback,
              fontSize: 22,
              fontWeight: FontWeight.w700,
            ),
          ),

          iconTheme: const IconThemeData(
            color: AppColors.darkBurgundy,
          ),
        ),

        // ================= BOOK DETAILS =================

        body: DecoratedBox(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [
                _cream,
                AppColors.background,
              ],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
          ),

          child: SingleChildScrollView(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  maxWidth: 640,
                ),

                child: Column(
                  crossAxisAlignment:
                      CrossAxisAlignment.stretch,

                  children: [
                    _BookDisplay(book: book),

                    Padding(
                      padding: const EdgeInsets.fromLTRB(
                        19, 19, 19, 17,
                      ),

                      child: Column(
                        crossAxisAlignment:
                            CrossAxisAlignment.start,

                        children: [
                          Center(
                            child: Text(
                              book.name,

                              textAlign: TextAlign.center,

                              style: TextStyle(
                                color: AppColors.darkBurgundy,
                                fontSize: 29,

                                fontFamily:
                                    KitabiTypography.headingFamily,

                                fontFamilyFallback:
                                    KitabiTypography.headingFallback,

                                fontStyle: arabic
                                    ? FontStyle.normal
                                    : FontStyle.italic,

                                fontWeight: FontWeight.w600,

                                height: 1.2,
                              ),
                            ),
                          ),

                          const SizedBox(height: 5),

                          Center(
                            child: Text(
                              book.author,

                              textAlign: TextAlign.center,

                              style: const TextStyle(
                                color: AppColors.textSecondary,
                                fontSize: 13,
                              ),
                            ),
                          ),

                          const SizedBox(height: 7),

                          // Book information

                          Center(
                            child: Wrap(
                              alignment: WrapAlignment.center,

                              crossAxisAlignment:
                                  WrapCrossAlignment.center,

                              spacing: 9,

                              runSpacing: 6,

                              children: [
                                _Metadata(
                                  icon: Icons.menu_book_outlined,
                                  value: '${book.pages}',
                                  label: AppStrings.pages,
                                ),

                                _Metadata(
                                  icon: Icons.library_books_outlined,
                                  value: '${book.quantity}',
                                  label: AppStrings.availableQuantity,
                                ),

                                _Metadata(
                                  icon: Icons.payments_outlined,
                                  value:
                                      book.price.toStringAsFixed(2),
                                  label: AppStrings.unitPrice,
                                ),
                              ],
                            ),
                          ),

                          const SizedBox(height: 17),

                          Text(
                            AppStrings.category,

                            style: const TextStyle(
                              color: AppColors.textPrimary,
                              fontSize: 13,
                              fontWeight: FontWeight.bold,
                            ),
                          ),

                          const SizedBox(height: 7),

                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 13,
                              vertical: 5,
                            ),

                            decoration: BoxDecoration(
                              color: AppColors.darkBurgundy,
                              borderRadius:
                                  BorderRadius.circular(8),
                            ),

                            child: Text(
                              book.category.name,

                              style: const TextStyle(
                                color: _cream,
                                fontSize: 13,
                              ),
                            ),
                          ),

                          const SizedBox(height: 16),

                          Text(
                            AppStrings.description,

                            style: const TextStyle(
                              color: AppColors.textPrimary,
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                            ),
                          ),

                          const SizedBox(height: 5),

                          Text(
                            book.description ??
                                AppStrings.noDescription,

                            style: theme.textTheme.bodyMedium
                                ?.copyWith(
                              height: 1.75,
                              color: AppColors.textPrimary,
                            ),
                          ),

                          const SizedBox(height: 17),

                          const Divider(
                            color: AppColors.border,
                            height: 1,
                          ),

                          const SizedBox(height: 14),

                          // Quantity

                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  AppStrings.requestedQuantity,

                                  style: theme.textTheme.titleMedium
                                      ?.copyWith(
                                    color: AppColors.darkBurgundy,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),

                              const SizedBox(width: 8),

                              buildQuantitySelector(),
                            ],
                          ),

                          const SizedBox(height: 12),

                          // Total price

                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  AppStrings.total,

                                  style: const TextStyle(
                                    color: AppColors.textPrimary,
                                    fontSize: 16,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),

                              Flexible(
                                child: Text(
                                  totalPrice.toStringAsFixed(2),

                                  textAlign: TextAlign.end,

                                  style: const TextStyle(
                                    color: AppColors.primary,
                                    fontSize: 21,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),

        // ================= ADD TO CART =================

        bottomNavigationBar: SafeArea(
          top: false,

          child: Padding(
            padding: const EdgeInsets.fromLTRB(
              20, 10, 20, 16,
            ),

            child: Center(
              heightFactor: 1,

              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  maxWidth: 600,
                ),

                child: SizedBox(
                  width: double.infinity,

                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,

                      foregroundColor: _cream,

                      minimumSize: const Size(0, 52),

                      shape: const StadiumBorder(),

                      elevation: 3,

                      shadowColor:
                          AppColors.primary.withAlpha(70),
                    ),

                    onPressed: !book.isAvailable
                        ? null
                        : () => Navigator.pop(
                              context,
                              selectedQuantity,
                            ),

                    icon: const Icon(
                      Icons.shopping_bag_outlined,
                      size: 20,
                    ),

                    label: Text(AppStrings.addToCart),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget buildQuantitySelector() {
    return Container(
      decoration: BoxDecoration(
        color: _cream,

        borderRadius: BorderRadius.circular(24),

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
            width: 25,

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

// ================= BOOK METADATA =================

class _Metadata extends StatelessWidget {
  const _Metadata({
    required this.icon,
    required this.value,
    required this.label,
  });

  final IconData icon;
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,

      children: [
        Icon(
          icon,
          size: 13,
          color: AppColors.primary,
        ),

        const SizedBox(width: 3),

        Text(
          '$value  $label',

          style: const TextStyle(
            color: AppColors.textSecondary,
            fontSize: 11,
          ),
        ),
      ],
    );
  }
}

// ================= DARK BOOK DISPLAY =================

class _BookDisplay extends StatelessWidget {
  const _BookDisplay({
    required this.book,
  });

  final BookModel book;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,

      padding: const EdgeInsets.fromLTRB(
        24, 20, 24, 32,
      ),

      decoration: const BoxDecoration(
        gradient: RadialGradient(
          center: Alignment(0, -0.12),

          radius: 0.9,

          colors: [
            Color(0xFF985947),
            Color(0xFF69282B),
            Color(0xFF421518),
          ],

          stops: [
            0,
            0.57,
            1,
          ],
        ),
      ),

      child: LayoutBuilder(
        builder: (context, constraints) {
          final coverWidth =
              (constraints.maxWidth * 0.56)
                  .clamp(130.0, 185.0)
                  .toDouble();

          final coverHeight = coverWidth * 1.42;

          return Center(
            child: SizedBox(
              width: coverWidth + 12,

              height: coverHeight + 10,

              child: Stack(
                clipBehavior: Clip.none,

                children: [
                  // Book pages and shadow

                  Positioned.fill(
                    left: 8,
                    top: 7,

                    child: Container(
                      decoration: BoxDecoration(
                        color: const Color(0xFFF8EBD9),

                        borderRadius:
                            BorderRadius.circular(6),

                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withAlpha(100),
                            blurRadius: 23,
                            offset: const Offset(10, 14),
                          ),
                        ],
                      ),
                    ),
                  ),

                  // Main cover

                  Positioned(
                    left: 0,

                    top: 0,

                    width: coverWidth,

                    height: coverHeight,

                    child: Container(
                      clipBehavior: Clip.antiAlias,

                      decoration: BoxDecoration(
                        color: AppColors.darkBurgundy,

                        borderRadius:
                            BorderRadius.circular(5),

                        border: Border.all(
                          color: Colors.black.withAlpha(40),
                        ),
                      ),

                      child: Stack(
                        fit: StackFit.expand,

                        children: [
                          if (book.image != null)
                            Image.asset(
                              book.image!,

                              fit: BoxFit.contain,

                              errorBuilder: (_, __, ___) =>
                                  _fallbackCover(),
                            )
                          else
                            _fallbackCover(),

                          // Spine shadow

                          Align(
                            alignment: Alignment.centerLeft,

                            child: IgnorePointer(
                              child: Container(
                                width: 8,

                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    colors: [
                                      Colors.black.withAlpha(75),
                                      Colors.transparent,
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _fallbackCover() {
    return Padding(
      padding: const EdgeInsets.all(14),

      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,

        children: [
          const Icon(
            Icons.auto_stories_outlined,
            color: AppColors.textOnDark,
            size: 46,
          ),

          const SizedBox(height: 13),

          Text(
            book.name,

            textAlign: TextAlign.center,

            maxLines: 4,

            overflow: TextOverflow.ellipsis,

            style: const TextStyle(
              color: AppColors.textOnDark,
              fontWeight: FontWeight.w700,
              fontSize: 18,
            ),
          ),
        ],
      ),
    );
  }
}