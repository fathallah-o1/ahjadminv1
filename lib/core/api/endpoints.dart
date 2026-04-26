class Endpoints {
  static const baseUrl = 'https://evoranta.ly/ahjezli/ahjezli_admin';

  static const adminLogin = '/login.php';
  static const types = '/property_types.php';
  static const settings = '/platform_settings.php';
  static const amenities = '/amenities.php';
  static const typeAmenities = '/type_amenities.php';

  // ===============================
  // 🔹 Property Review (Pending)
  // ===============================
  static const pendingProperties = '/properties_pending.php';
  static const propertyDetails = '/property_details.php'; // ?property_id=1
  static const approveProperty = '/property_approve.php';
  static const rejectProperty = '/property_reject.php';

  // ===============================
  // ✅ NEW: Search Filter Config per Type
  // ===============================
  static const typeSearchConfig = '/type_search_config.php';
  static const searchFilters = '/search_filters.php';        // ✅ NEW CRUD
  static const typeSearchFilters = '/type_search_filters.php'; // ✅ NEW per type

      // ===============================
  // 🔹 Admin: Search Filters
  // ===============================
  static const String adminSearchFilters = '/search_filters.php';
  static const String adminTypeSearchFilters = '/type_search_filters_admin.php';
  
}