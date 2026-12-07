import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:news_app/app/bloc/app_shell_bloc.dart';
import 'package:news_app/app/bloc/app_shell_event.dart';
import 'package:news_app/app/bloc/app_shell_state.dart';

void main() {
  test('starts following the device locale', () async {
    final bloc = AppShellBloc();
    expect(bloc.state.locale, isNull);
    await bloc.close();
  });

  test('AppShellLocaleChanged sets and clears the locale', () async {
    final bloc = AppShellBloc();

    bloc.add(const AppShellLocaleChanged(Locale('zh', 'TW')));
    await expectLater(
      bloc.stream,
      emits(
        isA<AppShellState>().having(
          (state) => state.locale,
          'locale',
          const Locale('zh', 'TW'),
        ),
      ),
    );

    bloc.add(const AppShellLocaleChanged(null));
    await expectLater(
      bloc.stream,
      emits(
        isA<AppShellState>().having((state) => state.locale, 'locale', isNull),
      ),
    );

    await bloc.close();
  });
}
