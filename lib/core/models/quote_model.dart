class JobEstimate {
  final String id;
  final String bookingId;
  final String garageId;
  final int version;
  final String status; // 'draft', 'sent', 'approved', 'rejected', 'revised'
  final double subtotal;
  final double taxTotal;
  final double total;
  final String? estimatedDuration;
  final DateTime? earliestDate;
  final String? notes;
  final DateTime? sentAt;
  final DateTime? approvedAt;
  final List<EstimateItem> items;

  JobEstimate({
    required this.id,
    required this.bookingId,
    required this.garageId,
    this.version = 1,
    this.status = 'draft',
    required this.subtotal,
    required this.taxTotal,
    required this.total,
    this.estimatedDuration,
    this.earliestDate,
    this.notes,
    this.sentAt,
    this.approvedAt,
    this.items = const [],
  });

  factory JobEstimate.fromSupabase(Map<String, dynamic> row, [List<EstimateItem> items = const []]) {
    return JobEstimate(
      id: row['id']?.toString() ?? '',
      bookingId: row['booking_id']?.toString() ?? '',
      garageId: row['garage_id']?.toString() ?? '',
      version: (row['version'] as num?)?.toInt() ?? 1,
      status: row['status']?.toString() ?? 'draft',
      subtotal: (row['subtotal'] as num?)?.toDouble() ?? 0.0,
      taxTotal: (row['tax_total'] as num?)?.toDouble() ?? 0.0,
      total: (row['total'] as num?)?.toDouble() ?? 0.0,
      estimatedDuration: row['estimated_duration']?.toString(),
      earliestDate: row['earliest_date'] != null ? DateTime.tryParse(row['earliest_date'].toString()) : null,
      notes: row['notes']?.toString(),
      sentAt: row['sent_at'] != null ? DateTime.tryParse(row['sent_at'].toString()) : null,
      approvedAt: row['approved_at'] != null ? DateTime.tryParse(row['approved_at'].toString()) : null,
      items: items,
    );
  }

  Map<String, dynamic> toSupabaseMap() {
    final map = <String, dynamic>{
      'booking_id': bookingId,
      'garage_id': garageId,
      'version': version,
      'status': status,
      'subtotal': subtotal,
      'tax_total': taxTotal,
      'total': total,
      'estimated_duration': estimatedDuration,
      'earliest_date': earliestDate?.toIso8601String().split('T').first,
      'notes': notes,
      'sent_at': sentAt?.toIso8601String(),
      'approved_at': approvedAt?.toIso8601String(),
    };
    if (id.isNotEmpty && !id.startsWith('est_')) {
      map['id'] = id;
    }
    return map;
  }
}

class EstimateItem {
  final String id;
  final String estimateId;
  final String itemType; // 'service', 'part', 'labour', 'other'
  final String name;
  final String? description;
  final double quantity;
  final double unitPrice;
  final double taxRate;
  final double lineTotal;
  final bool isOptional;
  final String customerDecision; // 'pending', 'approved', 'rejected'

  EstimateItem({
    required this.id,
    required this.estimateId,
    required this.itemType,
    required this.name,
    this.description,
    this.quantity = 1.0,
    required this.unitPrice,
    this.taxRate = 0.18,
    required this.lineTotal,
    this.isOptional = false,
    this.customerDecision = 'pending',
  });

  factory EstimateItem.fromSupabase(Map<String, dynamic> row) {
    final qty = (row['quantity'] as num?)?.toDouble() ?? 1.0;
    final uPrice = (row['unit_price'] as num?)?.toDouble() ?? 0.0;
    final tRate = (row['tax_rate'] as num?)?.toDouble() ?? 0.18;
    final total = (row['line_total'] as num?)?.toDouble() ?? (qty * uPrice * (1 + tRate));

    return EstimateItem(
      id: row['id']?.toString() ?? '',
      estimateId: row['estimate_id']?.toString() ?? '',
      itemType: row['item_type']?.toString() ?? 'service',
      name: row['name']?.toString() ?? '',
      description: row['description']?.toString(),
      quantity: qty,
      unitPrice: uPrice,
      taxRate: tRate,
      lineTotal: total,
      isOptional: row['is_optional'] == true,
      customerDecision: row['customer_decision']?.toString() ?? 'pending',
    );
  }

  Map<String, dynamic> toSupabaseMap(String estId) {
    final map = <String, dynamic>{
      'estimate_id': estId,
      'item_type': itemType,
      'name': name,
      'description': description,
      'quantity': quantity,
      'unit_price': unitPrice,
      'tax_rate': taxRate,
      'line_total': lineTotal,
      'is_optional': isOptional,
      'customer_decision': customerDecision,
    };
    if (id.isNotEmpty && !id.startsWith('item_')) {
      map['id'] = id;
    }
    return map;
  }
}
