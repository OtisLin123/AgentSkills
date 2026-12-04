import 'package:flutter/material.dart';

import '../../app/app_dependencies.dart';
import '../../app/locale/app_localizations.dart';
import '../../router/app_navigator.dart';
import 'splash_page_factory.dart';

/// Shown on cold start; leaves for the first tab (News) once startup is done.
///
/// `StatefulWidget` only for lifecycle (R-PAGE-5): `initState` calls the
/// factory once and starts the startup. No `setState`.
class SplashPage extends StatefulWidget {
  const SplashPage({super.key, required this.deps});

  final AppDependencies deps;

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage> {
  @override
  void initState() {
    super.initState();
    _start(SplashPageFactory(widget.deps).create());
  }

  Future<void> _start(SplashStartup startup) async {
    await startup();
    if (!mounted) return;
    await AppNavigator.openNews(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: const ValueKey('splash_page'),
      body: Center(
        child: Text(
          context.tr('app.title'),
          style: Theme.of(context).textTheme.headlineLarge,
        ),
      ),
    );
  }
}
