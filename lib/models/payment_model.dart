enum CardPaymentResult {
  success,
  declined,
  insufficientFunds,
  expiredCard,
  invalidCard,
  outOfStock,
}

class TestCardDetails {
  final String cardholder;
  final String cardNumber;
  final String expiry;
  final String cvv;

  const TestCardDetails({
    required this.cardholder,
    required this.cardNumber,
    required this.expiry,
    required this.cvv,
  });
}