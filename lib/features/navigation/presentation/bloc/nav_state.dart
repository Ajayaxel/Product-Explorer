import 'package:equatable/equatable.dart';

/// State holding the currently selected bottom navigation tab index.
final class NavState extends Equatable {
  const NavState({this.selectedIndex = 0});

  final int selectedIndex;

  NavState copyWith({int? selectedIndex}) {
    return NavState(selectedIndex: selectedIndex ?? this.selectedIndex);
  }

  @override
  List<Object?> get props => [selectedIndex];
}
