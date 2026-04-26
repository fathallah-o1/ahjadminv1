class PropertyTypeModel {
  final int id;
  final String name;
  final String slug;
  final bool isActive;
  final int sortOrder;

  PropertyTypeModel({
    required this.id,
    required this.name,
    required this.slug,
    required this.isActive,
    required this.sortOrder,
  });

  factory PropertyTypeModel.fromJson(Map<String, dynamic> j) {
    return PropertyTypeModel(
      id: int.tryParse('${j['id']}') ?? (j['id'] as int? ?? 0),
      name: (j['name'] ?? '').toString(),
      slug: (j['slug'] ?? '').toString(),
      isActive: (j['is_active']?.toString() == '1') || (j['is_active'] == true),
      sortOrder: int.tryParse('${j['sort_order']}') ?? 0,
    );
  }
}
