class AdminPendingProperty {
  final int id;
  final String title;
  final String typeName;
  final String status; // pending
  final String? coverUrl;
  final String? createdAt;
  final int imagesCount;

  AdminPendingProperty({
    required this.id,
    required this.title,
    required this.typeName,
    required this.status,
    required this.coverUrl,
    required this.createdAt,
    required this.imagesCount,
  });

  factory AdminPendingProperty.fromJson(Map<String, dynamic> j) {
    return AdminPendingProperty(
      id: int.tryParse('${j['id']}') ?? 0,
      title: (j['title'] ?? j['name'] ?? '').toString(),
      typeName: (j['type_name'] ?? j['type'] ?? '').toString(),
      status: (j['status'] ?? 'pending').toString(),
      coverUrl: (j['cover_url'] ?? j['cover'] ?? j['image_url'])?.toString(),
      createdAt: (j['created_at'] ?? j['submitted_at'] ?? '')?.toString(),
      imagesCount: int.tryParse('${j['images'] ?? j['images_count'] ?? 0}') ?? 0,
    );
  }
}
