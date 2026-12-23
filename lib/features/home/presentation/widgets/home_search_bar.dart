import 'package:flutter/material.dart';

import '../../../../core/core.dart';

/// Pill search bar synced with [query], delegating 500ms debounce to BLoC.
class HomeSearchBar extends StatefulWidget {
  const HomeSearchBar({
    super.key,
    required this.query,
    required this.onChanged,
    required this.onSubmitted,
    required this.onCleared,
    required this.onFilterTap,
  });

  final String query;
  final ValueChanged<String> onChanged;
  final ValueChanged<String> onSubmitted;
  final VoidCallback onCleared;
  final VoidCallback onFilterTap;

  @override
  State<HomeSearchBar> createState() => _HomeSearchBarState();
}

class _HomeSearchBarState extends State<HomeSearchBar> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.query);
  }

  @override
  void didUpdateWidget(covariant HomeSearchBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.query != _controller.text && widget.query.isEmpty) {
      _controller.clear();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _onTextChanged(String value) {
    setState(() {});
    widget.onChanged(value);
  }

  void _clear() {
    _controller.clear();
    setState(() {});
    widget.onCleared();
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: SizedBox(
            height: 48,
            child: TextField(
              controller: _controller,
              onChanged: _onTextChanged,
              onSubmitted: widget.onSubmitted,
              textInputAction: TextInputAction.search,
              decoration: InputDecoration(
                hintText: "What's on your list?",
                prefixIcon: const Icon(
                  Icons.search_rounded,
                  color: AppColors.textTertiary,
                  size: 20,
                ),
                suffixIcon: _controller.text.isNotEmpty
                    ? IconButton(
                        tooltip: 'Clear search',
                        onPressed: _clear,
                        icon: const Icon(
                          Icons.close_rounded,
                          size: 18,
                          color: AppColors.textSecondary,
                        ),
                      )
                    : null,
              ),
            ),
          ),
        ),
        KSizedBox.w12,
        CircleIconButton(
          size: 48,
          iconSize: 20,
          icon: Icons.tune_rounded,
          backgroundColor: AppColors.black,
          iconColor: AppColors.white,
          onTap: widget.onFilterTap,
          tooltip: 'Filter',
        ),
      ],
    );
  }
}
