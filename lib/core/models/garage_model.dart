class Garage {
  final String id;
  final String? ownerId;
  final String name;
  final String? slug;
  final String address;
  final String area;
  final String city;
  final String state;
  final String? pincode;
  final double latitude;
  final double longitude;
  final String? phoneNumber;
  final String? email;
  final String status;
  final String verificationStatus;
  final bool isDemo;
  final double rating;
  final int totalReviews;
  final List<String> services;

  Garage({
    required this.id,
    this.ownerId,
    required this.name,
    this.slug,
    required this.address,
    required this.area,
    this.city = 'Mumbai',
    this.state = 'Maharashtra',
    this.pincode,
    required this.latitude,
    required this.longitude,
    this.phoneNumber,
    this.email,
    this.status = 'active',
    this.verificationStatus = 'demo',
    this.isDemo = false,
    this.rating = 0.0,
    this.totalReviews = 0,
    this.services = const [],
  });

  factory Garage.fromSupabase(Map<String, dynamic> row, [List<String>? serviceNames]) {
    return Garage(
      id: row['id']?.toString() ?? '',
      ownerId: row['owner_id']?.toString(),
      name: row['name']?.toString() ?? 'Drift Garage',
      slug: row['slug']?.toString(),
      address: row['address']?.toString() ?? '',
      area: row['area']?.toString() ?? 'Mumbai',
      city: row['city']?.toString() ?? 'Mumbai',
      state: row['state']?.toString() ?? 'Maharashtra',
      pincode: row['pincode']?.toString(),
      latitude: (row['latitude'] as num?)?.toDouble() ?? 19.0760,
      longitude: (row['longitude'] as num?)?.toDouble() ?? 72.8777,
      phoneNumber: row['phone_number']?.toString(),
      email: row['email']?.toString(),
      status: row['status']?.toString() ?? 'active',
      verificationStatus: row['verification_status']?.toString() ?? 'demo',
      isDemo: row['is_demo'] == true,
      rating: (row['rating'] as num?)?.toDouble() ?? 0.0,
      totalReviews: (row['total_reviews'] as num?)?.toInt() ?? 0,
      services: serviceNames ?? [],
    );
  }
}
