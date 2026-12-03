

class OrderRecord{
  final int? id;
  final int orderNumber;
  final String summary;
  final double total;
  final String date;

  const OrderRecord({
    this.id,
    required this.orderNumber,
    required this.summary,
    required this.total,
    required this.date,
  });} 

