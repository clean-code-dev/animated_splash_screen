# Animated Splash Screen

A customizable Flutter widget for animated splash screens with widget, asset,
and network image content.

![Animated splash screen demo](https://user-images.githubusercontent.com/22732544/83060360-b3e21000-a031-11ea-9666-834f08e43045.gif)

## Requirements

- Dart 3.12 or newer
Version 2 uses Flutter's standalone `material_ui` package. Import it in apps
[Flutter migration guide](https://docs.flutter.dev/release/breaking-changes/material-ui-and-cupertino-ui).

## Install

```sh
flutter pub add animated_splash_screen material_ui
```

## Basic usage

```dart
import 'package:animated_splash_screen/animated_splash_screen.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  runApp(
    MaterialApp(
      home: AnimatedSplashScreen(
        splash: Icons.rocket_launch,
        nextScreen: const HomeScreen(),
        splashTransition: SplashTransition.fadeTransition,
        pageTransitionType: PageTransitionType.rightToLeft,
        backgroundColor: Colors.white,
      ),
    ),
  );
}
```

The `splash` parameter accepts an asset path, an `IconData`, or a widget. Prefix
a network image URL with `[n]`:

```dart
AnimatedSplashScreen(
  splash: '[n]https://example.com/logo.png',
  nextScreen: const HomeScreen(),
)
```

## Load a destination asynchronously

Return a widget after loading data or checking the user's session:

```dart
AnimatedSplashScreen.withScreenFunction(
  splash: 'assets/logo.png',
  screenFunction: () async {
    await loadSession();
    return const HomeScreen();
  },
)
```

Or return a named route:

```dart
AnimatedSplashScreen.withScreenRouteFunction(
  splash: Icons.rocket_launch,
  screenRouteFunction: () async => '/home',
)
```

## Options

| Parameter | Purpose |
| --- | --- |
| `splashTransition` | Selects the animation for the splash content. |
| `pageTransitionType` | Selects the page transition from `page_transition`. |
| `animationDuration` | Sets the splash animation length; defaults to 800 ms. |
| `duration` | Sets the delay after the animation; defaults to 2500 ms and has a 100 ms minimum. |
| `customTween` | Supplies an `Animatable` for a custom splash animation. |
| `splashIconSize` | Sets the image or icon height; defaults to 20% of the shortest screen side. |
| `centered` | Centers the splash content when true. |
| `disableNavigation` | Runs the splash without automatic navigation. Async destination callbacks still run. |
| `nextRoute` | Uses a named route instead of `nextScreen` in the default constructor. |

See the [API reference](https://pub.dev/documentation/animated_splash_screen/latest/) and
[`page_transition`](https://pub.dev/packages/page_transition) for the full
transition choices.

## Upgrade from 1.x

Version 2 is a major release. It raises the minimum Dart version to 3.12 and
replaces the deprecated `package:flutter/material.dart`
dependency with `package:material_ui/material_ui.dart`. Update your app's
Material imports as described in the
[Flutter migration guide](https://docs.flutter.dev/release/breaking-changes/material-ui-and-cupertino-ui).

Navigation now stops safely if the splash widget is removed while its animation,
destination callback, or delay is running. `disableNavigation` also applies to
the asynchronous constructors.

## License

MIT. See [LICENSE](LICENSE).
