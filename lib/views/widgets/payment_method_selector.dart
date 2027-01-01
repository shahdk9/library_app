import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_strings.dart';
import '../../models/order_model.dart';

class PaymentMethodSelector extends StatelessWidget {
  final PaymentMethod selectedMethod;
  final double pointsBalance;
  final double totalPrice;
  final ValueChanged<PaymentMethod> onChanged;
  final bool enabled;

  const PaymentMethodSelector({
    super.key,
    required this.selectedMethod,
    required this.pointsBalance,
    required this.totalPrice,
    required this.onChanged,
    this.enabled = true,
  });

  @override
  Widget build(BuildContext context) {
    final requiredPoints =
        (totalPrice * 100).round() / 100;

    final canPayWithPoints =
        pointsBalance >= requiredPoints;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildOption(
          method: PaymentMethod.card,
          icon: Icons.credit_card,
          iconColor: AppColors.primary,
          title: AppStrings.payWithCard,
          subtitle: AppStrings.paymentAfterConfirmation,
          available: enabled,
        ),

        const SizedBox(height: 8),

        _buildOption(
          method: PaymentMethod.points,
          icon: Icons.stars_rounded,
          iconColor: AppColors.gold,
          title: AppStrings.payWithPoints,
          subtitle:
              '${AppStrings.pointsBalance}: '
              '${pointsBalance.toStringAsFixed(4)}',
          available: enabled && canPayWithPoints,
        ),

        if (!canPayWithPoints)
          Padding(
            padding: const EdgeInsets.all(8),
            child: Text(
              AppStrings.insufficientPoints,
              style: const TextStyle(
                color: AppColors.statusUnpaid,
                fontSize: 12,
              ),
            ),
          ),

        if (selectedMethod == PaymentMethod.points &&
            canPayWithPoints)
          Padding(
            padding: const EdgeInsets.all(8),
            child: Text(
              '${AppStrings.remainingPoints}: '
              '${(pointsBalance - requiredPoints).toStringAsFixed(4)}',
              style: const TextStyle(
                color: AppColors.textSecondary,
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildOption({
    required PaymentMethod method,
    required IconData icon,
    required Color iconColor,
    required String title,
    required String subtitle,
    required bool available,
  }) {
    final isSelected = selectedMethod == method;

    return Opacity(
      opacity: available ? 1 : 0.5,
      child: Card(
        color: AppColors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(
            color: isSelected
                ? AppColors.primary
                : AppColors.border,
          ),
        ),
        child: ListTile(
          enabled: available,
          leading: Icon(
            icon,
            color: iconColor,
          ),
          title: Text(title),
          subtitle: Text(subtitle),
          trailing: Icon(
            isSelected
                ? Icons.check_circle
                : Icons.radio_button_unchecked,
            color: AppColors.primary,
          ),
          onTap: available
              ? () => onChanged(method)
              : null,
        ),
      ),
    );
  }
}