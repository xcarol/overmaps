import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:overmaps/core/theme/app_theme.dart';
import 'package:overmaps/core/theme/theme_service.dart';
import 'package:overmaps/core/widgets/app_empty_state.dart';
import 'package:overmaps/core/widgets/app_error_view.dart';

void main() {
  Widget wrapWithDarkTheme(Widget child, {TextScaler? textScaler}) {
    final theme = AppTheme.buildDarkTheme(ThemeService());
    return MaterialApp(
      themeMode: ThemeMode.dark,
      theme: theme,
      darkTheme: theme,
      home: MediaQuery(
        data: MediaQueryData(textScaler: textScaler ?? TextScaler.noScaling),
        child: Scaffold(body: child),
      ),
    );
  }

  group('AppEmptyState', () {
    testWidgets('renders title, message, icon and handles action tap',
        (tester) async {
      var tapped = false;

      await tester.pumpWidget(
        wrapWithDarkTheme(
          AppEmptyState(
            icon: Icons.search_off,
            title: 'No results',
            message: 'Try another query',
            actionLabel: 'Clear',
            onAction: () => tapped = true,
          ),
        ),
      );

      expect(find.byIcon(Icons.search_off), findsOneWidget);
      expect(find.text('No results'), findsOneWidget);
      expect(find.text('Try another query'), findsOneWidget);

      await tester.tap(find.text('Clear'));
      await tester.pump();
      expect(tapped, isTrue);
    });

    testWidgets('does not overflow on narrow viewport at 2.0x text scale',
        (tester) async {
      tester.view.physicalSize = const Size(360, 320);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        wrapWithDarkTheme(
          const AppEmptyState(
            title: 'No results found for this long query',
            message: 'Try searching for a different city, region, or country.',
          ),
          textScaler: const TextScaler.linear(2.0),
        ),
      );

      expect(tester.takeException(), isNull);
    });
  });

  group('AppErrorView', () {
    testWidgets('renders error details and invokes onRetry callback',
        (tester) async {
      var retried = false;

      await tester.pumpWidget(
        wrapWithDarkTheme(
          AppErrorView(
            icon: Icons.wifi_off,
            title: 'Connection error',
            message: 'Check your internet connection',
            retryLabel: 'Retry now',
            onRetry: () => retried = true,
          ),
        ),
      );

      expect(find.byIcon(Icons.wifi_off), findsOneWidget);
      expect(find.text('Connection error'), findsOneWidget);
      expect(find.text('Check your internet connection'), findsOneWidget);

      final retryButton = find.widgetWithText(FilledButton, 'Retry now');
      expect(retryButton, findsOneWidget);

      final buttonSize = tester.getSize(retryButton);
      expect(buttonSize.width, greaterThanOrEqualTo(48.0));
      expect(buttonSize.height, greaterThanOrEqualTo(48.0));

      await tester.tap(retryButton);
      await tester.pump();
      expect(retried, isTrue);
    });

    testWidgets('omits retry button when onRetry is null', (tester) async {
      await tester.pumpWidget(
        wrapWithDarkTheme(
          const AppErrorView(
            title: 'Fatal error',
          ),
        ),
      );

      expect(find.text('Fatal error'), findsOneWidget);
      expect(find.byType(FilledButton), findsNothing);
    });
  });
}
