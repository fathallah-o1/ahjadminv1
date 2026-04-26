class SearchFilterModel {
  final int id;
  final String keyName;
  final String label;
  final String fieldType;
  final dynamic optionsJson;
  final dynamic defaultJson;
  final bool isActive;

  const SearchFilterModel({
    required this.id,
    required this.keyName,
    required this.label,
    required this.fieldType,
    required this.optionsJson,
    required this.defaultJson,
    required this.isActive,
  });

  factory SearchFilterModel.fromJson(Map<String, dynamic> j) {
    return SearchFilterModel(
      id: int.tryParse('${j['id']}') ?? 0,
      keyName: (j['key'] ?? '').toString(),
      label: (j['label'] ?? '').toString(),
      fieldType: (j['field_type'] ?? 'text').toString(),
      optionsJson: j['options_json'],
      defaultJson: j['default_json'],
      isActive: (j['is_active'].toString() == '1' || j['is_active'] == true),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'key': keyName,
        'label': label,
        'field_type': fieldType,
        'options_json': optionsJson,
        'default_json': defaultJson,
        'is_active': isActive,
      };
}