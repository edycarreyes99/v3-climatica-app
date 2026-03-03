import 'dart:async';
import 'package:flutter/material.dart';
import 'package:v3_climatica_app/theme/app_spacing.dart';

class SearchBarFloatingWidget extends StatefulWidget {
  final String hintText;
  final Function(String) onChanged;
  final VoidCallback onClose;
  final FocusNode? focusNode;
  final TextEditingController? controller;
  final bool showIconSearch;
  final bool showCloseButton;

  const SearchBarFloatingWidget({
    super.key,
    required this.hintText,
    required this.onChanged,
    required this.onClose,
    this.focusNode,
    this.controller,
    this.showIconSearch = true,
    this.showCloseButton = true,
  });

  @override
  State<SearchBarFloatingWidget> createState() =>
      _SearchBarFloatingWidgetState();
}

class _SearchBarFloatingWidgetState extends State<SearchBarFloatingWidget> {
  late TextEditingController _internalController;
  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    _internalController = widget.controller ?? TextEditingController();
  }

  void _onTextChanged(String value) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 250), () {
      widget.onChanged(value);
    });
  }

  @override
  void dispose() {
    _debounce?.cancel();
    if (widget.controller == null) _internalController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      elevation: 0,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        height: 46,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.black12),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            if (widget.showIconSearch)
              const Icon(Icons.search, color: Colors.black54, size: 20),
            const SizedBox(width: AppSpacing.xs),
            Expanded(
              child: TextField(
                focusNode: widget.focusNode,
                controller: _internalController,
                onChanged: _onTextChanged,
                textAlignVertical: TextAlignVertical.center,
                decoration: InputDecoration(
                  hintText: widget.hintText,
                  hintStyle: const TextStyle(color: Colors.black38),
                  border: InputBorder.none,
                  filled: true,
                  fillColor: Colors.white,
                  isDense: true,
                  contentPadding: EdgeInsets.zero,
                ),
              ),
            ),
            if (widget.showCloseButton)
              InkWell(
                onTap: () {
                  _internalController.clear();
                  widget.onChanged('');
                  widget.onClose();
                },
                borderRadius: BorderRadius.circular(20),
                child: const Padding(
                  padding: EdgeInsets.all(4),
                  child: Icon(Icons.close, size: 20, color: Colors.black54),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
