import 'package:flutter/material.dart';

import '../../app/locale/app_localizations.dart';

/// The News tab root (`/news`). Placeholder until the news feature lands.
class NewsPage extends StatelessWidget {
  const NewsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: const ValueKey('news_page'),
      appBar: AppBar(title: Text(context.tr('news.title'))),
      body: const SizedBox.shrink(),
    );
  }
}
