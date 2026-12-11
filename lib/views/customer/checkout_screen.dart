
// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_strings.dart';
import '../../models/cart_item_model.dart';
import '../../models/order_item_model.dart';
import '../../models/order_model.dart';

class CheckoutScreen extends StatefulWidget {
  final List<CartItemModel> cartItems;

  const CheckoutScreen({
    super.key,
    required this.cartItems,
  });

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  final TextEditingController locationController =
      TextEditingController();

  DateTime? selectedDueDate;
  PaymentMethod selectedPaymentMethod =
      PaymentMethod.cashOnDelivery;

  double get totalPrice {
    return widget.cartItems.fold(
      0,
      (sum, item) => sum + item.totalPrice,
    );
  }

  Future<void> selectDueDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: DateTime.now().add(
        const Duration(days: 1),
      ),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(
        const Duration(days: 365),
      ),
    );

    if (date != null) {
      setState(() {
        selectedDueDate = date;
      });
    }
  }

  void confirmOrder() {
    if (locationController.text.trim().isEmpty ||
        selectedDueDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            locationController.text.trim().isEmpty
                ? AppStrings.deliveryLocation
                : AppStrings.returnDateRequired,
          ),
        ),
      );
      return;
    }

    final order = OrderModel(
      userId: 1,
      items: widget.cartItems.map((item) {
        return OrderItemModel(
          book: item.book,
          quantity: item.quantity,
          dueDate: selectedDueDate!,
        );
      }).toList(),
      orderDate: DateTime.now(),
      location: locationController.text.trim(),
      paymentMethod: selectedPaymentMethod,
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
    return Directionality(
      textDirection: AppStrings.textDirection,
      child: Scaffold(
        appBar: AppBar(
          title: Text(AppStrings.checkout),
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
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

              Text(
                AppStrings.returnDate,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 10),

              OutlinedButton(
                onPressed: selectDueDate,
                child: Text(
                  selectedDueDate == null
                      ? AppStrings.selectReturnDate
                      : '${selectedDueDate!.day}/${selectedDueDate!.month}/${selectedDueDate!.year}',
                ),
              ),

              const SizedBox(height: 25),

              Text(
                AppStrings.paymentMethod,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),

              RadioListTile<PaymentMethod>(
                title: Text(AppStrings.cashOnDelivery),
                value: PaymentMethod.cashOnDelivery,
                groupValue: selectedPaymentMethod,
                onChanged: (value) {
                  setState(() {
                    selectedPaymentMethod = value!;
                  });
                },
              ),

              RadioListTile<PaymentMethod>(
                title: Text(AppStrings.card),
                value: PaymentMethod.card,
                groupValue: selectedPaymentMethod,
                onChanged: (value) {
                  setState(() {
                    selectedPaymentMethod = value!;
                  });
                },
              ),

              const SizedBox(height: 25),

              Text(
                '${AppStrings.total}: ${totalPrice.toStringAsFixed(2)}',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 25),

              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: confirmOrder,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.all(15),
                  ),
                  child: Text(AppStrings.confirmOrder),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
