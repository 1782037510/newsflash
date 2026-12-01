import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'core/theme.dart';
import 'data/news_repository.dart';
import 'pages/root_page.dart';
import 'state/news_store.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final store = NewsStore(repository: NewsRepository());
  await store.init();
  await store.load();

  runApp(ChangeNotifierProvider<NewsStore>.value(
    value: store,
    child: const NewsFlashApp(),
  ));
}

class NewsFlashApp extends StatelessWidget {
  const NewsFlashApp({super.key});

  @override
  Widget build(BuildContext context) {
    final themeMode = context.watch<NewsStore>().themeMode;

    return MaterialApp(
      title: '新闻速览',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: themeMode,
      home: const RootPage(),
    );
  }
}
