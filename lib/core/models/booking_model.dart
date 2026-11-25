import 'quote_model.dart';

class Booking {
  final String id;
  final String customerId;
  final String vehicleId;
  final String garageId;
  final String? serviceCatalogId;
  final String? customServiceType;
  final String customerComplaint;
  final DateTime preferredDate;
  final String preferredTime;
  final String? notes;
  final List<String> photos;
  final String status; // 'requested', 'quoted', 'confirmed', 'rejected', 'rescheduled', 'cancelled', 'checked_in', 'completed'
  final String quoteStatus; // 'pending', 'sent', 'approved', 'rejected', 'revised'
  final String? cancelledReason;
  final String? rejectionReason;
  final DateTime? rescheduledAt;
  final DateTime? checkedInAt;
  final DateTime? completedAt;
  final DateTime createdAt;
  final String? garageName;
  final String? garageArea;
  final bool garageIsDemo;
  final String? vehicleName;
  final String? vehicleReg;
  final String? serviceName;
  final JobEstimate? activeEstimate;

  Booking({
    required this.id,
    required this.customerId,
    required this.vehicleId,
    required this.garageId,
    this.serviceCatalogId,
    this.customServiceType,
    required this.customerComplaint,
    required this.preferredDate,
    required this.preferredTime,
    this.notes,
    this.photos = const [],
    this.status = 'requested',
    this.quoteStatus = 'pending',
    this.cancelledReason,
    this.rejectionReason,
    this.rescheduledAt,
    this.checkedInAt,
    this.completedAt,
    required this.createdAt,
    this.garageName,
    this.garageArea,
    this.garageIsDemo = false,
    this.vehicleName,
    this.vehicleReg,
    this.serviceName,
    this.activeEstimate,
  });

  factory Booking.fromSupabase(Map<String, dynamic> row, {JobEstimate? estimate}) {
    final garageMap = row['garages'] as Map<String, dynamic>?;
    final vehicleMap = row['vehicles'] as Map<String, dynamic>?;
    final serviceMap = row['service_catalog'] as Map<String, dynamic>?;

    return Booking(
      id: row['id']?.toString() ?? '',
      customerId: row['customer_id']?.toString() ?? '',
      vehicleId: row['vehicle_id']?.toString() ?? '',
      garageId: row['garage_id']?.toString() ?? '',
      serviceCatalogId: row['service_catalog_id']?.toString(),
      customServiceType: row['custom_service_type']?.toString(),
      customerComplaint: row['customer_complaint']?.toString() ?? '',
      preferredDate: DateTime.tryParse(row['preferred_date']?.toString() ?? '') ?? DateTime.now(),
      preferredTime: row['preferred_time']?.toString() ?? '10:00 AM',
      notes: row['notes']?.toString(),
      photos: (row['photos'] as List<dynamic>?)?.map((p) => p.toString()).toList() ?? [],
      status: row['status']?.toString() ?? 'requested',
      quoteStatus: row['quote_status']?.toString() ?? 'pending',
      cancelledReason: row['cancelled_reason']?.toString(),
      rejectionReason: row['rejection_reason']?.toString(),
      rescheduledAt: row['rescheduled_at'] != null ? DateTime.tryParse(row['rescheduled_at'].toString()) : null,
      checkedInAt: row['checked_in_at'] != null ? DateTime.tryParse(row['checked_in_at'].toString()) : null,
      completedAt: row['completed_at'] != null ? DateTime.tryParse(row['completed_at'].toString()) : null,
      createdAt: DateTime.tryParse(row['created_at']?.toString() ?? '') ?? DateTime.now(),
      garageName: garageMap?['name']?.toString(),
      garageArea: garageMap?['area']?.toString(),
      garageIsDemo: garageMap?['is_demo'] == true,
      vehicleName: vehicleMap?['name']?.toString(),
      vehicleReg: vehicleMap?['registration_number']?.toString(),
      serviceName: row['custom_service_type']?.toString() ?? serviceMap?['name']?.toString() ?? 'General Service',
      activeEstimate: estimate,
    );
  }

  Map<String, dynamic> toSupabaseMap() {
    final map = <String, dynamic>{
      'customer_id': customerId,
      'vehicle_id': vehicleId,
      'garage_id': garageId,
      'service_catalog_id': serviceCatalogId,
      'custom_service_type': customServiceType,
      'customer_complaint': customerComplaint,
      'preferred_date': preferredDate.toIso8601String().split('T').first,
      'preferred_time': preferredTime,
      'notes': notes,
      'photos': photos,
      'status': status,
      'quote_status': quoteStatus,
    };
    if (id.isNotEmpty && !id.startsWith('b_')) {
      map['id'] = id;
    }
    return map;
  }
}
