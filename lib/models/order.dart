class Order {
  final String orderId;
  final int orderNumber;
  final String status;
  final String orderType;
  final double totalAmount;
  final String? tableNumber;
  final String? deliveryAddress;
  final int? estimatedTime;
  final DateTime createdAt;
  final List<dynamic> items;

  const Order({
    required this.orderId,
    required this.orderNumber,
    required this.status,
    required this.orderType,
    required this.totalAmount,
    this.tableNumber,
    this.deliveryAddress,
    this.estimatedTime,
    required this.createdAt,
    this.items = const [],
  });

  factory Order.fromJson(Map<String, dynamic> j) => Order(
    orderId:        j['order_id']?.toString() ?? '',
    orderNumber:    j['order_number'] ?? 0,
    status:         j['status'] ?? 'pending',
    orderType:      j['order_type'] ?? 'delivery',
    totalAmount:    double.tryParse(j['total_amount'].toString()) ?? 0,
    tableNumber:    j['table_number'],
    deliveryAddress: j['delivery_address'],
    estimatedTime:  j['estimated_time'],
    createdAt:      DateTime.tryParse(j['created_at']?.toString() ?? '') ?? DateTime.now(),
    items:          j['items'] as List? ?? [],
  );

  static const Map<String, String> statusLabels = {
    'pending':           'Order Received',
    'confirmed':         'Confirmed',
    'preparing':         'Being Prepared',
    'ready':             'Ready',
    'out_for_delivery':  'On the Way',
    'delivered':         'Delivered',
    'cancelled':         'Cancelled',
  };

  static const Map<String, int> statusIndex = {
    'pending': 0, 'confirmed': 1, 'preparing': 2,
    'ready': 3, 'out_for_delivery': 4, 'delivered': 5,
  };

  String get statusLabel => statusLabels[status] ?? status;
  int get statusStep     => statusIndex[status] ?? 0;
  bool get isCancelled   => status == 'cancelled';
  bool get isDelivered   => status == 'delivered';
  bool get isActive      => !isCancelled && !isDelivered;
}
