import 'package:shared_preferences/shared_preferences.dart'; // Жергілікті сақтау

// Жергілікті сақтау (№8 практика): тек пайдаланушы параметрлері.
// Негізгі деректер (дәрілер, кездесулер, тарих) Cloud Firestore-да сақталады.
class StorageService {
  final _prefs = SharedPreferencesAsync();

  static const _filterKey = 'medicine_filter'; // Соңғы таңдалған сүзгі
  static const _emailKey = 'last_email'; // Соңғы кірген email

  Future<String> loadFilter() async {
    return await _prefs.getString(_filterKey) ?? 'all';
  }

  Future<void> saveFilter(String filter) async {
    await _prefs.setString(_filterKey, filter);
  }

  Future<String> loadLastEmail() async {
    return await _prefs.getString(_emailKey) ?? '';
  }

  Future<void> saveLastEmail(String email) async {
    await _prefs.setString(_emailKey, email);
  }
}
