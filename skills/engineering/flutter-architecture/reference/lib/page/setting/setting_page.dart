import 'package:flutter/material.dart';
import 'package:flutter_example/app/controller/app_controller.dart';
import 'package:flutter_example/app/locale/app_localizations.dart';

/// Static Page: nothing to construct, so no factory.
class SettingPage extends StatelessWidget {
  const SettingPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('setting_title'.tr(context))),
      body: ListView(
        children: [
          ListTile(
            title: Text('setting_language_en'.tr(context)),
            onTap: () => AppController.instance.setLocale(Locale('en', 'US')),
          ),
          ListTile(
            title: Text('setting_language_zh'.tr(context)),
            onTap: () => AppController.instance.setLocale(Locale('zh', 'TW')),
          ),
        ],
      ),
    );
  }
}
