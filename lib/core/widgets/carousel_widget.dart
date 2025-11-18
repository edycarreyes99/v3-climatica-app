import 'dart:async';
import 'package:flutter/material.dart';

class CarouselWidget<T> extends StatefulWidget {
  final List<T> items;

  /// Constructor
  final Widget Function(BuildContext context, T item, int index) itemBuilder;

  /// Callback for update _currentPage
  final Function(int index)? onPageChanged;

  /// Controller for ui
  final PageController? controller;

  final bool autoPlay;
  final Duration autoPlayInterval;
  final bool showDots;
  final bool showArrows;

  const CarouselWidget({
    super.key,
    required this.items,
    required this.itemBuilder,
    this.onPageChanged,
    this.controller,
    this.autoPlay = false,
    this.autoPlayInterval = const Duration(seconds: 10),
    this.showDots = true,
    this.showArrows = false,
  });

  @override
  State<CarouselWidget<T>> createState() => _CarouselWidgetState<T>();
}

class _CarouselWidgetState<T> extends State<CarouselWidget<T>> {
  late PageController _pageController = PageController();
  final GlobalKey _sizeKey = GlobalKey();

  double? _dynamicHeight;
  int _currentIndex = 0;
  Timer? _timer;

  @override
  void initState() {
    super.initState();

    _pageController = widget.controller ?? PageController();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _calculateHeight();
    });

    if (widget.autoPlay) {
      _timer = Timer.periodic(widget.autoPlayInterval, (_) {
        if (!mounted) return;
        final next = (_currentIndex + 1) % widget.items.length;

        _pageController.animateToPage(
          next,
          duration: const Duration(milliseconds: 350),
          curve: Curves.easeInOut,
        );
      });
    }
  }

  void _calculateHeight() {
    final context = _sizeKey.currentContext;
    if (context == null) return;

    final box = context.findRenderObject() as RenderBox?;
    if (box != null) {
      setState(() => _dynamicHeight = box.size.height);
    }
  }

  @override
  void dispose() {
    if (widget.controller == null) {
      _pageController.dispose();
    }
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        if (_dynamicHeight == null)
          Opacity(
            opacity: 0,
            child: MeasureWidget(
              key: _sizeKey,
              child: widget.itemBuilder(context, widget.items[0], 0),
            ),
          ),
        if (_dynamicHeight != null)
          SizedBox(
            height: _dynamicHeight!,
            child: Stack(
              alignment: Alignment.center,
              children: [
                PageView.builder(
                  controller: _pageController,
                  itemCount: widget.items.length,
                  onPageChanged: (i) {
                    setState(() => _currentIndex = i);

                    WidgetsBinding.instance.addPostFrameCallback((_) {
                      _calculateHeight();
                    });

                    /// notify
                    if (widget.onPageChanged != null) {
                      widget.onPageChanged!(i);
                    }
                  },
                  itemBuilder: (context, index) {
                    return widget.itemBuilder(
                      context,
                      widget.items[index],
                      index,
                    );
                  },
                ),

                /// Arrow left
                if (widget.showArrows)
                  Positioned(
                    left: 10,
                    child: IconButton(
                      icon: const Icon(Icons.arrow_back_ios),
                      color: Colors.white,
                      onPressed: () {
                        if (_currentIndex > 0) {
                          _pageController.previousPage(
                            duration: const Duration(milliseconds: 300),
                            curve: Curves.ease,
                          );
                        }
                      },
                    ),
                  ),

                /// Arrow Right
                if (widget.showArrows)
                  Positioned(
                    right: 10,
                    child: IconButton(
                      icon: const Icon(Icons.arrow_forward_ios),
                      color: Colors.white,
                      onPressed: () {
                        if (_currentIndex < widget.items.length - 1) {
                          _pageController.nextPage(
                            duration: const Duration(milliseconds: 300),
                            curve: Curves.ease,
                          );
                        }
                      },
                    ),
                  ),
              ],
            ),
          ),
        const SizedBox(height: 10),
        if (widget.showDots)
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(
              widget.items.length,
              (i) => AnimatedContainer(
                duration: const Duration(milliseconds: 250),
                width: _currentIndex == i ? 18 : 8,
                height: 8,
                margin: const EdgeInsets.symmetric(horizontal: 4),
                decoration: BoxDecoration(
                  color: _currentIndex == i
                      ? Theme.of(context).colorScheme.primary
                      : Colors.grey.shade400,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class MeasureWidget extends StatelessWidget {
  final Widget child;
  const MeasureWidget({super.key, required this.child});

  @override
  Widget build(BuildContext context) => child;
}
