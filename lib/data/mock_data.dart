import '../core/models/vehicle_model.dart';

class MockData {
  static final Vehicle initialVehicle = Vehicle(
    id: 'veh_001',
    name: 'BMW M340i xDrive',
    make: 'BMW',
    model: 'M340i xDrive LCI',
    year: 2024,
    registrationNumber: 'MH 02 FB 7777',
    currentOdometer: 18420.0,
    dailyKm: 34.5,
    totalKm: 18420.0,
    lastOilChangeDate: '18 Jan 2026',
    lastOilChangeKm: 15200.0,
    nextServiceDueDate: '25 Jul 2026',
    nextServiceDueKm: 25000.0,
    tyrePressureFrontPsi: 33.0,
    tyrePressureRearPsi: 36.0,
    tyreCondition: 'Optimal (7.2mm tread depth)',
    batteryHealthPct: 94,
    warrantyExpiryDate: '15 Mar 2028',
    freeServiceTracking: '2 of 3 Completed (Active BSI+ Plan)',
    rcNumber: 'MH02FB7777',
    insuranceExpiryDate: '14 Aug 2026',
    insuranceDaysLeft: 142,
    pucExpiryDate: '12 Dec 2026',
    pucDaysLeft: 60,
    drivingLicenceNumber: 'DL-042011002345',
    drivingLicenceExpiry: '28 Feb 2030',
    fastagBalance: 1450.0,
  );

  static final Owner initialOwner = Owner(
    fullName: 'Victor Vance',
    email: 'victor.vance@driftcars.io',
    phone: '+91 98200 45678',
    address: 'Bandra West, Mumbai, Maharashtra 400050',
  );

  static final List<ServiceRecord> initialServices = [
    ServiceRecord(
      id: 'srv_1',
      title: 'Full Synthetic Oil & Filter Replacement',
      serviceDate: '18 Jan 2026',
      mileageKm: 15200,
      costAmount: 4200,
      serviceCentreName: 'Infinity BMW Service Hub',
      category: 'Routine',
      status: 'Completed',
      notes: 'Castrol EDGE Professional 0W-30 & OEM microfilter replaced.',
    ),
    ServiceRecord(
      id: 'srv_2',
      title: 'Performance Brake Fluid & Pad Inspection',
      serviceDate: '04 Dec 2025',
      mileageKm: 13800,
      costAmount: 3850,
      serviceCentreName: 'Navnit Motors Workshop',
      category: 'Brakes',
      status: 'Completed',
      notes: 'Brembo front pads at 80% life, rear discs measured within tolerance.',
    ),
    ServiceRecord(
      id: 'srv_3',
      title: 'Tyre Rotation & High-Speed Balancing',
      serviceDate: '15 Oct 2025',
      mileageKm: 11400,
      costAmount: 1800,
      serviceCentreName: 'Michelin Precision Care',
      category: 'Tyres',
      status: 'Completed',
      notes: 'Rotated Michelin Pilot Sport 4S tyres, road-force balanced.',
    ),
    ServiceRecord(
      id: 'srv_4',
      title: 'Ceramic Foam Decontamination Wash',
      serviceDate: '28 Feb 2026',
      mileageKm: 17950,
      costAmount: 2200,
      serviceCentreName: 'Opti-Coat Studio',
      category: 'Wash',
      status: 'Completed',
      notes: 'Complete interior vacuum, leather conditioning, ceramic booster spray.',
    ),
  ];

  static final List<FuelRecord> initialFuel = [
    FuelRecord(
      id: 'fuel_1',
      fuelDate: '19 Feb 2026',
      odometerKm: 18210,
      quantityLiters: 48.5,
      pricePerLiter: 104.2,
      totalCost: 5053.7,
      fuelStation: 'Shell V-Power Bandra',
    ),
    FuelRecord(
      id: 'fuel_2',
      fuelDate: '02 Feb 2026',
      odometerKm: 17680,
      quantityLiters: 45.0,
      pricePerLiter: 104.0,
      totalCost: 4680.0,
      fuelStation: 'HPCL AutoPort Worli',
    ),
    FuelRecord(
      id: 'fuel_3',
      fuelDate: '15 Jan 2026',
      odometerKm: 17120,
      quantityLiters: 50.2,
      pricePerLiter: 103.8,
      totalCost: 5210.7,
      fuelStation: 'IndianOil XP95 BKC',
    ),
  ];
}

