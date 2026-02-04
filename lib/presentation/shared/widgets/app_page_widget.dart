import 'package:flutter/material.dart';
import 'package:v3_climatica_app/presentation/shared/widgets/app_bar_widget.dart';

class AppPageWidget extends StatelessWidget {
  final Widget child;

  // Layout
  final EdgeInsets padding;
  final bool scroll;

  // AppBar
  final bool showAppBar;
  final String? appBarTitle;
  final PreferredSizeWidget? customAppBar;
  final bool showBackButton;

  // 🆕 Nueva Propiedad: Acción personalizada al volver atrás
  final VoidCallback? onBackAction;

  // Search
  final bool enableSearch;
  final String searchHintText;
  final ValueChanged<String>? onSearchChanged;
  final VoidCallback? onSearchClosed;
  final TextEditingController? searchController;
  final FocusNode? searchFocusNode;
  final List<Widget>? appBarActions;

  // Footer
  final Widget? footer;
  final EdgeInsets footerPadding;
  final double? footerHeight;

  const AppPageWidget({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.scroll = true,
    this.showAppBar = true,
    this.appBarTitle,
    this.customAppBar,
    this.showBackButton = true,
    this.onBackAction, // Inicializado como opcional
    this.enableSearch = false,
    this.searchHintText = '',
    this.onSearchChanged,
    this.onSearchClosed,
    this.searchController,
    this.searchFocusNode,
    this.appBarActions,
    this.footer,
    this.footerPadding = EdgeInsets.zero,
    this.footerHeight,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    // 1. Configuramos el AppBar
    PreferredSizeWidget? resolvedAppBar;
    if (showAppBar) {
      resolvedAppBar = customAppBar ??
          AppBarWidget(
            title: appBarTitle ?? '',
            backgroundColor: theme.scaffoldBackgroundColor,
            onBackAction: onBackAction, 
            showBackButton: showBackButton,
            enableSearch: enableSearch,
            searchHintText: searchHintText,
            onSearchChanged: onSearchChanged,
            onSearchClosed: onSearchClosed,
            searchController: searchController,
            searchFocusNode: searchFocusNode,
            actions: appBarActions,
          );
    }

    final body = scroll
        ? SingleChildScrollView(padding: padding, child: child)
        : Padding(padding: padding, child: child);

    final showFooter = footer != null;
    final bottomBar = showFooter
        ? SafeArea(
            top: false,
            child: Padding(padding: footerPadding, child: footer!),
          )
        : null;

    return PopScope(
      canPop: onBackAction == null,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;
        
        if (onBackAction != null) {
          onBackAction!();
        }
      },
      child: Scaffold(
        appBar: resolvedAppBar,
        body: body,
        bottomNavigationBar: bottomBar,
      ),
    );
  }
}
