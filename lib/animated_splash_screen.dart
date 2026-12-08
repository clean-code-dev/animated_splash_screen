
import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/scheduler.dart';
import 'package:material_ui/material_ui.dart';
import 'package:page_transition/page_transition.dart';

export 'package:page_transition/page_transition.dart' show PageTransitionType;

/// Describes how [AnimatedSplashScreen] obtains its destination.
enum SplashType {
  /// Uses a destination supplied directly to the constructor.
  simpleSplash,

  /// Loads a destination asynchronously.
  backgroundScreenReturn,
}

/// Selects the animation used to reveal the splash content.
enum SplashTransition {
  slideTransition,
  scaleTransition,
  rotationTransition,
  sizeTransition,
  fadeTransition,
  decoratedBoxTransition,
}

/// Called when the splash screen completes.
///
/// Can be used to perform custom navigation with GoRouter, AutoRoute,
/// Navigator, or any other navigation mechanism.
typedef SplashCompletedCallback = FutureOr<void> Function();

/// Called when loading, completion or automatic navigation fails.
typedef SplashErrorCallback = void Function(
  Object error,
  StackTrace stackTrace,
);

/// Displays animated splash content before navigating to another screen.
///
/// The [splash] value can be an asset path, a network image prefixed
/// with `[n]`, an [IconData], or a [Widget].
///
/// Automatic navigation uses the nearest [Navigator].
///
/// For declarative routers, set [disableNavigation] to true and
/// provide an [onCompleted] callback.
class AnimatedSplashScreen extends StatefulWidget {
  /// Page transition used for widget destinations.
  final PageTransitionType transitionType;

  /// Animation used to reveal the splash content.
  final SplashTransition splashTransition;

  /// Loads a destination asynchronously.
  final Future<dynamic> Function()? function;

  /// Custom tween used by the selected splash transition.
  final Animatable<dynamic>? customAnimation;

  /// Background color of the splash screen.
  final Color backgroundColor;

  /// Widget destination.
  final Widget? nextScreen;

  /// Describes how the destination is obtained.
  final SplashType type;

  /// Whether to center the splash content.
  final bool centered;

  /// Disables automatic Navigator navigation.
  ///
  /// The animation, asynchronous loading, delay and completion callback
  /// still run normally.
  final bool disableNavigation;

  /// Splash content.
  ///
  /// Supports asset paths, `[n]`-prefixed network URLs, icons and widgets.
  final dynamic splash;

  /// Delay in milliseconds after animation and destination loading.
  ///
  /// Values below 100 are treated as 100 milliseconds.
  final int duration;

  /// Curve applied to the splash animation.
  final Curve curve;

  /// Duration of the splash animation.
  ///
  /// Defaults to 800 milliseconds.
  final Duration? animationDuration;

  /// Height used for the splash content.
  ///
  /// Defaults to 20% of the shortest screen side.
  final double? splashIconSize;

  /// Named route destination.
  ///
  /// Takes precedence over [nextScreen].
  final String? nextRoute;

  /// Called once after the splash animation, loading and delay finish.
  ///
  /// Use [disableNavigation] when this callback performs navigation.
  final SplashCompletedCallback? onCompleted;

  /// Called when the splash execution fails.
  ///
  /// If omitted, errors are reported through FlutterError.reportError.
  final SplashErrorCallback? onError;

  /// Whether to wrap the splash content in a Scaffold.
  ///
  /// Defaults to true for backwards compatibility.
  final bool useScaffold;

  /// Creates a splash screen with an optional automatic destination.
  ///
  /// When [disableNavigation] is false, either [nextScreen] or
  /// [nextRoute] must be provided.
  const AnimatedSplashScreen({
    Key? key,
    Curve curve = Curves.easeInCirc,
    Future<dynamic> Function()? function,
    int duration = 2500,
    required dynamic splash,
    Widget? nextScreen,
    Color backgroundColor = Colors.white,
    Animatable<dynamic>? customTween,
    bool centered = true,
    bool disableNavigation = false,
    SplashTransition? splashTransition,
    PageTransitionType? pageTransitionType,
    Duration? animationDuration,
    double? splashIconSize,
    String? nextRoute,
    SplashCompletedCallback? onCompleted,
    SplashErrorCallback? onError,
    bool useScaffold = true,
  }) : this._internal(
          key: key,
          backgroundColor: backgroundColor,
          animationDuration: animationDuration,
          transitionType:
              pageTransitionType ?? PageTransitionType.bottomToTop,
          splashTransition:
              splashTransition ?? SplashTransition.fadeTransition,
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
          onCompleted: onCompleted,
          onError: onError,
          useScaffold: useScaffold,
        );

  /// Creates a splash screen whose destination widget is loaded
  /// asynchronously.
  factory AnimatedSplashScreen.withScreenFunction({
    Key? key,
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
    SplashCompletedCallback? onCompleted,
    SplashErrorCallback? onError,
    bool useScaffold = true,
  }) {
    return AnimatedSplashScreen._internal(
      key: key,
      type: SplashType.backgroundScreenReturn,
      animationDuration: animationDuration,
      transitionType:
          pageTransitionType ?? PageTransitionType.bottomToTop,
      splashTransition:
          splashTransition ?? SplashTransition.fadeTransition,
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
      onCompleted: onCompleted,
      onError: onError,
      useScaffold: useScaffold,
    );
  }

  /// Creates a splash screen whose named route is loaded asynchronously.
  factory AnimatedSplashScreen.withScreenRouteFunction({
    Key? key,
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
    SplashCompletedCallback? onCompleted,
    SplashErrorCallback? onError,
    bool useScaffold = true,
  }) {
    return AnimatedSplashScreen._internal(
      key: key,
      type: SplashType.backgroundScreenReturn,
      animationDuration: animationDuration,
      transitionType:
          pageTransitionType ?? PageTransitionType.bottomToTop,
      splashTransition:
          splashTransition ?? SplashTransition.fadeTransition,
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
      onCompleted: onCompleted,
      onError: onError,
      useScaffold: useScaffold,
    );
  }

  const AnimatedSplashScreen._internal({
    super.key,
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
    required this.onCompleted,
    required this.onError,
    required this.useScaffold,
  });

  @override
  State<AnimatedSplashScreen> createState() =>
      _AnimatedSplashScreenState();
}

class _AnimatedSplashScreenState
    extends State<AnimatedSplashScreen>
    with SingleTickerProviderStateMixin {
  static const _defaultAnimationDuration =
      Duration(milliseconds: 800);

  static const _minimumSplashDuration = 100;

  late final AnimationController _animationController;

  late CurvedAnimation _curvedAnimation;

  late Animation<dynamic> _animation;

  Timer? _delayTimer;

  Completer<void>? _delayCompleter;

  bool _disposed = false;

  bool _executionStarted = false;

  bool _completed = false;

  bool _navigationStarted = false;

  bool get _isActive => mounted && !_disposed;

  @override
  void initState() {
    super.initState();

    _animationController = AnimationController(
      duration:
          widget.animationDuration ?? _defaultAnimationDuration,
      vsync: this,
    );

    _curvedAnimation = CurvedAnimation(
      parent: _animationController,
      curve: widget.curve,
    );

    _configureAnimation();

    // Start after the first frame, when the widget has been built
    // and its navigation context is available.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_isActive) return;

      unawaited(_runTransition());
    });
  }

  @override
  void didUpdateWidget(
    covariant AnimatedSplashScreen oldWidget,
  ) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.animationDuration != widget.animationDuration) {
      _animationController.duration =
          widget.animationDuration ?? _defaultAnimationDuration;
    }

    final curveChanged = oldWidget.curve != widget.curve;

    final transitionChanged =
        oldWidget.splashTransition != widget.splashTransition;

    final tweenChanged =
        oldWidget.customAnimation != widget.customAnimation;

    if (curveChanged) {
      _curvedAnimation.dispose();

      _curvedAnimation = CurvedAnimation(
        parent: _animationController,
        curve: widget.curve,
      );
    }

    if (curveChanged || transitionChanged || tweenChanged) {
      _configureAnimation();
    }

    // Rebuilding the widget does not restart a completed splash.
    // Use a different Key to explicitly start a new execution.
  }

  void _configureAnimation() {
    final tween = widget.customAnimation ??
        _defaultAnimation(widget.splashTransition);

    final animation = tween.animate(_curvedAnimation);

    if (!_isCompatibleAnimation(animation)) {
      throw ArgumentError(
        'The customTween is incompatible with '
        '${widget.splashTransition.name}. '
        'Expected ${_expectedAnimationType()}.',
      );
    }

    _animation = animation;
  }

  Animatable<dynamic> _defaultAnimation(
    SplashTransition transition,
  ) {
    return switch (transition) {
      SplashTransition.slideTransition => Tween<Offset>(
          begin: const Offset(1, 0),
          end: Offset.zero,
        ),
      SplashTransition.decoratedBoxTransition => DecorationTween(
          begin: const BoxDecoration(
            color: Colors.redAccent,
          ),
          end: const BoxDecoration(
            color: Colors.black87,
          ),
        ),
      SplashTransition.scaleTransition ||
      SplashTransition.rotationTransition ||
      SplashTransition.sizeTransition ||
      SplashTransition.fadeTransition =>
        Tween<double>(
          begin: 0,
          end: 1,
        ),
    };
  }

  bool _isCompatibleAnimation(Animation<dynamic> animation) {
    return switch (widget.splashTransition) {
      SplashTransition.slideTransition =>
        animation is Animation<Offset>,
      SplashTransition.decoratedBoxTransition =>
        animation is Animation<Decoration>,
      SplashTransition.scaleTransition ||
      SplashTransition.rotationTransition ||
      SplashTransition.sizeTransition ||
      SplashTransition.fadeTransition =>
        animation is Animation<double>,
    };
  }

  String _expectedAnimationType() {
    return switch (widget.splashTransition) {
      SplashTransition.slideTransition => 'Animatable<Offset>',
      SplashTransition.decoratedBoxTransition =>
        'Animatable<Decoration>',
      _ => 'Animatable<double>',
    };
  }

  void _validateConfiguration() {
    if (widget.splashIconSize != null &&
        (!widget.splashIconSize!.isFinite ||
            widget.splashIconSize! <= 0)) {
      throw ArgumentError.value(
        widget.splashIconSize,
        'splashIconSize',
        'Must be a positive finite number.',
      );
    }

    if (widget.animationDuration?.isNegative ?? false) {
      throw ArgumentError.value(
        widget.animationDuration,
        'animationDuration',
        'Must not be negative.',
      );
    }

    if (widget.type == SplashType.backgroundScreenReturn &&
        widget.function == null) {
      throw StateError(
        'An asynchronous splash requires a destination function.',
      );
    }

    if (widget.disableNavigation) return;

    if (widget.type == SplashType.simpleSplash &&
        widget.nextScreen == null &&
        widget.nextRoute == null) {
      throw StateError(
        'Provide nextScreen or nextRoute when automatic navigation '
        'is enabled. For custom navigation, set '
        'disableNavigation to true and use onCompleted.',
      );
    }

    if (widget.nextRoute != null &&
        widget.nextRoute!.trim().isEmpty) {
      throw ArgumentError.value(
        widget.nextRoute,
        'nextRoute',
        'The route name must not be empty.',
      );
    }
  }

  Future<void> _runTransition() async {
    if (!_isActive || _executionStarted) return;

    _executionStarted = true;

    try {
      _validateConfiguration();

      // orCancel ensures that disposing or cancelling the animation
      // completes this Future with TickerCanceled instead of leaving
      // it pending indefinitely.
      await _animationController.forward().orCancel;

      if (!_isActive) return;

      final destination = await _resolveDestination();

      if (!_isActive) return;

      await _waitForSplashDuration();

      if (!_isActive) return;

      await _complete(destination);
    } on TickerCanceled {
      // The animation was cancelled because its execution ended.
      return;
    } catch (error, stackTrace) {
      if (!_isActive) return;

      _reportError(error, stackTrace);
    }
  }

  Future<Object?> _resolveDestination() async {
    if (widget.type == SplashType.backgroundScreenReturn) {
      final function = widget.function;

      if (function == null) {
        throw StateError(
          'The asynchronous destination function is missing.',
        );
      }

      return await function();
    }

    // Preserve the existing priority of named routes over widgets.
    return widget.nextRoute ?? widget.nextScreen;
  }

  Future<void> _waitForSplashDuration() {
    final duration = widget.duration < _minimumSplashDuration
        ? _minimumSplashDuration
        : widget.duration;

    _delayTimer?.cancel();

    final completer = Completer<void>();

    _delayCompleter = completer;

    _delayTimer = Timer(
      Duration(milliseconds: duration),
      () {
        _delayTimer = null;
        _delayCompleter = null;

        if (!completer.isCompleted) {
          completer.complete();
        }
      },
    );

    return completer.future;
  }

  void _cancelDelay() {
    _delayTimer?.cancel();
    _delayTimer = null;

    final completer = _delayCompleter;
    _delayCompleter = null;

    // Complete the Future so the async execution can exit instead
    // of remaining suspended after the widget is disposed.
    if (completer != null && !completer.isCompleted) {
      completer.complete();
    }
  }

  Future<void> _complete(Object? destination) async {
    if (!_isActive || _completed) return;

    _completed = true;

    // Do not navigate automatically if another route has already
    // replaced or covered the splash screen.
    if (!widget.disableNavigation && !_isCurrentRoute()) {
      return;
    }

    final callback = widget.onCompleted;

    if (callback != null) {
      await callback();
    }

    if (!_isActive || widget.disableNavigation) return;

    // Recheck after the callback, since it may have changed navigation.
    if (!_isCurrentRoute()) return;

    _navigate(destination);
  }

  bool _isCurrentRoute() {
    if (!_isActive) return false;

    final route = ModalRoute.of(context);

    return route == null || route.isCurrent;
  }

  void _navigate(Object? destination) {
    if (!_isActive || _navigationStarted) return;

    if (destination is! Widget && destination is! String) {
      throw StateError(
        'The splash destination must be a Widget or a named route.',
      );
    }

    if (destination is String && destination.trim().isEmpty) {
      throw StateError(
        'The destination route must not be empty.',
      );
    }

    final navigator = Navigator.maybeOf(context);

    if (navigator == null) {
      throw StateError(
        'AnimatedSplashScreen could not find a Navigator. '
        'Place the widget below a Navigator, or set '
        'disableNavigation to true and perform custom navigation '
        'using onCompleted.',
      );
    }

    _navigationStarted = true;

    if (destination is String) {
      unawaited(
        navigator.pushReplacementNamed<void, void>(
          destination,
        ),
      );

      return;
    }

    if (destination is Widget) {
      unawaited(
        navigator.pushReplacement<void, void>(
          PageTransition<void>(
            type: widget.transitionType,
            child: destination,
            alignment: Alignment.topCenter,
          ),
        ),
      );
    }
  }

  void _reportError(
    Object error,
    StackTrace stackTrace,
  ) {
    final callback = widget.onError;

    if (callback != null) {
      try {
        callback(error, stackTrace);
        return;
      } catch (callbackError, callbackStackTrace) {
        FlutterError.reportError(
          FlutterErrorDetails(
            exception: callbackError,
            stack: callbackStackTrace,
            library: 'animated_splash_screen',
            context: ErrorDescription(
              'while executing the onError callback',
            ),
          ),
        );
      }
    }

    FlutterError.reportError(
      FlutterErrorDetails(
        exception: error,
        stack: stackTrace,
        library: 'animated_splash_screen',
        context: ErrorDescription(
          'while completing the splash screen',
        ),
      ),
    );
  }

  Widget _splashContent(double size) {
    final splash = widget.splash;

    if (splash is String) {
      if (splash.startsWith('[n]')) {
        return Image.network(
          splash.substring(3),
        );
      }

      return Image.asset(splash);
    }

    if (splash is IconData) {
      return Icon(
        splash,
        size: size,
      );
    }

    if (splash is Widget) {
      return splash;
    }

    throw ArgumentError.value(
      splash,
      'splash',
      'Expected an asset path, a [n]-prefixed network URL, '
          'IconData, or Widget.',
    );
  }

  Widget _buildSplash() {
    final size = widget.splashIconSize ??
        MediaQuery.sizeOf(context).shortestSide * 0.2;

    final content = SizedBox(
      height: size,
      child: _splashContent(size),
    );

    final centeredContent = widget.centered
        ? Center(child: content)
        : content;

    return switch (widget.splashTransition) {
      SplashTransition.slideTransition => SlideTransition(
          position: _animation as Animation<Offset>,
          child: centeredContent,
        ),
      SplashTransition.scaleTransition => ScaleTransition(
          scale: _animation as Animation<double>,
          child: centeredContent,
        ),
      SplashTransition.rotationTransition => RotationTransition(
          turns: _animation as Animation<double>,
          child: centeredContent,
        ),
      SplashTransition.sizeTransition => SizeTransition(
          sizeFactor: _animation as Animation<double>,
          child: centeredContent,
        ),
      SplashTransition.fadeTransition => FadeTransition(
          opacity: _animation as Animation<double>,
          child: centeredContent,
        ),
      SplashTransition.decoratedBoxTransition =>
        DecoratedBoxTransition(
          decoration: _animation as Animation<Decoration>,
          child: centeredContent,
        ),
    };
  }

  @override
  Widget build(BuildContext context) {
    final content = _buildSplash();

    if (!widget.useScaffold) {
      return ColoredBox(
        color: widget.backgroundColor,
        child: content,
      );
    }

    return Scaffold(
      backgroundColor: widget.backgroundColor,
      body: content,
    );
  }

  @override
  void dispose() {
    _disposed = true;

    _cancelDelay();

    _curvedAnimation.dispose();

    _animationController.dispose();

    super.dispose();
  }
}
