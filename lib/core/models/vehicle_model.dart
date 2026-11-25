class Vehicle {
  final String id;
  final String name;
  final String make;
  final String model;
  final int year;
  final String registrationNumber;
  final double currentOdometer;
  final double dailyKm;
  final double totalKm;
  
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
    required this.name,
    required this.make,
    required this.model,
    required this.year,
    required this.registrationNumber,
    required this.currentOdometer,
    required this.dailyKm,
    required this.totalKm,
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

  Vehicle copyWith({
    String? name,
    String? registrationNumber,
    double? currentOdometer,
    double? totalKm,
    double? fastagBalance,
    String? fuelType,
  }) {
    return Vehicle(
      id: id,
      name: name ?? this.name,
      make: make,
      model: model,
      year: year,
      registrationNumber: registrationNumber ?? this.registrationNumber,
      currentOdometer: currentOdometer ?? this.currentOdometer,
      dailyKm: dailyKm,
      totalKm: totalKm ?? this.totalKm,
      lastOilChangeDate: lastOilChangeDate,
      lastOilChangeKm: lastOilChangeKm,
      nextServiceDueDate: nextServiceDueDate,
      nextServiceDueKm: nextServiceDueKm,
      tyrePressureFrontPsi: tyrePressureFrontPsi,
      tyrePressureRearPsi: tyrePressureRearPsi,
      tyreCondition: tyreCondition,
      batteryHealthPct: batteryHealthPct,
      warrantyExpiryDate: warrantyExpiryDate,
      freeServiceTracking: freeServiceTracking,
      rcNumber: rcNumber,
      insuranceExpiryDate: insuranceExpiryDate,
      insuranceDaysLeft: insuranceDaysLeft,
      pucExpiryDate: pucExpiryDate,
      pucDaysLeft: pucDaysLeft,
      drivingLicenceNumber: drivingLicenceNumber,
      drivingLicenceExpiry: drivingLicenceExpiry,
      fastagBalance: fastagBalance ?? this.fastagBalance,
      fuelType: fuelType ?? this.fuelType,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'make': make,
      'model': model,
      'year': year,
      'registrationNumber': registrationNumber,
      'currentOdometer': currentOdometer,
      'dailyKm': dailyKm,
      'totalKm': totalKm,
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
      name: map['name']?.toString() ?? 'BMW M340i xDrive',
      make: map['make']?.toString() ?? 'BMW',
      model: map['model']?.toString() ?? 'M340i xDrive',
      year: (map['year'] as num?)?.toInt() ?? 2024,
      registrationNumber: map['registrationNumber']?.toString() ?? 'MH02FB7777',
      currentOdometer: (map['currentOdometer'] as num?)?.toDouble() ?? 18420.0,
      dailyKm: (map['dailyKm'] as num?)?.toDouble() ?? 24.5,
      totalKm: (map['totalKm'] as num?)?.toDouble() ?? 18420.0,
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
      rcNumber: map['rcNumber']?.toString() ?? 'MH02FB7777',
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
}

class Owner {
  final String fullName;
  final String email;
  final String phone;
  final String address;

  Owner({
    required this.fullName,
    required this.email,
    required this.phone,
    required this.address,
  });

  Owner copyWith({
    String? fullName,
    String? email,
    String? phone,
    String? address,
  }) {
    return Owner(
      fullName: fullName ?? this.fullName,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      address: address ?? this.address,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'fullName': fullName,
      'email': email,
      'phone': phone,
      'address': address,
    };
  }

  factory Owner.fromMap(Map<String, dynamic> map) {
    return Owner(
      fullName: map['fullName']?.toString() ?? 'Victor Vance',
      email: map['email']?.toString() ?? 'victor.vance@driftcars.io',
      phone: map['phone']?.toString() ?? '+91 98201 54321',
      address: map['address']?.toString() ?? 'Penthouse 4B, Skyview Towers, Worli, Mumbai',
    );
  }
}

class ServiceRecord {
  final String id;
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
    required this.title,
    required this.serviceDate,
    required this.mileageKm,
    required this.costAmount,
    required this.serviceCentreName,
    required this.category,
    required this.status,
    this.notes = '',
  });
}

class FuelRecord {
  final String id;
  final String fuelDate;
  final double odometerKm;
  final double quantityLiters;
  final double pricePerLiter;
  final double totalCost;
  final String fuelStation;

  FuelRecord({
    required this.id,
    required this.fuelDate,
    required this.odometerKm,
    required this.quantityLiters,
    required this.pricePerLiter,
    required this.totalCost,
    required this.fuelStation,
  });
}

