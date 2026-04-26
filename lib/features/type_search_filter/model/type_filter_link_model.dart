import 'search_filter_model.dart';

class TypeFilterLinkModel {
  final int id; // link id
  final String typeId; // BIGINT -> String
  final int filterId;

  final bool isEnabled;
  final bool isRequired;
  final int sortOrder;

  final dynamic configJson; // settings per type (placeholder/min/max...)
  final SearchFilterModel filter; // joined filter info

  const TypeFilterLinkModel({
    required this.id,
    required this.typeId,
    required this.filterId,
    required this.isEnabled,
    required this.isRequired,
    required this.sortOrder,
    required this.configJson,
    required this.filter,
  });

  factory TypeFilterLinkModel.fromJson(Map<String, dynamic> j) {
    final f = SearchFilterModel.fromJson(Map<String, dynamic>.from(j));
    return TypeFilterLinkModel(
      id: int.tryParse('${j['id']}') ?? (int.tryParse('${j['link_id']}') ?? 0),
      typeId: (j['type_id'] ?? '').toString(),
      filterId: int.tryParse('${j['filter_id']}') ?? 0,
      isEnabled: (j['is_enabled'].toString() == '1' || j['is_enabled'] == true),
      isRequired: (j['is_required'].toString() == '1' || j['is_required'] == true),
      sortOrder: int.tryParse('${j['sort_order']}') ?? 0,
      configJson: j['config_json'],
      filter: f,
    );
  }
}