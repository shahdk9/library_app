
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

  
  PaymentMethod selectedPaymentMethod =
      PaymentMethod.cashOnDelivery;

  double get totalPrice {
    return widget.cartItems.fold(
      0,
      (sum, item) => sum + item.totalPrice,
    );
  }

  Future<void> selectDueDate(CartItemModel item) async {
  final today = DateTime.now();

  final date = await showDatePicker(
    context: context,
    initialDate: item.dueDate ?? today.add(
      const Duration(days: 1),
    ),
    firstDate: today,
    lastDate: today.add(
      const Duration(days: 365),
    ),
  );

  if (date != null) {
    setState(() {
      item.dueDate = date;
    });
  }
}

  void confirmOrder() {
   if (locationController.text.trim().isEmpty ||
    widget.cartItems.any((item) => item.dueDate == null)) {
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
// Check available stock
for (var item in widget.cartItems) {
  if (item.quantity > item.book.quantity) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'الكمية المطلوبة من ${item.book.name} غير متوفرة. '
          'الكمية المتاحة: ${item.book.quantity}',
        ),
      ),
    );

    return;
  }
}
    final order = OrderModel(
      userId: 1,
      items: widget.cartItems.map((item) {
        return OrderItemModel(
          book: item.book,
          quantity: item.quantity,
          dueDate: item.dueDate!,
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

...widget.cartItems.map((item) {
  return Card(
    margin: const EdgeInsets.only(bottom: 12),
    child: Padding(
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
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
            onPressed: () => selectDueDate(item),
            icon: const Icon(Icons.calendar_month),
            label: Text(
              item.dueDate == null
                  ? AppStrings.selectReturnDate
                  : '${item.dueDate!.day}/${item.dueDate!.month}/${item.dueDate!.year}',
            ),
          ),
        ],
      ),
    ),
  );
}),

const SizedBox(height: 25),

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
