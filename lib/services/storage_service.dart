import 'local_database_service.dart';

class StorageService {
  static final StorageService _instance = StorageService._internal();
  factory StorageService() => _instance;
  StorageService._internal();

  final LocalDatabaseService _localDb = LocalDatabaseService();

  // App settings keys
  static const String _themeKey = 'app_theme';
  static const String _languageKey = 'app_language';
  static const String _firstLaunchKey = 'first_launch';
  static const String _onboardingCompletedKey = 'onboarding_completed';
  static const String _plannerSetupCompletedKey = 'planner_setup_completed';

  // Planner related keys
  static const String _defaultPlatformKey = 'default_platform';
  static const String _defaultContentTypeKey = 'default_content_type';
  static const String _defaultLanguageKey = 'default_planner_language';

  // Creator info keys
  static const String _creatorNameKey = 'creator_name';
  static const String _creatorBioKey = 'creator_bio';
  static const String _socialHandleKey = 'social_handle';
  static const String _contactEmailKey = 'contact_email';
  static const String _creatorLogoKey = 'creator_logo';

  // App Settings
  Future<void> setTheme(String theme) async {
    await _localDb.setSetting(_themeKey, theme);
  }

  Future<String?> getTheme() async {
    return await _localDb.getSetting(_themeKey);
  }

  Future<void> setLanguage(String language) async {
    await _localDb.setSetting(_languageKey, language);
  }

  Future<String?> getLanguage() async {
    return await _localDb.getSetting(_languageKey);
  }

  Future<void> setFirstLaunch(bool isFirstLaunch) async {
    await _localDb.setSetting(_firstLaunchKey, isFirstLaunch.toString());
  }

  Future<bool> isFirstLaunch() async {
    final value = await _localDb.getSetting(_firstLaunchKey);
    return value == null ? true : value == 'true';
  }

  Future<void> setOnboardingCompleted(bool completed) async {
    await _localDb.setSetting(_onboardingCompletedKey, completed.toString());
  }

  Future<bool> isOnboardingCompleted() async {
    final value = await _localDb.getSetting(_onboardingCompletedKey);
    return value == 'true';
  }

  Future<void> setPlannerSetupCompleted(bool completed) async {
    await _localDb.setSetting(_plannerSetupCompletedKey, completed.toString());
  }

  Future<bool> isPlannerSetupCompleted() async {
    final value = await _localDb.getSetting(_plannerSetupCompletedKey);
    return value == 'true';
  }

  // Planner Defaults
  Future<void> setDefaultPlatform(String platform) async {
    await _localDb.setSetting(_defaultPlatformKey, platform);
  }

  Future<String?> getDefaultPlatform() async {
    return await _localDb.getSetting(_defaultPlatformKey);
  }

  Future<void> setDefaultContentType(String type) async {
    await _localDb.setSetting(_defaultContentTypeKey, type);
  }

  Future<String?> getDefaultContentType() async {
    return await _localDb.getSetting(_defaultContentTypeKey);
  }

  Future<void> setDefaultLanguage(String language) async {
    await _localDb.setSetting(_defaultLanguageKey, language);
  }

  Future<String?> getDefaultLanguage() async {
    return await _localDb.getSetting(_defaultLanguageKey);
  }

  // Creator Information
  Future<void> setCreatorName(String name) async {
    final info = await _localDb.getBusinessInfo() ?? {};
    await _localDb.saveBusinessInfo({...info, 'name': name});
  }

  Future<String?> getCreatorName() async {
    final info = await _localDb.getBusinessInfo();
    return info?['name'];
  }

  Future<void> setCreatorBio(String bio) async {
    final info = await _localDb.getBusinessInfo() ?? {};
    await _localDb.saveBusinessInfo({...info, 'address': bio});
  }

  Future<String?> getCreatorBio() async {
    final info = await _localDb.getBusinessInfo();
    return info?['address']; // Reusing the 'address' column for bio
  }

  Future<void> setSocialHandle(String handle) async {
    final info = await _localDb.getBusinessInfo() ?? {};
    await _localDb.saveBusinessInfo({...info, 'phone': handle});
  }

  Future<String?> getSocialHandle() async {
    final info = await _localDb.getBusinessInfo();
    return info?['phone']; // Reusing the 'phone' column for social handle
  }

  Future<void> setContactEmail(String email) async {
    final info = await _localDb.getBusinessInfo() ?? {};
    await _localDb.saveBusinessInfo({...info, 'email': email});
  }

  Future<String?> getContactEmail() async {
    final info = await _localDb.getBusinessInfo();
    return info?['email'];
  }

  Future<void> setCreatorLogo(String logoPath) async {
    final info = await _localDb.getBusinessInfo() ?? {};
    await _localDb.saveBusinessInfo({...info, 'logoPath': logoPath});
  }

  Future<String?> getCreatorLogo() async {
    final info = await _localDb.getBusinessInfo();
    return info?['logoPath'];
  }

  // Generic methods
  Future<void> setString(String key, String value) async {
    await _localDb.setSetting(key, value);
  }

  Future<String?> getString(String key) async {
    return await _localDb.getSetting(key);
  }

  Future<void> setInt(String key, int value) async {
    await _localDb.setSetting(key, value.toString());
  }

  Future<int?> getInt(String key) async {
    final value = await _localDb.getSetting(key);
    return int.tryParse(value ?? '');
  }

  Future<void> setBool(String key, bool value) async {
    await _localDb.setSetting(key, value.toString());
  }

  Future<bool?> getBool(String key) async {
    final value = await _localDb.getSetting(key);
    if (value == null) return null;
    return value == 'true';
  }

  Future<void> remove(String key) async {
    await _localDb.removeSetting(key);
  }

  Future<void> clearAllData() async {
    await _localDb.clearAllSettings();
  }
}
