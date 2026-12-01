import 'package:flutter_test/flutter_test.dart';
import 'package:newsflash/data/news_repository.dart';
import 'package:newsflash/main.dart';
import 'package:newsflash/state/news_store.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('应用启动后能渲染首页与底部导航', (tester) async {
    SharedPreferences.setMockInitialValues(<String, Object>{});

    final store = NewsStore(repository: NewsRepository());
    await store.init();
    await store.load();

    await tester.pumpWidget(
      ChangeNotifierProvider<NewsStore>.value(
        value: store,
        child: const NewsFlashApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('新闻速览'), findsWidgets);
    expect(find.text('首页'), findsWidgets);
    expect(find.text('收藏'), findsWidgets);
  });
}
