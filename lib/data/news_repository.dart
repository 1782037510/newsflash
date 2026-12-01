import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/services.dart' show rootBundle;

import '../core/api_client.dart';
import '../models/news.dart';

/// 新闻数据仓库
///
/// 默认读取随包发布的示例数据，保证课堂演示没有网络也能跑起来；
/// 把 [useRemote] 置为 true 后走真实接口，接口异常时自动回退到本地数据。
class NewsRepository {
  NewsRepository({ApiClient? client, this.useRemote = false})
    : _client = client ?? ApiClient();

  static const String _mockAsset = 'assets/data/mock_news.json';

  final ApiClient _client;
  final bool useRemote;

  /// 按频道拉取新闻列表，category 为空或“全部”时返回全量。
  Future<List<News>> fetchNews({String? category}) async {
    if (useRemote) {
      try {
        final response = await _client.dio.get<Map<String, dynamic>>(
          '/news',
          queryParameters: <String, dynamic>{
            if (category != null && category != '全部') 'category': category,
          },
        );
        final data = response.data?['data'];
        if (data is List && data.isNotEmpty) {
          return data
              .map((item) => News.fromJson(item as Map<String, dynamic>))
              .toList();
        }
      } on DioException {
        // 接口不可用：落到本地数据，不影响页面展示
      }
    }

    final all = await _loadLocal();
    if (category == null || category.isEmpty || category == '全部') {
      return all;
    }
    return all.where((item) => item.category == category).toList();
  }

  /// 本地关键字检索，标题、摘要与频道都参与匹配。
  Future<List<News>> search(String keyword) async {
    final query = keyword.trim();
    if (query.isEmpty) {
      return const <News>[];
    }
    final all = await fetchNews();
    return all
        .where(
          (item) =>
              item.title.contains(query) ||
              item.summary.contains(query) ||
              item.category.contains(query),
        )
        .toList();
  }

  Future<List<News>> _loadLocal() async {
    final raw = await rootBundle.loadString(_mockAsset);
    final decoded = jsonDecode(raw);
    if (decoded is! List) {
      return const <News>[];
    }
    return decoded
        .map((item) => News.fromJson(item as Map<String, dynamic>))
        .toList();
  }
}
