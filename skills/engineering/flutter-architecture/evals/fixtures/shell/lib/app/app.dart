import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:go_router/go_router.dart';

import '../configurations.dart';
import '../router/app_go_router.dart';
import '../router/go_router_config.dart';
import 'app_controller.dart';
import 'app_dependencies.dart';
import 'bloc/app_shell_bloc.dart';
import 'bloc/app_shell_state.dart';
import 'locale/app_localizations.dart';

/// The app root.
///
/// [deps] chooses the repository implementations (R-COMP-1); [initialLocation]
/// is the first route, so tests can start anywhere:
/// `App(deps: deps, initialLocation: '/news')`.
class App extends StatefulWidget {
  const App({
    super.key,
    required this.deps,
    this.initialLocation = AppRoutePath.splash,
  });

  final AppDependencies deps;
  final String initialLocation;

  @override
  State<App> createState() => _AppState();
}

/// Lifecycle only: builds the router and the AppController once, disposes
/// them. No `setState`.
class _AppState extends State<App> {
  late final AppController _controller;
  late final GoRouter _router;

  @override
  void initState() {
    super.initState();
    _controller = AppController(AppShellBloc())..init();
    _router = GoRouterConfig(
      deps: widget.deps,
      initialLocation: widget.initialLocation,
    ).router;
  }

  @override
  void dispose() {
    _router.dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AppShellBloc, AppShellState>(
      bloc: _controller.bloc,
      builder: (context, state) => MaterialApp.router(
        title: Configurations.appTitle,
        debugShowCheckedModeBanner: false,
        theme: ThemeData(colorSchemeSeed: Colors.indigo),
        routerConfig: _router,
        locale: state.locale,
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
      ),
    );
  }
}
