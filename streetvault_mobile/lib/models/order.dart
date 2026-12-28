class Order {
  final int id;
  final String orderCode;
  final double subtotal;
  final double shippingCost;
  final double totalAmount;
  final String orderStatus;
  final String paymentStatus;
  final String? notes;
  final DateTime createdAt;
  final List<OrderItem> items;
  final List<PaymentInfo> payments;

  Order({
    required this.id,
    required this.orderCode,
    required this.subtotal,
    required this.shippingCost,
    required this.totalAmount,
    required this.orderStatus,
    required this.paymentStatus,
    this.notes,
    required this.createdAt,
    required this.items,
    required this.payments,
  });

  factory Order.fromJson(Map<String, dynamic> json) => Order(
        id: json['id'],
        orderCode: json['order_code'] ?? '',
        subtotal: double.parse((json['subtotal'] ?? 0).toString()),
        shippingCost: double.parse((json['shipping_cost'] ?? 0).toString()),
        totalAmount: double.parse((json['total_amount'] ?? 0).toString()),
        orderStatus: json['order_status'] ?? 'pending',
        paymentStatus: json['payment_status'] ?? 'unpaid',
        notes: json['notes'],
        createdAt: DateTime.parse(json['created_at']),
        items: (json['items'] as List? ?? [])
            .map((e) => OrderItem.fromJson(e))
            .toList(),
        payments: (json['payments'] as List? ?? [])
            .map((e) => PaymentInfo.fromJson(e))
            .toList(),
      );
}

class OrderItem {
  final int id;
  final String productName;
  final String? productSize;
  final String? productColor;
  final String productCondition;
  final double unitPrice;
  final int quantity;
  final double subtotal;

  OrderItem({
    required this.id,
    required this.productName,
    this.productSize,
    this.productColor,
    required this.productCondition,
    required this.unitPrice,
    required this.quantity,
    required this.subtotal,
  });

  factory OrderItem.fromJson(Map<String, dynamic> json) => OrderItem(
        id: json['id'],
        productName: json['product_name'] ?? '',
        productSize: json['product_size'],
        productColor: json['product_color'],
        productCondition: json['product_condition'] ?? 'NEW',
        unitPrice: double.parse((json['unit_price'] ?? 0).toString()),
        quantity: json['quantity'] ?? 1,
        subtotal: double.parse((json['subtotal'] ?? 0).toString()),
      );
}

class PaymentInfo {
  final int id;
  final String paymentMethod;
  final double paymentAmount;
  final String? paymentProof;
  final String verificationStatus;

  PaymentInfo({
    required this.id,
    required this.paymentMethod,
    required this.paymentAmount,
    this.paymentProof,
    required this.verificationStatus,
  });

  factory PaymentInfo.fromJson(Map<String, dynamic> json) => PaymentInfo(
        id: json['id'],
        paymentMethod: json['payment_method'] ?? '',
        paymentAmount: double.parse((json['payment_amount'] ?? 0).toString()),
        paymentProof: json['payment_proof'],
        verificationStatus: json['verification_status'] ?? 'pending',
      );
}