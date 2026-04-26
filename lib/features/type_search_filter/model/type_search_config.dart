class TypeSearchConfig {
  String placeholder;

  bool showCity;
  bool showSingleDate;
  bool showDateRange;
  bool showGuests;
  bool showEventType;
  bool showGender;
  bool showCapacityRange;
  bool showSeaType;

  TypeSearchConfig({
    this.placeholder = 'مدينة، فندق، شقق، قريب من...',
    this.showCity = true,
    this.showSingleDate = true,
    this.showDateRange = false,
    this.showGuests = true,
    this.showEventType = false,
    this.showGender = false,
    this.showCapacityRange = false,
    this.showSeaType = false,
  });

  factory TypeSearchConfig.fromJson(Map<String, dynamic>? json) {
    final j = json ?? {};
    return TypeSearchConfig(
      placeholder: (j['placeholder'] ?? 'مدينة، فندق، شقق، قريب من...').toString(),
      showCity: (j['show_city'] ?? true) == true,
      showSingleDate: (j['show_single_date'] ?? true) == true,
      showDateRange: (j['show_date_range'] ?? false) == true,
      showGuests: (j['show_guests'] ?? true) == true,
      showEventType: (j['show_event_type'] ?? false) == true,
      showGender: (j['show_gender'] ?? false) == true,
      showCapacityRange: (j['show_capacity_range'] ?? false) == true,
      showSeaType: (j['show_sea_type'] ?? false) == true,
    );
  }

  Map<String, dynamic> toJson() => {
        'placeholder': placeholder,
        'show_city': showCity,
        'show_single_date': showSingleDate,
        'show_date_range': showDateRange,
        'show_guests': showGuests,
        'show_event_type': showEventType,
        'show_gender': showGender,
        'show_capacity_range': showCapacityRange,
        'show_sea_type': showSeaType,
      };
}