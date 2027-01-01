enum PointTransactionType {
  earn,
  redeem,
}

class PointTransactionModel {
  final int id;
  final int borrowRequestId;
  final int? borrowRequestItemId;
  final PointTransactionType type;
  final double points;
  final DateTime createdAt;

  const PointTransactionModel({
    required this.id,
    required this.borrowRequestId,
    this.borrowRequestItemId,
    required this.type,
    required this.points,
    required this.createdAt,
  });

  factory PointTransactionModel.fromJson(
    Map<String, dynamic> json,
  ) {
    return PointTransactionModel(
      id: json['id'] as int,
      borrowRequestId:
          json['borrow_request_id'] as int,
      borrowRequestItemId:
          json['borrow_request_item_id'] as int?,
      type: PointTransactionType.values.byName(
        json['type'] as String,
      ),
      points: double.parse(json['points'].toString()),
      createdAt: DateTime.parse(
        json['created_at'] as String,
      ),
    );
  }
}