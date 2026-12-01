# 新闻速览 newsflash

一个用 Flutter 写的新闻类移动应用，是《移动应用开发》课程作业。包含新闻列表、频道筛选、详情阅读、关键字搜索、收藏与主题切换，支持 Android、iOS 与 Web 三端。

## 功能

- **首页**：频道切换（全部 / 科技 / 国内 / 国际 / 体育 / 生活）、下拉刷新、新闻卡片列表
- **详情**：标题、频道、来源与时间，正文分段排版，右上角一键收藏
- **搜索**：按标题、摘要或频道检索，自动记录最近 10 条搜索词，可清空
- **收藏**：本地持久化，重启 App 不丢，支持单条取消与一键清空
- **我的**：主题跟随系统 / 浅色 / 深色，清空搜索历史与收藏
- **适配**：Material 3 配色，明暗两套主题，移动端与网页端同一套代码

## 目录结构

```
lib/
├── main.dart                  应用入口：初始化状态、注入 Provider、装配主题
├── core/
│   ├── api_client.dart        dio 客户端，统一 baseUrl、超时与拦截器
│   ├── theme.dart             颜色种子 + 明暗主题、卡片与导航栏样式
│   └── formatters.dart        发布时间转“几分钟前 / 昨天”等相对时间
├── models/
│   └── news.dart              新闻模型与 JSON 解析（含缺字段兜底）
├── data/
│   └── news_repository.dart   数据仓库：远程接口与本地示例数据两种来源
├── state/
│   └── news_store.dart        全局状态：列表、频道、收藏、搜索历史、主题
├── pages/
│   ├── root_page.dart         底部导航 + IndexedStack 四个页面
│   ├── home_page.dart         首页列表与频道栏
│   ├── news_detail_page.dart  详情页
│   ├── search_page.dart       搜索页与最近搜索
│   ├── favorites_page.dart    收藏页
│   └── profile_page.dart      我的：外观与数据管理
└── widgets/
    ├── news_card.dart         新闻卡片（标题 / 摘要 / 来源 / 收藏）
    └── empty_view.dart        空状态占位

assets/data/mock_news.json     随包发布的示例新闻数据
test/                          模型解析测试 + 首屏渲染冒烟测试
```

## 技术要点

- **状态管理**：`ChangeNotifier` + `provider`，页面只读状态、通过方法改状态，避免散落的 setState
- **网络层**：`dio` 统一在 `ApiClient` 里配置超时与公共请求头，鉴权位置预留在 `onRequest`
- **本地存储**：`shared_preferences` 保存收藏、搜索历史、主题设置；收藏直接序列化为 JSON，避免只存 id 导致详情失效
- **数据兜底**：远程接口异常时自动回退到随包数据，保证断网也能演示
- **列表复用**：四个页面放在 `IndexedStack` 中常驻，切换标签不丢滚动位置

## 运行

```bash
flutter pub get
flutter run                 # 连接真机或模拟器
flutter run -d chrome       # 浏览器里预览
flutter build apk --debug   # 打包测试包
flutter test                # 运行测试
```

应用包名 `com.newsflash.app`，应用名“新闻速览”。

## 数据说明

默认读取 `assets/data/mock_news.json` 里的 10 条示例数据，不需要网络。要接真实接口时，改两处即可：

1. `lib/core/api_client.dart` 里的 `defaultBaseUrl` 换成自己的后端地址；
2. `lib/data/news_repository.dart` 构造参数 `useRemote: true`。

接口约定：`GET /news?category=科技` 返回 `{ "data": [ { "id", "title", "summary", "content", "source", "category", "publishedAt" } ] }`。
