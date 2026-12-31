import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_platform_interface.dart';

class CollectionStore extends InMemorySharedPreferencesStore {
  CollectionStore() : super.empty() {
    SharedPreferences.setMockInitialValues({});
    SharedPreferencesStorePlatform.instance = this;
  }

  bool failNextWrite = false;
  bool throwNextWrite = false;

  @override
  Future<bool> setValue(String valueType, String key, Object value) async {
    if (throwNextWrite) {
      throwNextWrite = false;
      throw Exception('Penyimpanan tidak tersedia');
    }
    if (failNextWrite) {
      failNextWrite = false;
      return false;
    }
    return super.setValue(valueType, key, value);
  }
}
