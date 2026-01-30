import 'package:flutter/material.dart';
import 'package:v3_climatica_app/core/widgets/search_bar_floating_widget.dart';
import 'package:v3_climatica_app/theme/app_colors.dart';
import 'package:v3_climatica_app/theme/app_text_styles.dart';

class AppBarWidget extends StatefulWidget implements PreferredSizeWidget {
  final String title;
  final bool centerTitle;
  final Color? backgroundColor;
  final Color? iconColor;
  final Color? titleColor;
  final VoidCallback? onBackButtonPressed;

  // ✅ NEW: controlar back siempre
  final bool showBackButton;

  // Search
  final bool enableSearch;
  final String searchHintText;
  final ValueChanged<String>? onSearchChanged;
  final VoidCallback? onSearchClosed;
  final TextEditingController? searchController;
  final FocusNode? searchFocusNode;

  // Extra actions (cuando NO está buscando)
  final List<Widget>? actions;

  const AppBarWidget({
    super.key,
    required this.title,
    this.centerTitle = true,
    this.backgroundColor,
    this.iconColor,
    this.titleColor,
    this.onBackButtonPressed,

    // ✅ NEW
    this.showBackButton = true,

    // search
    this.enableSearch = false,
    this.searchHintText = '',
    this.onSearchChanged,
    this.onSearchClosed,
    this.searchController,
    this.searchFocusNode,
    this.actions,
  });

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  State<AppBarWidget> createState() => _AppBarWidgetState();
}

class _AppBarWidgetState extends State<AppBarWidget> {
  bool _showSearch = false;
  TextEditingController? _internalController;

  TextEditingController get _controller {
    if (widget.searchController != null) return widget.searchController!;
    _internalController ??= TextEditingController();
    return _internalController!;
  }

  @override
  void dispose() {
    _internalController?.dispose();
    super.dispose();
  }

  void _openSearch() {
    if (!widget.enableSearch) return;

    setState(() => _showSearch = true);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      (widget.searchFocusNode ?? FocusNode()).requestFocus();
    });
  }

  void _closeSearch() {
    setState(() => _showSearch = false);

    _controller.clear();
    widget.onSearchChanged?.call('');
    widget.onSearchClosed?.call();
    FocusScope.of(context).unfocus();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    final bg = widget.backgroundColor ?? theme.scaffoldBackgroundColor;
    final iconColor = widget.iconColor ?? AppColors.primary;
    final canShowBack = !_showSearch && widget.showBackButton;

    return AppBar(
      backgroundColor: bg,
      elevation: 0,
      centerTitle: widget.centerTitle,

      automaticallyImplyLeading: canShowBack,
      leading: canShowBack
          ? IconButton(
              icon: Icon(Icons.arrow_back, color: iconColor),
              onPressed:
                  widget.onBackButtonPressed ??
                  () => Navigator.of(context).pop(),
            )
          : const SizedBox.shrink(),
      leadingWidth: canShowBack ? null : 0,

      title: _showSearch
          ? SizedBox(
              width: double.infinity,
              child: SearchBarFloatingWidget(
                focusNode: widget.searchFocusNode,
                controller: _controller,
                hintText: widget.searchHintText,
                onChanged: (v) => widget.onSearchChanged?.call(v),
                onClose: _closeSearch,
              ),
            )
          : Text(
              widget.title,
              style: AppTextStyles.titleLarge(widget.titleColor),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),

      actions: _showSearch
          ? []
          : [
              if (widget.enableSearch)
                IconButton(
                  icon: const Icon(Icons.search),
                  onPressed: _openSearch,
                ),
              ...(widget.actions ?? []),
            ],
    );
  }
}
