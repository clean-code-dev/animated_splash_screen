import 'package:animated_splash_screen/animated_splash_screen.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

Widget _app({
  required Widget home,
  Map<String, WidgetBuilder> routes = const {},
}) {
  return MaterialApp(home: home, routes: routes);
}

Future<void> _completeSplash(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 100));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('navigates to the configured widget', (tester) async {
    await tester.pumpWidget(
      _app(
        home: AnimatedSplashScreen(
          splash: Icons.home,
          nextScreen: const Text('Destination'),
          animationDuration: Duration.zero,
          duration: 100,
        ),
      ),
    );

    await _completeSplash(tester);

    expect(find.text('Destination'), findsOneWidget);
  });

  testWidgets('loads and navigates to a named route', (tester) async {
    await tester.pumpWidget(
      _app(
        home: AnimatedSplashScreen.withScreenRouteFunction(
          splash: Icons.home,
          screenRouteFunction: () async => '/destination',
          animationDuration: Duration.zero,
          duration: 100,
        ),
        routes: {'/destination': (_) => const Text('Route destination')},
      ),
    );

    await _completeSplash(tester);

    expect(find.text('Route destination'), findsOneWidget);
  });

  testWidgets('runs destination callback without navigating when disabled', (
    tester,
  ) async {
    var callbackWasCalled = false;

    await tester.pumpWidget(
      _app(
        home: AnimatedSplashScreen.withScreenFunction(
          splash: Icons.home,
          screenFunction: () async {
            callbackWasCalled = true;
            return const Text('Destination');
          },
          animationDuration: Duration.zero,
          disableNavigation: true,
        ),
      ),
    );

    await tester.pump();
    await tester.pump();

    expect(callbackWasCalled, isTrue);
    expect(find.text('Destination'), findsNothing);
  });

  testWidgets('does not navigate after the splash is disposed', (tester) async {
    await tester.pumpWidget(
      _app(
        home: AnimatedSplashScreen(
          splash: Icons.home,
          nextScreen: const Text('Destination'),
          animationDuration: Duration.zero,
          duration: 500,
        ),
      ),
    );
    await tester.pump();

    await tester.pumpWidget(_app(home: const Text('Replacement')));
    await tester.pump(const Duration(seconds: 1));

    expect(find.text('Replacement'), findsOneWidget);
    expect(find.text('Destination'), findsNothing);
    expect(tester.takeException(), isNull);
  });
}
