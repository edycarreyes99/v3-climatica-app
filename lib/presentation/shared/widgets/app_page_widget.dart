import 'package:flutter/material.dart';
import 'package:v3_climatica_app/theme/app_dimens.dart';
import 'package:v3_climatica_app/presentation/shared/widgets/custom_bar_widget.dart';

class AppPageWidget extends StatelessWidget {
  const AppPageWidget({
    super.key,
    required this.child,
    this.drawer,
    this.endDrawer,
    this.bottomNavigationBar,
    this.floatingActionButton,
    this.floatingActionButtonLocation,
    this.backgroundColor,
    this.padding = AppDimens.paddingPage,
    this.safeArea = true,
    this.scroll = false,
    this.center = false,
    this.resizeToAvoidBottomInset = true,
    this.footer,
    this.footerPadding,
    this.footerHeight = AppDimens.footerHeight,

    // ✅ NUEVO: controla si el footer respeta el safe-area bottom
    // Si lo pones false, elimina la franja gris abajo (gesture bar).
    this.footerSafeAreaBottom = false,

    this.showAppBar = false,
    this.appBarTitle,
    this.customAppBar,
  });

  final Widget child;

  final Widget? drawer;
  final Widget? endDrawer;
  final Widget? bottomNavigationBar;

  final Widget? floatingActionButton;
  final FloatingActionButtonLocation? floatingActionButtonLocation;

  final Color? backgroundColor;
  final EdgeInsets padding;

  final bool safeArea;
  final bool scroll;
  final bool center;
  final bool resizeToAvoidBottomInset;

  final Widget? footer;
  final EdgeInsets? footerPadding;
  final double footerHeight;

  // ✅ NUEVO
  final bool footerSafeAreaBottom;

  final bool showAppBar;
  final String? appBarTitle;
  final PreferredSizeWidget? customAppBar;

  @override
  Widget build(BuildContext context) {
    final PreferredSizeWidget? resolvedAppBar =
        customAppBar ??
        (showAppBar && (appBarTitle?.isNotEmpty ?? false)
            ? CustomAppBar(title: appBarTitle!)
            : null);

    Widget content = Padding(
      padding: padding,
      child: center ? Center(child: child) : child,
    );

    if (scroll) {
      content = SingleChildScrollView(
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        child: content,
      );
    }

    // ✅ Si hay AppBar, NO agregues safe area arriba (evita margen fantasma)
    if (safeArea) {
      content = SafeArea(
        top: resolvedAppBar == null,
        bottom: footer == null, // si hay footer, lo manejamos abajo
        child: content,
      );
    }

    if (footer != null) {
      final bottomInset = MediaQuery.of(context).padding.bottom;
      final effectiveFooterPadding = footerPadding ?? padding;

      // ✅ Si quieres que el footer “respete” el gesto / barra del sistema:
      final footerExtraBottom = footerSafeAreaBottom ? bottomInset : 0.0;

      // ✅ Este es el espacio real que el contenido debe dejar libre:
      final reservedBottom = footerHeight + footerExtraBottom;

      return Scaffold(
        backgroundColor:
            backgroundColor ?? Theme.of(context).scaffoldBackgroundColor,
        resizeToAvoidBottomInset: resizeToAvoidBottomInset,
        appBar: resolvedAppBar,
        drawer: drawer,
        endDrawer: endDrawer,
        bottomNavigationBar: bottomNavigationBar,
        floatingActionButton: floatingActionButton,
        floatingActionButtonLocation: floatingActionButtonLocation,
        body: Stack(
          children: [
            Padding(
              padding: EdgeInsets.only(bottom: reservedBottom),
              child: content,
            ),
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: Padding(
                padding: EdgeInsets.only(
                  left: effectiveFooterPadding.left,
                  right: effectiveFooterPadding.right,
                  top: effectiveFooterPadding.top,
                  bottom: effectiveFooterPadding.bottom + footerExtraBottom,
                ),
                child: SizedBox(
                  height: footerHeight,
                  child: footer!,
                ),
              ),
            ),
          ],
        ),
      );
    }

    return Scaffold(
      backgroundColor:
          backgroundColor ?? Theme.of(context).scaffoldBackgroundColor,
      resizeToAvoidBottomInset: resizeToAvoidBottomInset,
      appBar: resolvedAppBar,
      drawer: drawer,
      endDrawer: endDrawer,
      bottomNavigationBar: bottomNavigationBar,
      floatingActionButton: floatingActionButton,
      floatingActionButtonLocation: floatingActionButtonLocation,
      body: content,
    );
  }
}
