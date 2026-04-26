class AmenityModel {
  final int id;
  final String name;
  final String slug;
  final String? icon;
  final bool isActive;
  final int sortOrder;

  AmenityModel({
    required this.id,
    required this.name,
    required this.slug,
    required this.icon,
    required this.isActive,
    required this.sortOrder,
  });

  factory AmenityModel.fromJson(Map<String, dynamic> j) {
    return AmenityModel(
      id: int.tryParse('${j['id']}') ?? (j['id'] as int? ?? 0),
      name: (j['name'] ?? '').toString(),
      slug: (j['slug'] ?? '').toString(),
      icon: (j['icon'] == null || '${j['icon']}'.trim().isEmpty) ? null : j['icon'].toString(),
      isActive: (j['is_active']?.toString() == '1') || (j['is_active'] == true),
      sortOrder: int.tryParse('${j['sort_order']}') ?? 0,
    );
  }
}
