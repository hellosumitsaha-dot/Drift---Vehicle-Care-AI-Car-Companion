import 'package:flutter/material.dart';

/// Shared smooth fade transition used for every route push/pop across Drift.
class FadePageRoute<T> extends PageRouteBuilder<T> {
  FadePageRoute({
    required WidgetBuilder builder,
    super.settings,
    Duration duration = const Duration(milliseconds: 360),
    Duration reverseDuration = const Duration(milliseconds: 280),
  }) : super(
          transitionDuration: duration,
          reverseTransitionDuration: reverseDuration,
          pageBuilder: (context, animation, secondaryAnimation) =>
              builder(context),
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            final curved = CurvedAnimation(
              parent: animation,
              curve: Curves.easeInOutCubic,
              reverseCurve: Curves.easeInOutCubic,
            );
            return FadeTransition(opacity: curved, child: child);
          },
        );
}

/// Global [PageTransitionsBuilder] ensuring default Material routes fade smoothly.
class FadePageTransitionsBuilder extends PageTransitionsBuilder {
  const FadePageTransitionsBuilder();

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    final curved = CurvedAnimation(
      parent: animation,
      curve: Curves.easeInOutCubic,
      reverseCurve: Curves.easeInOutCubic,
    );
    return FadeTransition(opacity: curved, child: child);
  }
}

/// Cross-fading indexed container for bottom-navigation tabs that preserves
/// visited tab state and scroll position while keeping inactive tabs offstage.
class FadeTabStack extends StatefulWidget {
  final int index;
  final List<Widget> children;
  final Duration duration;

  const FadeTabStack({
    super.key,
    required this.index,
    required this.children,
    this.duration = const Duration(milliseconds: 260),
  });

  @override
  State<FadeTabStack> createState() => _FadeTabStackState();
}

class _FadeTabStackState extends State<FadeTabStack>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _progress;
  late int _fromIndex;
  late int _toIndex;

  @override
  void initState() {
    super.initState();
    _fromIndex = widget.index;
    _toIndex = widget.index;
    _controller = AnimationController(
      duration: widget.duration,
      vsync: this,
      value: 1.0,
    );
    _progress = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeInOutCubic,
    );
    _controller.addStatusListener((status) {
      if (status == AnimationStatus.completed && _fromIndex != _toIndex) {
        if (mounted) {
          setState(() => _fromIndex = _toIndex);
        }
      }
    });
  }

  @override
  void didUpdateWidget(covariant FadeTabStack oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.index != _toIndex) {
      _fromIndex = _toIndex;
      _toIndex = widget.index;
      _controller.forward(from: 0.0);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  double _opacityForTab(int tabIndex) {
    if (_fromIndex == _toIndex) {
      return tabIndex == _toIndex ? 1.0 : 0.0;
    }
    if (tabIndex == _toIndex) {
      return _progress.value;
    }
    if (tabIndex == _fromIndex) {
      return 1.0 - _progress.value;
    }
    return 0.0;
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _progress,
      builder: (context, _) {
        return Stack(
          fit: StackFit.expand,
          children: List.generate(widget.children.length, (i) {
            final opacity = _opacityForTab(i);
            final isTarget = i == _toIndex;
            final isVisible = isTarget || opacity > 0.0;
            return Offstage(
              offstage: !isVisible,
              child: IgnorePointer(
                ignoring: !isTarget,
                child: TickerMode(
                  enabled: isTarget,
                  child: Opacity(
                    opacity: opacity.clamp(0.0, 1.0),
                    child: widget.children[i],
                  ),
                ),
              ),
            );
          }),
        );
      },
    );
  }
}
