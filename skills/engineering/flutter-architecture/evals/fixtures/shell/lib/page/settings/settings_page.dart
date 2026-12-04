import 'package:flutter/material.dart';

import '../../app/locale/app_localizations.dart';

/// The Settings tab root (`/settings`). A static Page that says "Settings".
class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final title = context.tr('settings.title');
    return Scaffold(
      key: const ValueKey('settings_page'),
      appBar: AppBar(title: Text(title)),
      body: Center(child: Text(title)),
    );
  }
}
