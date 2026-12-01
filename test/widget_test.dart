import 'package:flutter_test/flutter_test.dart';
import 'package:newsflash/models/news.dart';

void main() {
  test('News.fromJson 能解析完整字段', () {
    final news = News.fromJson(<String, dynamic>{
      'id': 'n001',
      'title': '标题',
      'summary': '摘要',
      'content': '正文',
      'source': '来源',
      'category': '科技',
      'publishedAt': '2026-11-30T09:20:00+08:00',
    });

    expect(news.id, 'n001');
    expect(news.category, '科技');
    expect(news.publishedAt.year, 2026);
  });

  test('News.fromJson 对缺失字段有兜底', () {
    final news = News.fromJson(<String, dynamic>{});

    expect(news.title, '无标题');
    expect(news.source, '未知来源');
  });
}
