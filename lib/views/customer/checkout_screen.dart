import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_strings.dart';
import '../../core/theme/kitabi_typography.dart';

import '../../models/cart_item_model.dart';
import '../../models/order_item_model.dart';
import '../../models/order_model.dart';

class CheckoutScreen extends StatefulWidget {
  final List<CartItemModel> cartItems;

  final Future<OrderModel> Function(OrderModel)
      onSubmitOrder;

  const CheckoutScreen({
    super.key,
    required this.cartItems,
    required this.onSubmitOrder,
  });

  @override
  State<CheckoutScreen> createState() =>
      _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  final TextEditingController locationController =
      TextEditingController();

  bool _submitting = false;

  double get totalPrice {
    return widget.cartItems.fold<double>(
      0,
      (sum, item) => sum + item.totalPrice,
    );
  }

  // ================= RETURN DATE =================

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

  // ================= CONFIRM ORDER =================

  Future<void> confirmOrder() async {
    if (_submitting) return;

    final location = locationController.text.trim();

    if (widget.cartItems.isEmpty) return;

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
          item.quantity > item.book.availableQuantity) {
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

    setState(() {
      _submitting = true;
    });

    try {
      final savedOrder =
          await widget.onSubmitOrder(order);

      if (!mounted) return;

      Navigator.pop(context, savedOrder);

    } catch (error) {
      debugPrint('Create order error: $error');

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            AppStrings.isArabic
                ? 'تعذر إنشاء الطلب، تحققي من البيانات والكميات'
                : 'Unable to create order. Check details and quantities.',
          ),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _submitting = false;
        });
      }
    }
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
            crossAxisAlignment: CrossAxisAlignment.start,

            children: [
              // ================= DELIVERY LOCATION =================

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
                enabled: !_submitting,
                maxLength: 255,

                decoration: const InputDecoration(
                  border: OutlineInputBorder(),
                  counterText: '',
                ),
              ),

              const SizedBox(height: 25),

              // ================= RETURN DATE =================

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
                          onPressed: _submitting
                              ? null
                              : () => selectDueDate(item),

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

              // ================= PAYMENT METHOD =================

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

                  subtitle: Text(
                    AppStrings.isArabic
                        ? 'الدفع بعد تأكيد الطلب'
                        : 'Payment after order confirmation',
                  ),

                  trailing: const Icon(
                    Icons.check_circle,
                    color: AppColors.primary,
                  ),
                ),
              ),

              const SizedBox(height: 25),

              // ================= TOTAL =================

              Text(
                '${AppStrings.total}: '
                '${totalPrice.toStringAsFixed(2)}',

                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 25),

              // ================= CONFIRM BUTTON =================

              SizedBox(
                width: double.infinity,

                child: ElevatedButton(
                  onPressed:
                      _submitting ? null : confirmOrder,

                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: AppColors.textOnDark,
                    padding: const EdgeInsets.all(15),
                  ),

                  child: _submitting
                      ? const SizedBox(
                          width: 22,
                          height: 22,

                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: AppColors.textOnDark,
                          ),
                        )
                      : Text(AppStrings.confirmOrder),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}