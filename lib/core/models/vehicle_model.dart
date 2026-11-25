class Vehicle {
  final String id;
  final String? userId;
  final String name;
  final String make;
  final String model;
  final int year;
  final String registrationNumber;
  final double currentOdometer;
  final double dailyKm;
  final double totalKm;
  final String transmission;
  final String? vin;
  final String? engineNumber;
  final String? variant;
  final String? color;
  final DateTime? archivedAt;
  final String? imageUrl;

  // Care & Maintenance details
  final String lastOilChangeDate;
  final double lastOilChangeKm;
  final String nextServiceDueDate;
  final double nextServiceDueKm;
  final double tyrePressureFrontPsi;
  final double tyrePressureRearPsi;
  final String tyreCondition;
  final int batteryHealthPct;
  final String warrantyExpiryDate;
  final String freeServiceTracking;

  // Documents & Expiry
  final String rcNumber;
  final String insuranceExpiryDate;
  final int insuranceDaysLeft;
  final String pucExpiryDate;
  final int pucDaysLeft;
  final String drivingLicenceNumber;
  final String drivingLicenceExpiry;
  final double fastagBalance;
  final String fuelType;

  Vehicle({
    required this.id,
    this.userId,
    required this.name,
    required this.make,
    required this.model,
    required this.year,
    required this.registrationNumber,
    required this.currentOdometer,
    required this.dailyKm,
    required this.totalKm,
    this.transmission = 'Automatic',
    this.vin,
    this.engineNumber,
    this.variant,
    this.color,
    this.archivedAt,
    this.imageUrl,
    required this.lastOilChangeDate,
    required this.lastOilChangeKm,
    required this.nextServiceDueDate,
    required this.nextServiceDueKm,
    required this.tyrePressureFrontPsi,
    required this.tyrePressureRearPsi,
    required this.tyreCondition,
    required this.batteryHealthPct,
    required this.warrantyExpiryDate,
    required this.freeServiceTracking,
    required this.rcNumber,
    required this.insuranceExpiryDate,
    required this.insuranceDaysLeft,
    required this.pucExpiryDate,
    required this.pucDaysLeft,
    required this.drivingLicenceNumber,
    required this.drivingLicenceExpiry,
    required this.fastagBalance,
    this.fuelType = 'Petrol',
  });

  bool get isArchived => archivedAt != null;
  bool get isEmpty => name.isEmpty && registrationNumber.isEmpty;

  factory Vehicle.empty() {
    return Vehicle(
      id: '',
      name: '',
      make: '',
      model: '',
      year: DateTime.now().year,
      registrationNumber: '',
      currentOdometer: 0.0,
      dailyKm: 0.0,
      totalKm: 0.0,
      lastOilChangeDate: 'N/A',
      lastOilChangeKm: 0.0,
      nextServiceDueDate: 'Pending',
      nextServiceDueKm: 0.0,
      tyrePressureFrontPsi: 32.0,
      tyrePressureRearPsi: 32.0,
      tyreCondition: 'N/A',
      batteryHealthPct: 100,
      warrantyExpiryDate: 'N/A',
      freeServiceTracking: 'N/A',
      rcNumber: '',
      insuranceExpiryDate: 'N/A',
      insuranceDaysLeft: 0,
      pucExpiryDate: 'N/A',
      pucDaysLeft: 0,
      drivingLicenceNumber: '',
      drivingLicenceExpiry: '',
      fastagBalance: 0.0,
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
    double? dailyKm,
    double? totalKm,
    String? transmission,
    String? vin,
    String? engineNumber,
    String? variant,
    String? color,
    DateTime? archivedAt,
    String? imageUrl,
    String? lastOilChangeDate,
    double? lastOilChangeKm,
    String? nextServiceDueDate,
    double? nextServiceDueKm,
    double? tyrePressureFrontPsi,
    double? tyrePressureRearPsi,
    String? tyreCondition,
    int? batteryHealthPct,
    String? warrantyExpiryDate,
    String? freeServiceTracking,
    String? rcNumber,
    String? insuranceExpiryDate,
    int? insuranceDaysLeft,
    String? pucExpiryDate,
    int? pucDaysLeft,
    String? drivingLicenceNumber,
    String? drivingLicenceExpiry,
    double? fastagBalance,
    String? fuelType,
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
      dailyKm: dailyKm ?? this.dailyKm,
      totalKm: totalKm ?? this.totalKm,
      transmission: transmission ?? this.transmission,
      vin: vin ?? this.vin,
      engineNumber: engineNumber ?? this.engineNumber,
      variant: variant ?? this.variant,
      color: color ?? this.color,
      archivedAt: archivedAt ?? this.archivedAt,
      imageUrl: imageUrl ?? this.imageUrl,
      lastOilChangeDate: lastOilChangeDate ?? this.lastOilChangeDate,
      lastOilChangeKm: lastOilChangeKm ?? this.lastOilChangeKm,
      nextServiceDueDate: nextServiceDueDate ?? this.nextServiceDueDate,
      nextServiceDueKm: nextServiceDueKm ?? this.nextServiceDueKm,
      tyrePressureFrontPsi: tyrePressureFrontPsi ?? this.tyrePressureFrontPsi,
      tyrePressureRearPsi: tyrePressureRearPsi ?? this.tyrePressureRearPsi,
      tyreCondition: tyreCondition ?? this.tyreCondition,
      batteryHealthPct: batteryHealthPct ?? this.batteryHealthPct,
      warrantyExpiryDate: warrantyExpiryDate ?? this.warrantyExpiryDate,
      freeServiceTracking: freeServiceTracking ?? this.freeServiceTracking,
      rcNumber: rcNumber ?? this.rcNumber,
      insuranceExpiryDate: insuranceExpiryDate ?? this.insuranceExpiryDate,
      insuranceDaysLeft: insuranceDaysLeft ?? this.insuranceDaysLeft,
      pucExpiryDate: pucExpiryDate ?? this.pucExpiryDate,
      pucDaysLeft: pucDaysLeft ?? this.pucDaysLeft,
      drivingLicenceNumber: drivingLicenceNumber ?? this.drivingLicenceNumber,
      drivingLicenceExpiry: drivingLicenceExpiry ?? this.drivingLicenceExpiry,
      fastagBalance: fastagBalance ?? this.fastagBalance,
      fuelType: fuelType ?? this.fuelType,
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
      'dailyKm': dailyKm,
      'totalKm': totalKm,
      'transmission': transmission,
      'vin': vin,
      'engineNumber': engineNumber,
      'variant': variant,
      'color': color,
      'archivedAt': archivedAt?.toIso8601String(),
      'imageUrl': imageUrl,
      'lastOilChangeDate': lastOilChangeDate,
      'lastOilChangeKm': lastOilChangeKm,
      'nextServiceDueDate': nextServiceDueDate,
      'nextServiceDueKm': nextServiceDueKm,
      'tyrePressureFrontPsi': tyrePressureFrontPsi,
      'tyrePressureRearPsi': tyrePressureRearPsi,
      'tyreCondition': tyreCondition,
      'batteryHealthPct': batteryHealthPct,
      'warrantyExpiryDate': warrantyExpiryDate,
      'freeServiceTracking': freeServiceTracking,
      'rcNumber': rcNumber,
      'insuranceExpiryDate': insuranceExpiryDate,
      'insuranceDaysLeft': insuranceDaysLeft,
      'pucExpiryDate': pucExpiryDate,
      'pucDaysLeft': pucDaysLeft,
      'drivingLicenceNumber': drivingLicenceNumber,
      'drivingLicenceExpiry': drivingLicenceExpiry,
      'fastagBalance': fastagBalance,
      'fuelType': fuelType,
    };
  }

  factory Vehicle.fromMap(Map<String, dynamic> map) {
    return Vehicle(
      id: map['id']?.toString() ?? 'v1',
      userId: map['userId']?.toString(),
      name: map['name']?.toString() ?? 'BMW M340i xDrive',
      make: map['make']?.toString() ?? 'BMW',
      model: map['model']?.toString() ?? 'M340i xDrive',
      year: (map['year'] as num?)?.toInt() ?? 2024,
      registrationNumber: map['registrationNumber']?.toString() ?? 'MH02FB7777',
      currentOdometer: (map['currentOdometer'] as num?)?.toDouble() ?? 18420.0,
      dailyKm: (map['dailyKm'] as num?)?.toDouble() ?? 24.5,
      totalKm: (map['totalKm'] as num?)?.toDouble() ?? 18420.0,
      transmission: map['transmission']?.toString() ?? 'Automatic',
      vin: map['vin']?.toString(),
      engineNumber: map['engineNumber']?.toString(),
      variant: map['variant']?.toString(),
      color: map['color']?.toString(),
      archivedAt: map['archivedAt'] != null ? DateTime.tryParse(map['archivedAt'].toString()) : null,
      imageUrl: map['imageUrl']?.toString(),
      lastOilChangeDate: map['lastOilChangeDate']?.toString() ?? '18 Jan 2026',
      lastOilChangeKm: (map['lastOilChangeKm'] as num?)?.toDouble() ?? 14200.0,
      nextServiceDueDate: map['nextServiceDueDate']?.toString() ?? '18 Jul 2026',
      nextServiceDueKm: (map['nextServiceDueKm'] as num?)?.toDouble() ?? 24200.0,
      tyrePressureFrontPsi: (map['tyrePressureFrontPsi'] as num?)?.toDouble() ?? 32.0,
      tyrePressureRearPsi: (map['tyrePressureRearPsi'] as num?)?.toDouble() ?? 35.0,
      tyreCondition: map['tyreCondition']?.toString() ?? 'Good (6.2mm)',
      batteryHealthPct: (map['batteryHealthPct'] as num?)?.toInt() ?? 94,
      warrantyExpiryDate: map['warrantyExpiryDate']?.toString() ?? '15 Mar 2027',
      freeServiceTracking: map['freeServiceTracking']?.toString() ?? '2 / 3 Availed',
      rcNumber: map['rcNumber']?.toString() ?? (map['registrationNumber']?.toString() ?? 'MH02FB7777'),
      insuranceExpiryDate: map['insuranceExpiryDate']?.toString() ?? '14 Aug 2026',
      insuranceDaysLeft: (map['insuranceDaysLeft'] as num?)?.toInt() ?? 142,
      pucExpiryDate: map['pucExpiryDate']?.toString() ?? '12 Dec 2026',
      pucDaysLeft: (map['pucDaysLeft'] as num?)?.toInt() ?? 60,
      drivingLicenceNumber: map['drivingLicenceNumber']?.toString() ?? 'DL-0420110012345',
      drivingLicenceExpiry: map['drivingLicenceExpiry']?.toString() ?? '09 Oct 2031',
      fastagBalance: (map['fastagBalance'] as num?)?.toDouble() ?? 1450.0,
      fuelType: map['fuelType']?.toString() ?? 'Petrol',
    );
  }

  factory Vehicle.fromSupabase(Map<String, dynamic> row) {
    final odo = (row['current_odometer_km'] as num?)?.toDouble() ?? 0.0;
    final regNo = row['registration_number']?.toString() ?? '';
    final makeStr = row['manufacturer']?.toString() ?? 'BMW';
    final modelStr = row['model_name']?.toString() ?? 'M340i xDrive';
    final nameStr = row['name']?.toString() ?? '$makeStr $modelStr';

    return Vehicle(
      id: row['id']?.toString() ?? '',
      userId: row['user_id']?.toString(),
      name: nameStr,
      make: makeStr,
      model: modelStr,
      year: (row['manufacturing_year'] as num?)?.toInt() ?? 2024,
      registrationNumber: regNo,
      currentOdometer: odo,
      dailyKm: 24.5,
      totalKm: odo,
      transmission: row['transmission']?.toString() ?? 'Automatic',
      vin: row['vin']?.toString(),
      engineNumber: row['engine_number']?.toString(),
      variant: row['variant']?.toString(),
      color: row['color']?.toString(),
      archivedAt: row['archived_at'] != null ? DateTime.tryParse(row['archived_at'].toString()) : null,
      imageUrl: row['image_url']?.toString(),
      lastOilChangeDate: '18 Jan 2026',
      lastOilChangeKm: odo > 4000 ? odo - 4000 : 0.0,
      nextServiceDueDate: '18 Jul 2026',
      nextServiceDueKm: odo + 6000,
      tyrePressureFrontPsi: 33.0,
      tyrePressureRearPsi: 36.0,
      tyreCondition: 'Optimal (7.2mm tread depth)',
      batteryHealthPct: 94,
      warrantyExpiryDate: '15 Mar 2028',
      freeServiceTracking: 'Active BSI+ Plan',
      rcNumber: regNo,
      insuranceExpiryDate: row['insurance_expiry_date']?.toString() ?? '14 Aug 2026',
      insuranceDaysLeft: 142,
      pucExpiryDate: row['puc_expiry_date']?.toString() ?? '12 Dec 2026',
      pucDaysLeft: 60,
      drivingLicenceNumber: 'DL-042011002345',
      drivingLicenceExpiry: '28 Feb 2030',
      fastagBalance: 1450.0,
      fuelType: row['fuel_type']?.toString() ?? 'Petrol',
    );
  }

  Map<String, dynamic> toSupabaseMap(String ownerUserId) {
    final map = <String, dynamic>{
      'user_id': ownerUserId,
      'name': name,
      'manufacturer': make.isNotEmpty ? make : 'BMW',
      'model_name': model.isNotEmpty ? model : name,
      'registration_number': registrationNumber,
      'manufacturing_year': year,
      'current_odometer_km': currentOdometer.toInt(),
      'fuel_type': fuelType,
      'transmission': transmission,
      'updated_at': DateTime.now().toIso8601String(),
    };
    if (id.isNotEmpty && !id.startsWith('veh_') && !id.startsWith('v')) {
      map['id'] = id;
    }
    if (vin != null && vin!.isNotEmpty) map['vin'] = vin;
    if (engineNumber != null && engineNumber!.isNotEmpty) map['engine_number'] = engineNumber;
    if (variant != null && variant!.isNotEmpty) map['variant'] = variant;
    if (color != null && color!.isNotEmpty) map['color'] = color;
    if (archivedAt != null) map['archived_at'] = archivedAt!.toIso8601String();
    if (imageUrl != null && imageUrl!.isNotEmpty) map['image_url'] = imageUrl;
    return map;
  }
}

class Owner {
  final String? id;
  final String fullName;
  final String email;
  final String phone;
  final String address;
  final String? avatarUrl;

  Owner({
    this.id,
    required this.fullName,
    required this.email,
    required this.phone,
    required this.address,
    this.avatarUrl,
  });

  Owner copyWith({
    String? id,
    String? fullName,
    String? email,
    String? phone,
    String? address,
    String? avatarUrl,
  }) {
    return Owner(
      id: id ?? this.id,
      fullName: fullName ?? this.fullName,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      address: address ?? this.address,
      avatarUrl: avatarUrl ?? this.avatarUrl,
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
    };
  }

  factory Owner.fromMap(Map<String, dynamic> map) {
    return Owner(
      id: map['id']?.toString(),
      fullName: map['fullName']?.toString() ?? 'Victor Vance',
      email: map['email']?.toString() ?? 'victor.vance@driftcars.io',
      phone: map['phone']?.toString() ?? '+91 98201 54321',
      address: map['address']?.toString() ?? 'Penthouse 4B, Skyview Towers, Worli, Mumbai',
      avatarUrl: map['avatarUrl']?.toString(),
    );
  }

  factory Owner.fromSupabase(Map<String, dynamic> row) {
    return Owner(
      id: row['id']?.toString(),
      fullName: row['full_name']?.toString() ?? 'Car Owner',
      email: row['email']?.toString() ?? '',
      phone: row['phone_number']?.toString() ?? '+91 98201 54321',
      address: row['address']?.toString() ?? 'Penthouse 4B, Skyview Towers, Worli, Mumbai',
      avatarUrl: row['avatar_url']?.toString(),
    );
  }

  Map<String, dynamic> toSupabaseMap() {
    final map = <String, dynamic>{
      'full_name': fullName,
      'email': email,
      'phone_number': phone,
      'address': address,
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
    required this.mileageKm,
    required this.costAmount,
    required this.serviceCentreName,
    required this.category,
    required this.status,
    this.notes = '',
  });

  factory ServiceRecord.fromSupabase(Map<String, dynamic> row) {
    return ServiceRecord(
      id: row['id']?.toString() ?? '',
      vehicleId: row['vehicle_id']?.toString(),
      title: row['title']?.toString() ?? 'Vehicle Service',
      serviceDate: row['service_date']?.toString() ?? 'Today',
      mileageKm: (row['odometer_km'] as num?)?.toDouble() ?? 0.0,
      costAmount: (row['cost_amount'] as num?)?.toDouble() ?? 0.0,
      serviceCentreName: row['service_centre_name']?.toString() ?? 'Authorized Service Centre',
      category: row['service_category']?.toString() ?? 'Routine',
      status: 'Completed',
      notes: row['notes']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toSupabaseMap(String vehicleId) {
    final map = <String, dynamic>{
      'vehicle_id': vehicleId,
      'title': title,
      'service_centre_name': serviceCentreName,
      'service_date': serviceDate == 'Today'
          ? DateTime.now().toIso8601String().split('T').first
          : serviceDate,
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

class FuelRecord {
  final String id;
  final String? vehicleId;
  final String fuelDate;
  final double odometerKm;
  final double quantityLiters;
  final double pricePerLiter;
  final double totalCost;
  final String fuelStation;
  final String notes;

  FuelRecord({
    required this.id,
    this.vehicleId,
    required this.fuelDate,
    required this.odometerKm,
    required this.quantityLiters,
    required this.pricePerLiter,
    required this.totalCost,
    required this.fuelStation,
    this.notes = '',
  });

  factory FuelRecord.fromSupabase(Map<String, dynamic> row) {
    final qty = (row['quantity_litres'] as num?)?.toDouble() ?? 0.0;
    final pPerL = (row['price_per_litre'] as num?)?.toDouble() ?? 0.0;
    final total = (row['total_amount'] as num?)?.toDouble() ?? (qty * pPerL);

    return FuelRecord(
      id: row['id']?.toString() ?? '',
      vehicleId: row['vehicle_id']?.toString(),
      fuelDate: row['fill_date']?.toString() ?? 'Today',
      odometerKm: (row['odometer_km'] as num?)?.toDouble() ?? 0.0,
      quantityLiters: qty,
      pricePerLiter: pPerL,
      totalCost: total,
      fuelStation: row['fuel_station_name']?.toString() ?? 'Fuel Station',
      notes: row['notes']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toSupabaseMap(String vehicleId) {
    final map = <String, dynamic>{
      'vehicle_id': vehicleId,
      'fill_date': fuelDate == 'Today'
          ? DateTime.now().toIso8601String().split('T').first
          : fuelDate,
      'fuel_station_name': fuelStation,
      'quantity_litres': quantityLiters,
      'price_per_litre': pricePerLiter,
      'total_amount': totalCost,
      'odometer_km': odometerKm.toInt(),
      'notes': notes,
    };
    if (id.isNotEmpty && !id.startsWith('fuel_')) {
      map['id'] = id;
    }
    return map;
  }
}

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
    required this.category,
    this.isCompleted = false,
  });

  factory Reminder.fromSupabase(Map<String, dynamic> row) {
    return Reminder(
      id: row['id']?.toString() ?? '',
      vehicleId: row['vehicle_id']?.toString() ?? '',
      title: row['title']?.toString() ?? 'Reminder',
      description: row['description']?.toString(),
      dueDate: row['due_date']?.toString() ?? '',
      dueTime: row['due_time']?.toString(),
      category: row['category']?.toString() ?? 'General',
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
