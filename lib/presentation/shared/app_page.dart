import 'package:flutter/material.dart';
import 'package:v3_climatica_app/theme/app_dimens.dart';

class AppPage extends StatelessWidget {
  const AppPage({
    super.key,
    required this.child,
    this.appBar,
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
  });

  final Widget child;
  final PreferredSizeWidget? appBar;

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

  @override
  Widget build(BuildContext context) {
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

    if (safeArea) {
      content = SafeArea(child: content);
    }

    if (footer != null) {
      final bottomInset = MediaQuery.of(context).padding.bottom;
      final h = footerHeight;

      return Scaffold(
        backgroundColor:
            backgroundColor ?? Theme.of(context).scaffoldBackgroundColor,
        resizeToAvoidBottomInset: resizeToAvoidBottomInset,
        appBar: appBar,
        drawer: drawer,
        endDrawer: endDrawer,
        bottomNavigationBar: bottomNavigationBar,
        floatingActionButton: floatingActionButton,
        floatingActionButtonLocation: floatingActionButtonLocation,
        body: Stack(
          children: [
            Padding(
              padding: EdgeInsets.only(bottom: h + bottomInset),
              child: content,
            ),
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: SafeArea(
                top: false,
                child: Padding(
                  padding: footerPadding ?? padding,
                  child: SizedBox(height: footerHeight, child: footer!),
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
      appBar: appBar,
      drawer: drawer,
      endDrawer: endDrawer,
      bottomNavigationBar: bottomNavigationBar,
      floatingActionButton: floatingActionButton,
      floatingActionButtonLocation: floatingActionButtonLocation,
      body: content,
    );
  }
}
