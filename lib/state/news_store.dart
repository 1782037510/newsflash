import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart' show ThemeMode;
import 'package:shared_preferences/shared_preferences.dart';

import '../data/news_repository.dart';
import '../models/news.dart';

/// 全局状态：列表数据、频道筛选、收藏、搜索历史与主题设置
///
/// 页面上通过 Provider 读取，只暴露只读属性，变更统一走方法，
/// 这样状态从哪里被改的都能追到。
class NewsStore extends ChangeNotifier {
  NewsStore({required this.repository});

  static const List<String> categories = ['全部', '科技', '国内', '国际', '体育', '生活'];

  static const String _kThemeMode = 'setting.themeMode';
  static const String _kFavorites = 'data.favorites';
  static const String _kSearchHistory = 'data.searchHistory';
  static const int _maxHistory = 10;

  final NewsRepository repository;

  List<News> _news = const <News>[];
  bool _loading = false;
  String? _error;
  String _category = '全部';
  ThemeMode _themeMode = ThemeMode.system;
  List<News> _favorites = const <News>[];
  List<String> _searchHistory = const <String>[];

  List<News> get news => _news;
  bool get loading => _loading;
  String? get error => _error;
  String get category => _category;
  ThemeMode get themeMode => _themeMode;
  List<News> get favorites => _favorites;
  List<String> get searchHistory => _searchHistory;

  Set<String> get favoriteIds =>
      _favorites.map((item) => item.id).toSet();

  bool isFavorite(String id) => favoriteIds.contains(id);

  /// 读取本地设置与收藏，App 启动时调用一次
  Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();

    final themeIndex = prefs.getInt(_kThemeMode);
    if (themeIndex != null && themeIndex < ThemeMode.values.length) {
      _themeMode = ThemeMode.values[themeIndex];
    }

    final favoritesRaw = prefs.getStringList(_kFavorites) ?? const <String>[];
    _favorites = favoritesRaw
        .map((raw) {
          final decoded = jsonDecode(raw);
          return decoded is Map<String, dynamic>
              ? News.fromJson(decoded)
              : null;
        })
        .whereType<News>()
        .toList();

    _searchHistory = prefs.getStringList(_kSearchHistory) ?? const <String>[];
    notifyListeners();
  }

  Future<void> load() async {
    _loading = true;
    _error = null;
    notifyListeners();

    try {
      _news = await repository.fetchNews(category: _category);
    } catch (error) {
      _error = '数据加载失败，请稍后重试';
      debugPrint('load failed: $error');
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<void> selectCategory(String category) async {
    if (_category == category) {
      return;
    }
    _category = category;
    await load();
  }

  Future<void> toggleFavorite(News news) async {
    if (isFavorite(news.id)) {
      _favorites = _favorites.where((item) => item.id != news.id).toList();
    } else {
      _favorites = <News>[news, ..._favorites];
    }
    notifyListeners();

    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(
      _kFavorites,
      _favorites.map((item) => jsonEncode(item.toJson())).toList(),
    );
  }

  Future<void> clearFavorites() async {
    _favorites = const <News>[];
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_kFavorites);
  }

  Future<void> addSearchTerm(String term) async {
    final trimmed = term.trim();
    if (trimmed.isEmpty) {
      return;
    }
    _searchHistory = <String>[
      trimmed,
      ..._searchHistory.where((item) => item != trimmed),
    ];
    if (_searchHistory.length > _maxHistory) {
      _searchHistory = _searchHistory.sublist(0, _maxHistory);
    }
    notifyListeners();

    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_kSearchHistory, _searchHistory);
  }

  Future<void> clearSearchHistory() async {
    _searchHistory = const <String>[];
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_kSearchHistory);
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    if (_themeMode == mode) {
      return;
    }
    _themeMode = mode;
    notifyListeners();

    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_kThemeMode, mode.index);
  }
}
