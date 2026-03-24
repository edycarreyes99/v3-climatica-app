import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:v3_climatica_app/presentation/shared/widgets/app_bar_widget.dart';
import 'package:v3_climatica_app/theme/app_dimens.dart';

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
  final VoidCallback? onBackAction;

  final bool extendBodyBehindAppBar;
  final SystemUiOverlayStyle? systemUiOverlayStyle;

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
    this.padding = const EdgeInsets.all(AppDimens.paddingBody),
    this.scroll = true,
    this.showAppBar = true,
    this.appBarTitle,
    this.customAppBar,
    this.showBackButton = true,
    this.onBackAction,
    this.extendBodyBehindAppBar = false,
    this.systemUiOverlayStyle,
    this.enableSearch = false,
    this.searchHintText = '',
    this.onSearchChanged,
    this.onSearchClosed,
    this.searchController,
    this.searchFocusNode,
    this.appBarActions,
    this.footer,
    this.footerPadding = EdgeInsets.zero,
    this.footerHeight = AppDimens.footerHeight,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    PreferredSizeWidget? resolvedAppBar;
    if (showAppBar) {
      resolvedAppBar =
          customAppBar ??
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
            child: footerHeight != null
                ? SizedBox(
                    height: footerHeight,
                    child: Padding(padding: footerPadding, child: footer!),
                  )
                : Padding(padding: footerPadding, child: footer!),
          )
        : null;

    final overlay =
        systemUiOverlayStyle ??
        SystemUiOverlayStyle(
          statusBarColor: Colors.transparent,
          statusBarIconBrightness: theme.brightness == Brightness.dark
              ? Brightness.light
              : Brightness.dark,
          statusBarBrightness: theme.brightness == Brightness.dark
              ? Brightness.dark
              : Brightness.light, // iOS
        );

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: overlay,
      child: PopScope(
        canPop: onBackAction == null,
        onPopInvokedWithResult: (didPop, result) {
          if (didPop) return;
          if (onBackAction != null) onBackAction!();
        },
        child: Scaffold(
          appBar: resolvedAppBar,
          extendBodyBehindAppBar: extendBodyBehindAppBar && showAppBar,
          body: body,
          bottomNavigationBar: bottomBar,
        ),
      ),
    );
  }
}
