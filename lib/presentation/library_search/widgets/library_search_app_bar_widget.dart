import 'package:flutter/material.dart';
import 'package:v3_climatica_app/core/widgets/search_bar_floating_widget.dart';
import 'package:v3_climatica_app/theme/app_colors.dart';
import 'package:v3_climatica_app/theme/app_spacing.dart';

class LibrarySearchAppBarWidget extends StatelessWidget
    implements PreferredSizeWidget {
  final String hintText;
  final TextEditingController controller;
  final FocusNode? focusNode;

  final ValueChanged<String>? onChanged;
  final VoidCallback? onBackAction;

  final Color? backgroundColor;
  final Color? iconColor;
  final List<Widget>? actions;

  const LibrarySearchAppBarWidget({
    super.key,
    required this.hintText,
    required this.controller,
    this.focusNode,
    this.onChanged,
    this.onBackAction,
    this.backgroundColor,
    this.iconColor,
    this.actions,
  });

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  void _clearAndUnfocus(BuildContext context) {
    controller.clear();
    onChanged?.call('');
    FocusScope.of(context).unfocus();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final bg = backgroundColor ?? theme.scaffoldBackgroundColor;
    final ic = iconColor ?? AppColors.primary;

    return AppBar(
      backgroundColor: bg,
      elevation: 0,
      automaticallyImplyLeading: false,
      leading: IconButton(
        icon: Icon(Icons.arrow_back, color: ic),
        onPressed: onBackAction ?? () => Navigator.of(context).pop(),
      ),
      titleSpacing: 0,
      title: Padding(
        padding: const EdgeInsets.only(right: AppSpacing.xs),
        child: SearchBarFloatingWidget(
          focusNode: focusNode,
          controller: controller,
          hintText: hintText,
          onChanged: (v) => onChanged?.call(v),
          onClose: () => _clearAndUnfocus(context),
          showIconSearch: false,
        ),
      ),
      actions: actions ?? const [],
    );
  }
}
