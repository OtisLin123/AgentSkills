import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_example/app/app_dependencies.dart';
import 'package:flutter_example/app/app_shell/app_shell_bloc.dart';
import 'package:flutter_example/app/app_shell/app_shell_state.dart';
import 'package:flutter_example/app/controller/app_controller.dart';
import 'package:flutter_example/app/locale/app_localizations.dart';
import 'package:flutter_example/app/locale/supports_locale.dart';
import 'package:flutter_example/app/theme/app_theme.dart';
import 'package:flutter_example/app/theme/color_style.dart';
import 'package:flutter_example/router/go_router_config.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:go_router/go_router.dart';

void main() {
  runApp(AppWidget(deps: AppDependencies.fromEnvironment()));
}

class AppWidget extends StatefulWidget {
  const AppWidget({super.key, required this.deps, this.initialLocation});

  final AppDependencies deps;

  /// Tests start anywhere: `AppWidget(deps: deps, initialLocation: '/sample')`.
  final String? initialLocation;

  @override
  State<StatefulWidget> createState() => _AppWidgetState();
}

class _AppWidgetState extends State<AppWidget> {
  late final GoRouter _router = createGoRouter(
    deps: widget.deps,
    initialLocation: widget.initialLocation,
  );

  @override
  void initState() {
    super.initState();
    AppController.instance.init(
      appShellBloc: AppShellBloc(
        AppShellState(
          locale: SupportsLocale().getSupportLocaleList().first,
          userTag: AppDependencies.useMock ? AppDependencies.mockUserTag : '',
        ),
      ),
    );
  }

  @override
  void dispose() {
    _router.dispose();
    AppController.instance.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AppShellBloc, AppShellState>(
      bloc: AppController.instance.appShellBloc,
      builder: (event, state) {
        return MaterialApp.router(
          builder: (context, child) {
            final TextScaler scaler = MediaQuery.textScalerOf(context);
            return MediaQuery(
              data: MediaQuery.of(context).copyWith(
                textScaler: scaler.clamp(
                  minScaleFactor: 0.9,
                  maxScaleFactor: 2,
                ),
              ),
              child: AnnotatedRegion<SystemUiOverlayStyle>(
                value: const SystemUiOverlayStyle(
                  systemStatusBarContrastEnforced: true,
                  systemNavigationBarColor: ColorStyle.surface,
                  systemNavigationBarDividerColor: ColorStyle.surface,
                  systemNavigationBarIconBrightness: Brightness.dark,
                  statusBarIconBrightness: Brightness.dark,
                ),
                // Tapping anywhere outside a text field closes the keyboard,
                // app-wide; no screen does this on its own.
                child: GestureDetector(
                  behavior: HitTestBehavior.translucent,
                  onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
                  child: child!,
                ),
              ),
            );
          },
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
          ],
          supportedLocales: SupportsLocale().getSupportLocaleList(),
          localeResolutionCallback: (deviceLocale, supportedLocales) {
            for (var locale in supportedLocales) {
              if (state.locale.toLanguageTag() == locale.toLanguageTag()) {
                return state.locale;
              }
            }
            return supportedLocales.first;
          },
          theme: lightTheme,
          routerConfig: _router,
          title: 'Sample App',
          debugShowCheckedModeBanner: false,
        );
      },
    );
  }
}
