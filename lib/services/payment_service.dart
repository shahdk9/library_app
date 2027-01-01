import '../core/network/api_constants.dart';
import '../core/network/api_service.dart';
import '../models/payment_model.dart';
import '../models/order_model.dart';

class PaymentService {
  final ApiService _apiService;

  PaymentService(this._apiService);

  Future<CardPaymentResult> payOrder({
    required int orderId,
    required TestCardDetails card,
  }) async {
    const testCards = {
      '4242424242424242',
      '4000000000000002',
      '4000000000009995',
    };

    if (!testCards.contains(card.cardNumber)) {
      return CardPaymentResult.invalidCard;
    }

    final startResponse =
        await _apiService.dio.post<Map<String, dynamic>>(
      '${ApiConstants.borrowRequests}/$orderId/payments',
    );

    final payment =
        startResponse.data!['payment'] as Map;

    final paymentId = payment['id'] as int;

    final response =
        await _apiService.dio.post<Map<String, dynamic>>(
      '${ApiConstants.borrowRequests}/$orderId/payments/$paymentId/complete',
      data: {
        'card_holder': card.cardholder,
        'card_number': card.cardNumber,
        'expiry_date': card.expiry,
        'cvv': card.cvv,
      },
    );

    final result = response.data!['result'];

    return switch (result) {
      'successful' => CardPaymentResult.success,
      'declined' => CardPaymentResult.declined,
      'insufficient_funds' =>
        CardPaymentResult.insufficientFunds,
      'expired_card' => CardPaymentResult.expiredCard,
      'invalid_card' => CardPaymentResult.invalidCard,
      'out_of_stock' => CardPaymentResult.outOfStock,
      _ => throw const FormatException('Unknown payment result'),
    };
  }

Future<OrderModel> payWithPoints(int orderId) async {
  final response = await _apiService.dio
      .post<Map<String, dynamic>>(
    ApiConstants.payWithPoints(orderId),
  );

  return OrderModel.fromJson(
    Map<String, dynamic>.from(response.data!['data'] as Map),
  );
}

}
