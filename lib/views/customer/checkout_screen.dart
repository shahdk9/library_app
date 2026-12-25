import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_strings.dart';
import '../../core/theme/kitabi_typography.dart';
import '../../models/cart_item_model.dart';
import '../../models/order_item_model.dart';
import '../../models/order_model.dart';
import 'card_payment_screen.dart';
class CheckoutScreen extends StatefulWidget {
  final List<CartItemModel> cartItems;

  const CheckoutScreen({
    super.key,
    required this.cartItems,
  });

  @override
  State<CheckoutScreen> createState() =>
      _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  final TextEditingController locationController =
      TextEditingController();

  double get totalPrice {
    return widget.cartItems.fold<double>(
      0,
      (sum, item) => sum + item.totalPrice,
    );
  }

  Future<void> selectDueDate(CartItemModel item) async {
    final today = DateUtils.dateOnly(DateTime.now());

    final tomorrow = today.add(
      const Duration(days: 1),
    );

    final lastDate = today.add(
      const Duration(days: 365),
    );

    final currentDate = item.dueDate;

    final initialDate = currentDate != null &&
            !currentDate.isBefore(tomorrow) &&
            !currentDate.isAfter(lastDate)
        ? currentDate
        : tomorrow;

    final date = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: tomorrow,
      lastDate: lastDate,
    );

    if (!mounted) return;

    if (date != null) {
      setState(() {
        item.dueDate = date;
      });
    }
  }

  void confirmOrder() {
    final location = locationController.text.trim();

    if (widget.cartItems.isEmpty) {
      return;
    }

    if (location.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(AppStrings.requiredField),
        ),
      );
      return;
    }

    final today = DateUtils.dateOnly(DateTime.now());

    if (widget.cartItems.any(
      (item) => item.dueDate == null ||
          !item.dueDate!.isAfter(today),
    )) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            AppStrings.returnDateRequired,
          ),
        ),
      );
      return;
    }

    for (final item in widget.cartItems) {
      if (item.quantity <= 0 ||
          item.quantity > item.book.quantity) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              AppStrings.insufficientQuantity,
            ),
          ),
        );
        return;
      }
    }

    final order = OrderModel(
      items: widget.cartItems.map((item) {
        return OrderItemModel(
          book: item.book,
          quantity: item.quantity,
          unitPrice: item.book.price,
          dueDate: item.dueDate!,
        );
      }).toList(),

      orderDate: DateTime.now(),

      location: location,

      paymentMethod: PaymentMethod.card,

      status: OrderStatus.preparing,

      paymentStatus: PaymentStatus.unpaid,
    );

    Navigator.pop(context, order);
  }

  @override
  void dispose() {
    locationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return KitabiTypography(
      builder: _buildWithKitabiTypography,
    );
  }

  Widget _buildWithKitabiTypography(BuildContext context) {
    return Directionality(
      textDirection: AppStrings.textDirection,

      child: Scaffold(
        backgroundColor: AppColors.background,

        // ================= HEADER =================

        appBar: AppBar(
          title: Text(
            AppStrings.checkout,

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

        // ================= CHECKOUT CONTENT =================

        body: SingleChildScrollView(
          padding: const EdgeInsets.all(20),

          child: Column(
            crossAxisAlignment:
                CrossAxisAlignment.start,

            children: [
              // Delivery location

              Text(
                AppStrings.deliveryLocation,

                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 10),

              TextField(
                controller: locationController,

                decoration: const InputDecoration(
                  border: OutlineInputBorder(),
                ),
              ),

              const SizedBox(height: 25),

              // Return date

              Text(
                AppStrings.returnDate,

                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 10),

              ...widget.cartItems.map((item) {
                return Card(
                  margin: const EdgeInsets.only(
                    bottom: 12,
                  ),

                  child: Padding(
                    padding: const EdgeInsets.all(12),

                    child: Column(
                      crossAxisAlignment:
                          CrossAxisAlignment.start,

                      children: [
                        Text(
                          item.book.name,

                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 15,
                          ),
                        ),

                        const SizedBox(height: 10),

                        OutlinedButton.icon(
                          onPressed: () =>
                              selectDueDate(item),

                          icon: const Icon(
                            Icons.calendar_month,
                          ),

                          label: Text(
                            item.dueDate == null
                                ? AppStrings.selectReturnDate
                                : '${item.dueDate!.day}/'
                                  '${item.dueDate!.month}/'
                                  '${item.dueDate!.year}',
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }),

              const SizedBox(height: 25),

              // Payment method

              Text(
                AppStrings.paymentMethod,

                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 10),

              Card(
                color: AppColors.surface,

                child: ListTile(
                  leading: const Icon(
                    Icons.credit_card,
                    color: AppColors.primary,
                  ),

                  title: Text(AppStrings.card),
                  onTap: () {
  Navigator.push(
    context,
    MaterialPageRoute(
      builder: (context) => CardPaymentScreen(
        amount: totalPrice,
      ),
    ),
  );
},

                  trailing: const Icon(
                    Icons.check_circle,
                    color: AppColors.primary,
                  ),
                ),
              ),

              const SizedBox(height: 25),

              // Total price

              Text(
                '${AppStrings.total}: '
                '${totalPrice.toStringAsFixed(2)}',

                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 25),

              // Confirm order

              SizedBox(
                width: double.infinity,

                child: ElevatedButton(
                  onPressed: confirmOrder,

                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,

                    foregroundColor: AppColors.textOnDark,

                    padding: const EdgeInsets.all(15),
                  ),

                  child: Text(
                    AppStrings.confirmOrder,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}