import 'package:hive_flutter/hive_flutter.dart';
import 'package:get/get.dart';
import '../../utils/constants/app_constants.dart';

class LocalStorageProvider extends GetxService {
  late Box _box;

  Future<LocalStorageProvider> init() async {
    await Hive.initFlutter();
    _box = await Hive.openBox('app_storage');
    return this;
  }

  // Token management
  Future<void> saveToken(String token) async {
    await _box.put(AppConstants.tokenKey, token);
  }

  Future<String?> getToken() async {
    return _box.get(AppConstants.tokenKey);
  }

  Future<void> clearToken() async {
    await _box.delete(AppConstants.tokenKey);
  }

  // User data management
  Future<void> saveUser(Map<String, dynamic> userData) async {
    await _box.put(AppConstants.userKey, userData);
  }

  Future<Map<String, dynamic>?> getUser() async {
    final userData = _box.get(AppConstants.userKey);
    return userData != null ? Map<String, dynamic>.from(userData) : null;
  }

  Future<void> clearUser() async {
    await _box.delete(AppConstants.userKey);
  }

  // Drafts management
  Future<void> saveDraft(String draftId, Map<String, dynamic> draftData) async {
    final drafts = getDrafts();
    drafts[draftId] = draftData;
    await _box.put(AppConstants.draftsKey, drafts);
  }

  Map<String, dynamic> getDrafts() {
    final drafts = _box.get(AppConstants.draftsKey);
    return drafts != null ? Map<String, dynamic>.from(drafts) : {};
  }

  Future<void> deleteDraft(String draftId) async {
    final drafts = getDrafts();
    drafts.remove(draftId);
    await _box.put(AppConstants.draftsKey, drafts);
  }

  Future<void> clearDrafts() async {
    await _box.delete(AppConstants.draftsKey);
  }

  // Settings management
  Future<void> saveSettings(Map<String, dynamic> settings) async {
    await _box.put(AppConstants.settingsKey, settings);
  }

  Map<String, dynamic> getSettings() {
    final settings = _box.get(AppConstants.settingsKey);
    return settings != null ? Map<String, dynamic>.from(settings) : {
      'theme': 'dark',
      'language': 'en',
      'autoSave': true,
      'notifications': true,
    };
  }

  // Generic storage methods
  Future<void> save(String key, dynamic value) async {
    await _box.put(key, value);
  }

  T? get<T>(String key) {
    return _box.get(key);
  }

  Future<void> remove(String key) async {
    await _box.delete(key);
  }

  List<String> getKeys() {
    return _box.keys.cast<String>().toList();
  }

  bool containsKey(String key) {
    return _box.containsKey(key);
  }

  // Clear all data
  Future<void> clearAll() async {
    await _box.clear();
  }

  // Recent projects
  Future<void> addRecentProject(Map<String, dynamic> project) async {
    List<dynamic> recentProjects = _box.get('recent_projects', defaultValue: []);
    
    // Remove if already exists
    recentProjects.removeWhere((p) => p['id'] == project['id']);
    
    // Add to beginning
    recentProjects.insert(0, project);
    
    // Keep only last 10
    if (recentProjects.length > 10) {
      recentProjects = recentProjects.take(10).toList();
    }
    
    await _box.put('recent_projects', recentProjects);
  }

  List<Map<String, dynamic>> getRecentProjects() {
    final projects = _box.get('recent_projects', defaultValue: []);
    return List<Map<String, dynamic>>.from(projects);
  }

  // Cache management
  Future<void> cacheData(String key, dynamic data, {Duration? ttl}) async {
    final cacheEntry = {
      'data': data,
      'timestamp': DateTime.now().millisecondsSinceEpoch,
      'ttl': ttl?.inMilliseconds,
    };
    await _box.put('cache_$key', cacheEntry);
  }

  T? getCachedData<T>(String key) {
    final cacheEntry = _box.get('cache_$key');
    if (cacheEntry == null) return null;
    
    final timestamp = cacheEntry['timestamp'] as int;
    final ttl = cacheEntry['ttl'] as int?;
    
    if (ttl != null) {
      final now = DateTime.now().millisecondsSinceEpoch;
      if (now - timestamp > ttl) {
        // Cache expired
        _box.delete('cache_$key');
        return null;
      }
    }
    
    return cacheEntry['data'] as T?;
  }

  Future<void> clearCache() async {
    final keys = _box.keys.where((key) => key.toString().startsWith('cache_')).toList();
    for (final key in keys) {
      await _box.delete(key);
    }
  }
}
