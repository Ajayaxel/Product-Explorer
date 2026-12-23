import 'package:equatable/equatable.dart';

/// Events processed by [NavBloc].
sealed class NavEvent extends Equatable {
  const NavEvent();

  @override
  List<Object?> get props => const [];
}

/// Switches the active bottom navigation tab index.
final class NavTabChanged extends NavEvent {
  const NavTabChanged(this.index);

  final int index;

  @override
  List<Object?> get props => [index];
}
