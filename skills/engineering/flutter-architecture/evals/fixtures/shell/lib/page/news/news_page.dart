import 'package:flutter/material.dart';
import 'package:news_app/app/locale/app_localizations.dart';

/// Placeholder for the News tab until the feature is built.
class NewsPage extends StatelessWidget {
  const NewsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(appBar: AppBar(title: Text('news_title'.tr(context))));
  }
}
