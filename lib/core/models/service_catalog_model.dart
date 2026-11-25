class ServiceCatalogItem {
  final String id;
  final String name;
  final String slug;
  final String icon;
  final int sortOrder;
  final bool isActive;
  final bool isOther;

  ServiceCatalogItem({
    required this.id,
    required this.name,
    required this.slug,
    required this.icon,
    required this.sortOrder,
    this.isActive = true,
    this.isOther = false,
  });

  factory ServiceCatalogItem.fromSupabase(Map<String, dynamic> row) {
    return ServiceCatalogItem(
      id: row['id']?.toString() ?? '',
      name: row['name']?.toString() ?? '',
      slug: row['slug']?.toString() ?? '',
      icon: row['icon']?.toString() ?? 'build_rounded',
      sortOrder: (row['sort_order'] as num?)?.toInt() ?? 0,
      isActive: row['is_active'] ?? true,
      isOther: row['is_other'] ?? false,
    );
  }
}
