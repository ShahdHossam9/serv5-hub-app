import 'package:flutter_bloc/flutter_bloc.dart';

/// Mixin for [Cubit]s that prevents [StateError] ('Cannot emit new states after
/// calling close') when an in-flight asynchronous operation or callback attempts
/// to emit a state after the user has navigated away and the Cubit was closed.
mixin SafeEmitCubitMixin<State> on Cubit<State> {
  @override
  void emit(State state) {
    if (isClosed) return;
    super.emit(state);
  }
}

