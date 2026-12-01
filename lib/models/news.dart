/// 新闻数据模型
///
/// 对应接口返回的单条新闻，字段名与后端保持一致，
/// 解析时对缺失字段做了兜底，避免脏数据导致页面崩溃。
class News {
  const News({
    required this.id,
    required this.title,
    required this.summary,
    required this.content,
    required this.source,
    required this.category,
    required this.publishedAt,
  });

  final String id;
  final String title;
  final String summary;
  final String content;
  final String source;
  final String category;
  final DateTime publishedAt;

  factory News.fromJson(Map<String, dynamic> json) {
    return News(
      id: json['id'] as String? ?? '',
      title: json['title'] as String? ?? '无标题',
      summary: json['summary'] as String? ?? '',
      content: json['content'] as String? ?? '',
      source: json['source'] as String? ?? '未知来源',
      category: json['category'] as String? ?? '综合',
      publishedAt:
          DateTime.tryParse(json['publishedAt'] as String? ?? '') ??
          DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'summary': summary,
    'content': content,
    'source': source,
    'category': category,
    'publishedAt': publishedAt.toIso8601String(),
  };
}
