import 'dart:async';
import 'package:flutter/material.dart';

class SearchBarFloatingWidget extends StatefulWidget {
  final String hintText;
  final Function(String) onChanged;
  final VoidCallback onClose;
  final FocusNode? focusNode;

  const SearchBarFloatingWidget({
    super.key,
    required this.hintText,
    required this.onChanged,
    required this.onClose,
    this.focusNode,
  });

  @override
  State<SearchBarFloatingWidget> createState() =>
      _SearchBarFloatingWidgetState();
}

class _SearchBarFloatingWidgetState extends State<SearchBarFloatingWidget> {
  final TextEditingController _controller = TextEditingController();
  Timer? _debounce;

  // Debounce 250 ms
  void _onTextChanged(String value) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 250), () {
      widget.onChanged(value);
    });
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _controller.dispose();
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
          children: [
            const Icon(Icons.search, color: Colors.black54, size: 20),
            const SizedBox(width: 8),

            // TEXT FIELD
            Expanded(
              child: TextField(
                focusNode: widget.focusNode,
                controller: _controller,
                onChanged: _onTextChanged,
                decoration: InputDecoration(
                  hintText: widget.hintText,
                  hintStyle: const TextStyle(color: Colors.black38),
                  border: InputBorder.none,
                  isCollapsed: true,
                ),
              ),
            ),

            // CLEAR BUTTON
            GestureDetector(
              onTap: () {
                _controller.clear();
                widget.onClose();
              },
              child: Container(
                padding: const EdgeInsets.all(4),
                child: const Icon(Icons.close, size: 20, color: Colors.black54),
              ),
            ),
          ],
        ),
      ),
    );
  }
}