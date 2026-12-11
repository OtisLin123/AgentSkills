import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_example/app/app_shell/app_shell_event.dart';
import 'package:flutter_example/app/app_shell/app_shell_state.dart';

class AppShellBloc extends Bloc<AppShellEvent, AppShellState> {
  AppShellBloc(super.initialState) {
    on<AppShellSetLocaleEvent>(_onSetLocaleEvent);
    on<AppShellSetUserIdEvent>(_onSetUserIdEvent);
    on<AppShellSetUserTagEvent>(_onSetUserTagEvent);
  }

  Future<void> _onSetLocaleEvent(
    AppShellSetLocaleEvent event,
    Emitter<AppShellState> emit,
  ) async {
    emit(state.copyWith(locale: event.locale));
  }

  Future<void> _onSetUserIdEvent(
    AppShellSetUserIdEvent event,
    Emitter<AppShellState> emit,
  ) async {
    emit(state.copyWith(userId: event.userId));
  }

  Future<void> _onSetUserTagEvent(
    AppShellSetUserTagEvent event,
    Emitter<AppShellState> emit,
  ) async {
    emit(state.copyWith(userTag: event.userTag));
  }
}
