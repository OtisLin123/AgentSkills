import 'package:flutter_bloc/flutter_bloc.dart';

import 'app_shell_event.dart';
import 'app_shell_state.dart';

class AppShellBloc extends Bloc<AppShellEvent, AppShellState> {
  AppShellBloc({AppShellState initialState = const AppShellState()})
    : super(initialState) {
    on<AppShellLocaleChanged>(_onLocaleChanged);
  }

  void _onLocaleChanged(
    AppShellLocaleChanged event,
    Emitter<AppShellState> emit,
  ) {
    emit(state.copyWith(locale: () => event.locale));
  }
}
