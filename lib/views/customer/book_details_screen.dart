import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_strings.dart';
import '../../core/theme/kitabi_typography.dart';
import '../../models/book_model.dart';
import '../widgets/book_cover.dart';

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
  late int selectedQuantity;

  @override
  void initState() {
    super.initState();
    selectedQuantity = widget.book.isAvailable ? 1 : 0;
  }

  double get totalPrice =>
      widget.book.price * selectedQuantity;

  void increaseQuantity() {
    if (selectedQuantity < widget.book.availableQuantity) {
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
      builder: _buildScreen,
    );
  }

  Widget _buildScreen(BuildContext context) {
    final book = widget.book;
    final theme = Theme.of(context);

    return Directionality(
      textDirection: AppStrings.textDirection,
      child: Scaffold(
        backgroundColor: _cream,

        // ================= HEADER =================

       appBar: AppBar(
  backgroundColor: AppColors.darkBurgundy,
  foregroundColor: _cream,
  surfaceTintColor: Colors.transparent,
  elevation: 0,
  scrolledUnderElevation: 0,
  centerTitle: true,

  leading: const BackButton(
    color: _cream,
  ),

  iconTheme: const IconThemeData(
    color: _cream,
  ),

  title: Text(
    AppStrings.bookDetails,
    style: TextStyle(
      color: _cream,
      fontFamily: KitabiTypography.headingFamily,
      fontFamilyFallback:
          KitabiTypography.headingFallback,
      fontSize: 23,
      fontWeight: FontWeight.w600,
    ),
  ),
),

        // ================= CONTENT =================

        body: SingleChildScrollView(
          child: Column(
            children: [
              _buildBookDisplay(book),

              Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    maxWidth: 640,
                  ),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(
                      20, 22, 20, 28,
                    ),
                    child: Column(
                      children: [

                        // ================= TITLE =================

                        Text(
                          book.name,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontFamily:
                                KitabiTypography.headingFamily,
                            fontFamilyFallback:
                                KitabiTypography.headingFallback,
                            fontSize: 34,
                            fontWeight: FontWeight.w600,
                            fontStyle: AppStrings.isArabic
                                ? FontStyle.normal
                                : FontStyle.italic,
                            color: AppColors.darkBurgundy,
                            height: 1.2,
                          ),
                        ),

                        const SizedBox(height: 7),

                        Text(
                          '${book.author} · ${book.category.name}',
                          textAlign: TextAlign.center,
                          style: theme.textTheme.bodyMedium
                              ?.copyWith(
                            color: AppColors.textSecondary,
                            fontSize: 14,
                          ),
                        ),

                        const SizedBox(height: 22),

                        // ================= BOOK INFORMATION =================

                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 15,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.surface,
                            borderRadius:
                                BorderRadius.circular(18),
                          ),
                          child: IntrinsicHeight(
                            child: Row(
                              children: [
                                Expanded(
                                  child: _buildStat(
                                    book.pagesLabel,
                                    AppStrings.pages,
                                  ),
                                ),
                                const VerticalDivider(
                                  color: AppColors.border,
                                  width: 1,
                                ),
                                Expanded(
                                  child: _buildStat(
                                    '${book.availableQuantity}',
                                    AppStrings.availableQuantity,
                                  ),
                                ),
                                const VerticalDivider(
                                  color: AppColors.border,
                                  width: 1,
                                ),
                                Expanded(
                                  child: _buildStat(
                                    book.price.toStringAsFixed(2),
                                    AppStrings.unitPrice,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),

                        const SizedBox(height: 26),

                        // ================= DESCRIPTION =================

                        Text(
                          AppStrings.description,
                          style: TextStyle(
                            fontFamily:
                                KitabiTypography.headingFamily,
                            fontFamilyFallback:
                                KitabiTypography.headingFallback,
                            fontSize: 23,
                            fontWeight: FontWeight.w700,
                            color: AppColors.darkBurgundy,
                          ),
                        ),

                        const SizedBox(height: 10),

                        Text(
                          book.description ??
                              AppStrings.noDescription,
                          textAlign: TextAlign.center,
                          style: theme.textTheme.bodyMedium
                              ?.copyWith(
                            color: AppColors.textSecondary,
                            fontSize: 14,
                            height: 1.9,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),

        // ================= BOTTOM BAR =================

        bottomNavigationBar: Container(
          decoration: const BoxDecoration(
            color: _cream,
            border: Border(
              top: BorderSide(
                color: AppColors.border,
              ),
            ),
          ),
          child: SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(
                16, 14, 16, 16,
              ),
              child: Center(
                heightFactor: 1,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    maxWidth: 600,
                  ),
                  child: Row(
                    children: [

                      // Quantity selector

                      _buildQuantitySelector(),

                      const SizedBox(width: 12),

                      // Add to cart

                      Expanded(
                        child: ElevatedButton(
                          onPressed: !book.isAvailable
                              ? null
                              : () => Navigator.pop(
                                    context,
                                    selectedQuantity,
                                  ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor:
                                AppColors.primary,
                            foregroundColor:
                                AppColors.textOnDark,
                            disabledBackgroundColor:
                                AppColors.border,
                            disabledForegroundColor:
                                AppColors.textSecondary,
                            elevation: 0,
                            minimumSize: const Size(0, 56),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 9,
                            ),
                            shape: const StadiumBorder(),
                          ),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                book.isAvailable
                                    ? AppStrings.addToCart
                                    : AppStrings.outOfStock,
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),

                              if (book.isAvailable) ...[
                                const SizedBox(height: 2),
                                Text(
                                  '${AppStrings.total} '
                                  '${totalPrice.toStringAsFixed(2)}',
                                  style: const TextStyle(
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  // ================= BOOK DISPLAY =================

  Widget _buildBookDisplay(BookModel book) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(
        24, 15, 24, 30,
      ),
      decoration: const BoxDecoration(
        gradient: RadialGradient(
          center: Alignment(0, 0.15),
          radius: 1.0,
          colors: [
            Color(0xFF87504A),
            AppColors.primary,
            AppColors.darkBurgundy,
          ],
          stops: [0, 0.55, 1],
        ),
        borderRadius: BorderRadius.vertical(
          bottom: Radius.circular(26),
        ),
      ),
      child: Center(
        child: Container(
          width: 156,
          height: 226,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(5),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withAlpha(95),
                blurRadius: 25,
                offset: const Offset(7, 13),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(5),
            child: BookCover(
              book: book,
              fit: BoxFit.contain,
              placeholder: Container(
                color: AppColors.surface,
                child: const Icon(
                  Icons.auto_stories_outlined,
                  size: 55,
                  color: AppColors.primary,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  // ================= STAT =================

  Widget _buildStat(String value, String label) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            value,
            style: TextStyle(
              fontFamily: KitabiTypography.headingFamily,
              fontFamilyFallback:
                  KitabiTypography.headingFallback,
              fontWeight: FontWeight.w700,
              fontSize: 23,
              color: AppColors.darkBurgundy,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            label,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 11,
            ),
          ),
        ],
      ),
    );
  }

  // ================= QUANTITY SELECTOR =================

  Widget _buildQuantitySelector() {
    return Container(
      height: 56,
      decoration: BoxDecoration(
        color: _cream,
        borderRadius: BorderRadius.circular(30),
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
            icon: const Icon(Icons.remove, size: 18),
            color: AppColors.darkBurgundy,
            constraints: const BoxConstraints(
              minWidth: 36,
              minHeight: 44,
            ),
            padding: EdgeInsets.zero,
          ),

          SizedBox(
            width: 22,
            child: Text(
              '$selectedQuantity',
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: AppColors.darkBurgundy,
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),

          IconButton(
            onPressed:
                selectedQuantity < widget.book.availableQuantity
                    ? increaseQuantity
                    : null,
            icon: const Icon(Icons.add, size: 18),
            color: AppColors.darkBurgundy,
            constraints: const BoxConstraints(
              minWidth: 36,
              minHeight: 44,
            ),
            padding: EdgeInsets.zero,
          ),
        ],
      ),
    );
  }
}