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

  final List<Widget>? actions;

  // ✅ Search
  final bool enableSearch;
  final String searchHintText;
  final ValueChanged<String>? onSearchChanged;
  final VoidCallback? onSearchClosed;

  // Opcional si quieres manejar controller desde afuera
  final TextEditingController? searchController;
  final FocusNode? searchFocusNode;

  const AppBarWidget({
    super.key,
    required this.title,
    this.centerTitle = true,
    this.backgroundColor,
    this.iconColor,
    this.titleColor,
    this.onBackButtonPressed,
    this.actions,

    // search
    this.enableSearch = false,
    this.searchHintText = '',
    this.onSearchChanged,
    this.onSearchClosed,
    this.searchController,
    this.searchFocusNode,
  });

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  State<AppBarWidget> createState() => _AppBarWidgetState();
}

class _AppBarWidgetState extends State<AppBarWidget> {
  late FocusNode _focusNode;
  bool _showSearch = false;

  @override
  void initState() {
    super.initState();
    _focusNode = widget.searchFocusNode ?? FocusNode();
  }

  void _openSearch() {
    if (!widget.enableSearch) return;

    setState(() => _showSearch = true);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _focusNode.requestFocus();
    });
  }

  void _closeSearch() {
    if (!widget.enableSearch) return;

    setState(() => _showSearch = false);

    // ✅ limpia desde afuera
    widget.onSearchChanged?.call('');
    widget.onSearchClosed?.call();

    FocusScope.of(context).unfocus();
  }

  @override
  void dispose() {
    if (widget.searchFocusNode == null) _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bg = widget.backgroundColor ?? AppColors.background;
    final iconColor = widget.iconColor ?? AppColors.primary;
    final titleColor = widget.titleColor ?? AppColors.primary;

    final mergedActions = <Widget>[
      ...(widget.actions ?? []),
      if (widget.enableSearch && !_showSearch)
        IconButton(
          icon: Icon(Icons.search, color: iconColor),
          onPressed: _openSearch,
        ),
    ];

    return AppBar(
      backgroundColor: bg,
      elevation: 0,
      centerTitle: widget.centerTitle,

      // 🔑 cuando está buscando ocultamos back
      automaticallyImplyLeading: !_showSearch,
      leading: _showSearch
          ? const SizedBox.shrink()
          : IconButton(
              icon: Icon(Icons.arrow_back, color: iconColor),
              onPressed:
                  widget.onBackButtonPressed ??
                  () => Navigator.of(context).pop(),
            ),
      leadingWidth: _showSearch ? 0 : null,

      title: _showSearch
          ? SizedBox(
              width: double.infinity,
              child: SearchBarFloatingWidget(
                focusNode: _focusNode,
                controller: widget.searchController,
                hintText: widget.searchHintText,
                // ✅ aquí está el fix del error:
                onChanged: (v) => widget.onSearchChanged?.call(v),
                onClose: _closeSearch,
              ),
            )
          : Text(widget.title, style: AppTextStyles.titleLarge(titleColor)),

      actions: _showSearch ? const [] : mergedActions,
    );
  }
}
