import 'package:flutter_bloc/flutter_bloc.dart';

import 'nav_event.dart';
import 'nav_state.dart';

/// Manages the active bottom navigation tab across the shell.
class NavBloc extends Bloc<NavEvent, NavState> {
  NavBloc() : super(const NavState()) {
    on<NavTabChanged>((event, emit) {
      emit(state.copyWith(selectedIndex: event.index));
    });
  }
}
