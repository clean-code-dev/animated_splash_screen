import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:page_transition/page_transition.dart';

export 'package:page_transition/page_transition.dart' show PageTransitionType;

/// Describes how [AnimatedSplashScreen] obtains its destination.
enum SplashType {
  /// Shows a destination supplied to the default constructor.
  simpleSplash,

  /// Loads a destination by calling one of the asynchronous constructors.
  backgroundScreenReturn,
}

/// Selects the animation used to reveal the splash content.
enum SplashTransition {
  /// Slides the splash content in from the right.
  slideTransition,

  /// Scales the splash content into view.
  scaleTransition,

  /// Rotates the splash content into view.
  rotationTransition,

  /// Grows the splash content along its vertical axis.
  sizeTransition,

  /// Fades the splash content into view.
  fadeTransition,

  /// Transitions the decoration behind the splash content.
  decoratedBoxTransition,
}

/// Displays animated splash content before navigating to another screen.
///
/// The [splash] value can be an asset path, a network image prefixed with
/// `[n]`, an [IconData], or a [Widget].
class AnimatedSplashScreen extends StatefulWidget {
  /// Page transition used when navigating to a widget destination.
  final PageTransitionType transitionType;

  /// Animation used to reveal the splash content.
  final SplashTransition splashTransition;

  /// Loads a widget or route name for an asynchronous constructor.
  final Future<dynamic> Function()? function;

  /// Custom animation used instead of the animation selected by
  /// [splashTransition].
  final Animatable<dynamic>? customAnimation;

  /// Background color of the splash screen.
  final Color backgroundColor;

  /// Widget destination used by the default constructor.
  final Widget? nextScreen;

  /// Describes how the destination is obtained.
  final SplashType type;

  /// Whether to center the splash content in the available space.
  final bool centered;

  /// Whether to leave navigation to the caller after the splash completes.
  final bool disableNavigation;

  /// Asset path, `[n]`-prefixed network image URL, [IconData], or [Widget].
  final dynamic splash;

  /// Delay in milliseconds between the end of the animation and navigation.
  ///
  /// Values below 100 are treated as 100 milliseconds.
  final int duration;

  /// Curve applied to the splash animation.
  final Curve curve;

  /// Duration of the splash animation. Defaults to 800 milliseconds.
  final Duration? animationDuration;

  /// Height used for the splash icon or image. Defaults to 20% of the
  /// shortest screen side.
  final double? splashIconSize;

  /// Named route used as the destination instead of [nextScreen].
  final String? nextRoute;

  /// Creates a splash screen with a widget or named-route destination.
  const AnimatedSplashScreen({
    Curve curve = Curves.easeInCirc,
    Future<dynamic> Function()? function,
    int duration = 2500,
    required dynamic splash,
    required Widget nextScreen,
    Color backgroundColor = Colors.white,
    Animatable<dynamic>? customTween,
    bool centered = true,
    bool disableNavigation = false,
    SplashTransition? splashTransition,
    PageTransitionType? pageTransitionType,
    Duration? animationDuration,
    double? splashIconSize,
    String? nextRoute,
  }) : this._internal(
         backgroundColor: backgroundColor,
         animationDuration: animationDuration,
         transitionType: pageTransitionType ?? PageTransitionType.bottomToTop,
         splashTransition: splashTransition ?? SplashTransition.fadeTransition,
         splashIconSize: splashIconSize,
         customAnimation: customTween,
         function: function,
         nextRoute: nextRoute,
         duration: duration,
         centered: centered,
         disableNavigation: disableNavigation,
         splash: splash,
         type: SplashType.simpleSplash,
         nextScreen: nextScreen,
         curve: curve,
       );

  /// Creates a splash screen whose destination widget is loaded asynchronously.
  ///
  /// The returned widget is pushed after the splash animation and delay finish.
  factory AnimatedSplashScreen.withScreenFunction({
    Curve curve = Curves.easeInCirc,
    bool centered = true,
    bool disableNavigation = false,
    int duration = 2500,
    required dynamic splash,
    required Future<Widget> Function() screenFunction,
    Animatable<dynamic>? customTween,
    Color backgroundColor = Colors.white,
    SplashTransition? splashTransition,
    PageTransitionType? pageTransitionType,
    Duration? animationDuration,
    double? splashIconSize,
  }) {
    return AnimatedSplashScreen._internal(
      type: SplashType.backgroundScreenReturn,
      animationDuration: animationDuration,
      transitionType: pageTransitionType ?? PageTransitionType.bottomToTop,
      splashTransition: splashTransition ?? SplashTransition.fadeTransition,
      backgroundColor: backgroundColor,
      splashIconSize: splashIconSize,
      customAnimation: customTween,
      function: screenFunction,
      duration: duration,
      centered: centered,
      disableNavigation: disableNavigation,
      nextRoute: null,
      nextScreen: null,
      splash: splash,
      curve: curve,
    );
  }

  /// Creates a splash screen whose named route is loaded asynchronously.
  factory AnimatedSplashScreen.withScreenRouteFunction({
    Curve curve = Curves.easeInCirc,
    bool centered = true,
    bool disableNavigation = false,
    int duration = 2500,
    required dynamic splash,
    required Future<String> Function() screenRouteFunction,
    Animatable<dynamic>? customTween,
    Color backgroundColor = Colors.white,
    SplashTransition? splashTransition,
    PageTransitionType? pageTransitionType,
    Duration? animationDuration,
    double? splashIconSize,
  }) {
    return AnimatedSplashScreen._internal(
      type: SplashType.backgroundScreenReturn,
      animationDuration: animationDuration,
      transitionType: pageTransitionType ?? PageTransitionType.bottomToTop,
      splashTransition: splashTransition ?? SplashTransition.fadeTransition,
      backgroundColor: backgroundColor,
      splashIconSize: splashIconSize,
      customAnimation: customTween,
      function: screenRouteFunction,
      duration: duration,
      centered: centered,
      disableNavigation: disableNavigation,
      nextRoute: null,
      nextScreen: null,
      splash: splash,
      curve: curve,
    );
  }

  const AnimatedSplashScreen._internal({
    required this.animationDuration,
    required this.splashTransition,
    required this.customAnimation,
    required this.backgroundColor,
    required this.transitionType,
    required this.splashIconSize,
    required this.nextScreen,
    required this.function,
    required this.duration,
    required this.centered,
    required this.disableNavigation,
    required this.splash,
    required this.curve,
    required this.type,
    required this.nextRoute,
  });

  @override
  State<AnimatedSplashScreen> createState() => _AnimatedSplashScreenState();
}

class _AnimatedSplashScreenState extends State<AnimatedSplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _animationController;
  late final Animation<dynamic> _animation;

  AnimatedSplashScreen get _widget => widget;

  @override
  void initState() {
    super.initState();

    final w = _widget;
    _animationController = AnimationController(
      duration: w.animationDuration ?? const Duration(milliseconds: 800),
      vsync: this,
    );

    final animation =
        w.customAnimation ?? _defaultAnimation(w.splashTransition);
    _animation = animation.animate(
      CurvedAnimation(parent: _animationController, curve: w.curve),
    );

    unawaited(_runTransition());
  }

  Animatable<dynamic> _defaultAnimation(SplashTransition transition) {
    switch (transition) {
      case SplashTransition.slideTransition:
        return Tween<Offset>(begin: const Offset(1, 0), end: Offset.zero);
      case SplashTransition.decoratedBoxTransition:
        return DecorationTween(
          begin: const BoxDecoration(color: Colors.redAccent),
          end: const BoxDecoration(color: Colors.black87),
        );
      case SplashTransition.scaleTransition:
      case SplashTransition.rotationTransition:
      case SplashTransition.sizeTransition:
      case SplashTransition.fadeTransition:
        return Tween<double>(begin: 0, end: 1);
    }
  }

  Future<void> _runTransition() async {
    try {
      await _animationController.forward();
    } on TickerCanceled {
      return;
    }

    if (!mounted) return;

    final w = _widget;
    final Object? destination;
    if (w.type == SplashType.backgroundScreenReturn) {
      final loadDestination = w.function;
      if (loadDestination == null) return;
      destination = await loadDestination();
    } else {
      destination = w.nextRoute ?? w.nextScreen;
    }

    if (!mounted || w.disableNavigation) return;

    final delay = w.duration < 100 ? 100 : w.duration;
    await Future<void>.delayed(Duration(milliseconds: delay));
    if (!mounted) return;

    _navigate(destination);
  }

  void _navigate(Object? destination) {
    final navigator = Navigator.of(context);
    if (destination is String) {
      navigator.pushReplacementNamed(destination);
      return;
    }

    if (destination is Widget) {
      navigator.pushReplacement(
        PageTransition(
          type: _widget.transitionType,
          child: destination,
          alignment: Alignment.topCenter,
        ),
      );
      return;
    }

    throw StateError(
      'The splash destination must be a Widget or a named route String.',
    );
  }

  Widget _splashContent(double size) {
    final splash = _widget.splash;
    if (splash is String) {
      if (splash.startsWith('[n]')) {
        return Image.network(splash.substring(3));
      }
      return Image.asset(splash);
    }
    if (splash is IconData) return Icon(splash, size: size);
    if (splash is Widget) return splash;

    throw ArgumentError.value(
      splash,
      'splash',
      'Expected an asset path, a [n]-prefixed network URL, IconData, or Widget.',
    );
  }

  Widget _buildSplash() {
    final w = _widget;
    final size =
        w.splashIconSize ?? MediaQuery.sizeOf(context).shortestSide * 0.2;
    final content = SizedBox(height: size, child: _splashContent(size));
    final centeredContent = w.centered ? Center(child: content) : content;

    switch (w.splashTransition) {
      case SplashTransition.slideTransition:
        return SlideTransition(
          position: _animation as Animation<Offset>,
          child: centeredContent,
        );
      case SplashTransition.scaleTransition:
        return ScaleTransition(
          scale: _animation as Animation<double>,
          child: centeredContent,
        );
      case SplashTransition.rotationTransition:
        return RotationTransition(
          turns: _animation as Animation<double>,
          child: centeredContent,
        );
      case SplashTransition.sizeTransition:
        return SizeTransition(
          sizeFactor: _animation as Animation<double>,
          child: centeredContent,
        );
      case SplashTransition.fadeTransition:
        return FadeTransition(
          opacity: _animation as Animation<double>,
          child: centeredContent,
        );
      case SplashTransition.decoratedBoxTransition:
        return DecoratedBoxTransition(
          decoration: _animation as Animation<Decoration>,
          child: centeredContent,
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _widget.backgroundColor,
      body: _buildSplash(),
    );
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }
}
