import 'dart:async';
import 'package:flutter/material.dart';

class CarouselWidget<T> extends StatefulWidget {
  final List<T> items;
  final Widget Function(BuildContext context, T item, int index) itemBuilder;
  final Function(int index)? onPageChanged;
  final PageController? controller;

  final bool autoPlay;
  final Duration autoPlayInterval;
  final bool showDots;
  final bool showArrows;

  final double height;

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
    this.height = 440,
  });

  @override
  State<CarouselWidget<T>> createState() => _CarouselWidgetState<T>();
}

class _CarouselWidgetState<T> extends State<CarouselWidget<T>> {
  late PageController _pageController;
  int _currentIndex = 0;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _pageController = widget.controller ?? PageController();

    if (widget.autoPlay) {
      _timer = Timer.periodic(widget.autoPlayInterval, (_) {
        if (!mounted || widget.items.isEmpty) return;
        final next = (_currentIndex + 1) % widget.items.length;

        _pageController.animateToPage(
          next,
          duration: const Duration(milliseconds: 350),
          curve: Curves.easeInOut,
        );
      });
    }
  }

  @override
  void dispose() {
    if (widget.controller == null) _pageController.dispose();
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.items.isEmpty) return const SizedBox.shrink();

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          height: widget.height,
          child: Stack(
            alignment: Alignment.center,
            children: [
              PageView.builder(
                controller: _pageController,
                itemCount: widget.items.length,
                onPageChanged: (i) {
                  setState(() => _currentIndex = i);
                  widget.onPageChanged?.call(i);
                },
                itemBuilder: (context, index) {
                  return Align(
                    alignment: Alignment.topCenter,
                    child: widget.itemBuilder(
                      context,
                      widget.items[index],
                      index,
                    ),
                  );
                },
              ),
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
        if (widget.showDots) const SizedBox(height: 10),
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
