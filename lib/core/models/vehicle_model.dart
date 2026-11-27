import '../utils/date_helpers.dart';

/// Core Vehicle model synced with Supabase `public.vehicles`.
/// Zero hardcoded dummy values: unset renewal dates remain empty until entered manually.
class Vehicle {
  final String id;
  final String? userId;
  final String name;
  final String make;
  final String model;
  final int year;
  final String registrationNumber;
  final double currentOdometer;
  final String transmission;
  final String? vin;
  final String? engineNumber;
  final String? variant;
  final String? color;
  final DateTime? archivedAt;
  final String? imageUrl;
  final String fuelType;

  // Manual renewal dates stored as ISO YYYY-MM-DD (empty if not set)
  final String insuranceExpiryDate;
  final String pucExpiryDate;

  Vehicle({
    required this.id,
    this.userId,
    required this.name,
    this.make = '',
    this.model = '',
    int? year,
    this.registrationNumber = '',
    this.currentOdometer = 0.0,
    this.transmission = 'Automatic',
    this.vin,
    this.engineNumber,
    this.variant,
    this.color,
    this.archivedAt,
    this.imageUrl,
    this.fuelType = 'Petrol',
    this.insuranceExpiryDate = '',
    this.pucExpiryDate = '',
  }) : year = year ?? DateTime.now().year;

  bool get isArchived => archivedAt != null;
  bool get isEmpty => name.trim().isEmpty && registrationNumber.trim().isEmpty;

  /// Dynamic days remaining until Insurance renewal (`null` if not set).
  int? get insuranceDaysLeft => DateHelpers.daysLeftUntil(insuranceExpiryDate);

  /// Dynamic days remaining until PUC renewal (`null` if not set).
  int? get pucDaysLeft => DateHelpers.daysLeftUntil(pucExpiryDate);

  factory Vehicle.empty() {
    return Vehicle(
      id: '',
      name: '',
      make: '',
      model: '',
      registrationNumber: '',
      fuelType: 'Petrol',
      insuranceExpiryDate: '',
      pucExpiryDate: '',
    );
  }

  Vehicle copyWith({
    String? id,
    String? userId,
    String? name,
    String? make,
    String? model,
    int? year,
    String? registrationNumber,
    double? currentOdometer,
    String? transmission,
    String? vin,
    String? engineNumber,
    String? variant,
    String? color,
    DateTime? archivedAt,
    String? imageUrl,
    String? fuelType,
    String? insuranceExpiryDate,
    String? pucExpiryDate,
  }) {
    return Vehicle(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      name: name ?? this.name,
      make: make ?? this.make,
      model: model ?? this.model,
      year: year ?? this.year,
      registrationNumber: registrationNumber ?? this.registrationNumber,
      currentOdometer: currentOdometer ?? this.currentOdometer,
      transmission: transmission ?? this.transmission,
      vin: vin ?? this.vin,
      engineNumber: engineNumber ?? this.engineNumber,
      variant: variant ?? this.variant,
      color: color ?? this.color,
      archivedAt: archivedAt ?? this.archivedAt,
      imageUrl: imageUrl ?? this.imageUrl,
      fuelType: fuelType ?? this.fuelType,
      insuranceExpiryDate: insuranceExpiryDate ?? this.insuranceExpiryDate,
      pucExpiryDate: pucExpiryDate ?? this.pucExpiryDate,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'userId': userId,
      'name': name,
      'make': make,
      'model': model,
      'year': year,
      'registrationNumber': registrationNumber,
      'currentOdometer': currentOdometer,
      'transmission': transmission,
      'vin': vin,
      'engineNumber': engineNumber,
      'variant': variant,
      'color': color,
      'archivedAt': archivedAt?.toIso8601String(),
      'imageUrl': imageUrl,
      'fuelType': fuelType,
      'insuranceExpiryDate': insuranceExpiryDate,
      'pucExpiryDate': pucExpiryDate,
    };
  }

  factory Vehicle.fromMap(Map<String, dynamic> map) {
    return Vehicle(
      id: map['id']?.toString() ?? '',
      userId: map['userId']?.toString(),
      name: map['name']?.toString() ?? '',
      make: map['make']?.toString() ?? '',
      model: map['model']?.toString() ?? '',
      year: (map['year'] as num?)?.toInt(),
      registrationNumber: map['registrationNumber']?.toString() ?? '',
      currentOdometer: (map['currentOdometer'] as num?)?.toDouble() ?? 0.0,
      transmission: map['transmission']?.toString() ?? 'Automatic',
      vin: map['vin']?.toString(),
      engineNumber: map['engineNumber']?.toString(),
      variant: map['variant']?.toString(),
      color: map['color']?.toString(),
      archivedAt: map['archivedAt'] != null
          ? DateTime.tryParse(map['archivedAt'].toString())
          : null,
      imageUrl: map['imageUrl']?.toString(),
      fuelType: map['fuelType']?.toString() ?? 'Petrol',
      insuranceExpiryDate:
          _cleanDateString(map['insuranceExpiryDate']?.toString()),
      pucExpiryDate: _cleanDateString(map['pucExpiryDate']?.toString()),
    );
  }

  factory Vehicle.fromSupabase(Map<String, dynamic> row) {
    final makeStr = row['manufacturer']?.toString() ?? '';
    final modelStr = row['model_name']?.toString() ?? '';
    final combined = '$makeStr $modelStr'.trim();
    final nameStr = row['name']?.toString() ?? combined;

    return Vehicle(
      id: row['id']?.toString() ?? '',
      userId: row['user_id']?.toString(),
      name: nameStr,
      make: makeStr,
      model: modelStr,
      year: (row['manufacturing_year'] as num?)?.toInt(),
      registrationNumber: row['registration_number']?.toString() ?? '',
      currentOdometer: (row['current_odometer_km'] as num?)?.toDouble() ?? 0.0,
      transmission: row['transmission']?.toString() ?? 'Automatic',
      vin: row['vin']?.toString(),
      engineNumber: row['engine_number']?.toString(),
      variant: row['variant']?.toString(),
      color: row['color']?.toString(),
      archivedAt: row['archived_at'] != null
          ? DateTime.tryParse(row['archived_at'].toString())
          : null,
      imageUrl: row['image_url']?.toString(),
      fuelType: row['fuel_type']?.toString() ?? 'Petrol',
      insuranceExpiryDate:
          _cleanDateString(row['insurance_expiry_date']?.toString()),
      pucExpiryDate: _cleanDateString(row['puc_expiry_date']?.toString()),
    );
  }

  static String _cleanDateString(String? raw) {
    if (raw == null) return '';
    final trimmed = raw.trim();
    if (trimmed.isEmpty || trimmed == 'N/A' || trimmed == 'Pending') return '';
    return trimmed;
  }

  Map<String, dynamic> toSupabaseMap(String ownerUserId) {
    final trimmedName = name.trim();
    final fallbackMake = trimmedName.isNotEmpty
        ? trimmedName.split(' ').first
        : '';
    final map = <String, dynamic>{
      'user_id': ownerUserId,
      'name': trimmedName,
      'manufacturer': make.trim().isNotEmpty ? make.trim() : fallbackMake,
      'model_name': model.trim().isNotEmpty ? model.trim() : trimmedName,
      'registration_number': registrationNumber.trim(),
      'manufacturing_year': year,
      'current_odometer_km': currentOdometer.toInt(),
      'fuel_type': fuelType,
      'transmission': transmission,
      'insurance_expiry_date':
          insuranceExpiryDate.trim().isNotEmpty ? insuranceExpiryDate.trim() : null,
      'puc_expiry_date':
          pucExpiryDate.trim().isNotEmpty ? pucExpiryDate.trim() : null,
      'updated_at': DateTime.now().toIso8601String(),
    };
    if (id.isNotEmpty && !id.startsWith('veh_') && !id.startsWith('v')) {
      map['id'] = id;
    }
    if (vin != null && vin!.isNotEmpty) map['vin'] = vin;
    if (engineNumber != null && engineNumber!.isNotEmpty) {
      map['engine_number'] = engineNumber;
    }
    if (variant != null && variant!.isNotEmpty) map['variant'] = variant;
    if (color != null && color!.isNotEmpty) map['color'] = color;
    if (archivedAt != null) map['archived_at'] = archivedAt!.toIso8601String();
    if (imageUrl != null && imageUrl!.isNotEmpty) map['image_url'] = imageUrl;
    return map;
  }
}

/// Core Account / Owner model synced with Supabase `public.profiles`.
class Owner {
  final String? id;
  final String fullName;
  final String email;
  final String phone;
  final String address;
  final String? avatarUrl;
  final String dlExpiryDate;

  Owner({
    this.id,
    required this.fullName,
    required this.email,
    this.phone = '',
    this.address = '',
    this.avatarUrl,
    this.dlExpiryDate = '',
  });

  int? get dlDaysLeft => DateHelpers.daysLeftUntil(dlExpiryDate);

  Owner copyWith({
    String? id,
    String? fullName,
    String? email,
    String? phone,
    String? address,
    String? avatarUrl,
    String? dlExpiryDate,
  }) {
    return Owner(
      id: id ?? this.id,
      fullName: fullName ?? this.fullName,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      address: address ?? this.address,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      dlExpiryDate: dlExpiryDate ?? this.dlExpiryDate,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'fullName': fullName,
      'email': email,
      'phone': phone,
      'address': address,
      'avatarUrl': avatarUrl,
      'dlExpiryDate': dlExpiryDate,
    };
  }

  factory Owner.fromMap(Map<String, dynamic> map) {
    return Owner(
      id: map['id']?.toString(),
      fullName: map['fullName']?.toString() ?? '',
      email: map['email']?.toString() ?? '',
      phone: map['phone']?.toString() ?? '',
      address: map['address']?.toString() ?? '',
      avatarUrl: map['avatarUrl']?.toString(),
      dlExpiryDate:
          Vehicle._cleanDateString(map['dlExpiryDate']?.toString()),
    );
  }

  factory Owner.fromSupabase(Map<String, dynamic> row) {
    return Owner(
      id: row['id']?.toString(),
      fullName: row['full_name']?.toString() ?? '',
      email: row['email']?.toString() ?? '',
      phone: row['phone_number']?.toString() ?? '',
      address: row['address']?.toString() ?? '',
      avatarUrl: row['avatar_url']?.toString(),
      dlExpiryDate:
          Vehicle._cleanDateString(row['dl_expiry_date']?.toString()),
    );
  }

  Map<String, dynamic> toSupabaseMap() {
    final map = <String, dynamic>{
      'full_name': fullName,
      'email': email,
      'phone_number': phone,
      'address': address,
      'dl_expiry_date':
          dlExpiryDate.trim().isNotEmpty ? dlExpiryDate.trim() : null,
      'updated_at': DateTime.now().toIso8601String(),
    };
    if (id != null && id!.isNotEmpty) {
      map['id'] = id;
    }
    if (avatarUrl != null) {
      map['avatar_url'] = avatarUrl;
    }
    return map;
  }
}

/// Completed repair checkup / expense session stored in Supabase `public.service_records`.
class ServiceRecord {
  final String id;
  final String? vehicleId;
  final String title;
  final String serviceDate;
  final double mileageKm;
  final double costAmount;
  final String serviceCentreName;
  final String category;
  final String status;
  final String notes;

  ServiceRecord({
    required this.id,
    this.vehicleId,
    required this.title,
    required this.serviceDate,
    this.mileageKm = 0.0,
    required this.costAmount,
    this.serviceCentreName = '',
    this.category = 'Repair',
    this.status = 'Completed',
    this.notes = '',
  });

  factory ServiceRecord.fromSupabase(Map<String, dynamic> row) {
    return ServiceRecord(
      id: row['id']?.toString() ?? '',
      vehicleId: row['vehicle_id']?.toString(),
      title: row['title']?.toString() ?? 'Vehicle Repair',
      serviceDate: row['service_date']?.toString() ?? DateHelpers.toIsoDate(DateTime.now()),
      mileageKm: (row['odometer_km'] as num?)?.toDouble() ?? 0.0,
      costAmount: (row['cost_amount'] as num?)?.toDouble() ?? 0.0,
      serviceCentreName: row['service_centre_name']?.toString() ?? '',
      category: row['service_category']?.toString() ?? 'Repair',
      status: 'Completed',
      notes: row['notes']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toSupabaseMap(String vehicleId) {
    final isoDate = serviceDate == 'Today'
        ? DateHelpers.toIsoDate(DateTime.now())
        : serviceDate;
    final map = <String, dynamic>{
      'vehicle_id': vehicleId,
      'title': title,
      'service_centre_name': serviceCentreName,
      'service_date': isoDate,
      'odometer_km': mileageKm.toInt(),
      'cost_amount': costAmount,
      'service_category': category,
      'notes': notes,
    };
    if (id.isNotEmpty && !id.startsWith('srv_')) {
      map['id'] = id;
    }
    return map;
  }
}

/// Customizable upcoming car repair checkup reminder stored in `public.reminders`.
class Reminder {
  final String id;
  final String vehicleId;
  final String title;
  final String? description;
  final String dueDate;
  final String? dueTime;
  final String category;
  final bool isCompleted;

  Reminder({
    required this.id,
    required this.vehicleId,
    required this.title,
    this.description,
    required this.dueDate,
    this.dueTime,
    this.category = 'Repair',
    this.isCompleted = false,
  });

  int? get daysLeft => DateHelpers.daysLeftUntil(dueDate);

  factory Reminder.fromSupabase(Map<String, dynamic> row) {
    return Reminder(
      id: row['id']?.toString() ?? '',
      vehicleId: row['vehicle_id']?.toString() ?? '',
      title: row['title']?.toString() ?? 'Repair Checkup',
      description: row['description']?.toString(),
      dueDate: row['due_date']?.toString() ?? '',
      dueTime: row['due_time']?.toString(),
      category: row['category']?.toString() ?? 'Repair',
      isCompleted: row['is_completed'] == true,
    );
  }

  Map<String, dynamic> toSupabaseMap() {
    final map = <String, dynamic>{
      'vehicle_id': vehicleId,
      'title': title,
      'description': description,
      'due_date': dueDate,
      'due_time': dueTime,
      'category': category,
      'is_completed': isCompleted,
    };
    if (id.isNotEmpty && !id.startsWith('rem_')) {
      map['id'] = id;
    }
    return map;
  }

  Reminder copyWith({
    String? id,
    String? vehicleId,
    String? title,
    String? description,
    String? dueDate,
    String? dueTime,
    String? category,
    bool? isCompleted,
  }) {
    return Reminder(
      id: id ?? this.id,
      vehicleId: vehicleId ?? this.vehicleId,
      title: title ?? this.title,
      description: description ?? this.description,
      dueDate: dueDate ?? this.dueDate,
      dueTime: dueTime ?? this.dueTime,
      category: category ?? this.category,
      isCompleted: isCompleted ?? this.isCompleted,
    );
  }
}
