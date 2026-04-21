import 'package:hive/hive.dart';

class UserPrefs {
  static Box? _box;

  static Future<void> init() async {
    _box = await Hive.openBox('user_prefs');
  }

  static String get name => _box?.get('name', defaultValue: '') ?? '';
  static String get email => _box?.get('email', defaultValue: '') ?? '';
  static bool get isOnboarded => _box?.get('onboarded', defaultValue: false) ?? false;

  static Future<void> saveProfile({required String name, required String email}) async {
    await _box?.put('name', name);
    await _box?.put('email', email);
    await _box?.put('onboarded', true);
  }
}
