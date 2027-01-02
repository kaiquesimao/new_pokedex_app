import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pokedex_app/core/constants/responsive_layout.dart';
import 'package:pokedex_app/shared/widgets/app_floating_header.dart';

Widget _wrap(Widget child) {
  return MaterialApp(home: child);
}

void main() {
  testWidgets('AppFloatingHeader renders rounded floating chrome and centered title', (
    tester,
  ) async {
    var backPressed = false;
    var actionPressed = false;

    await tester.pumpWidget(
      _wrap(
        Scaffold(
          body: AppFloatingHeader(
            title: 'Moves',
            onBack: () => backPressed = true,
            actions: [
              IconButton(
                icon: const Icon(Icons.tune),
                onPressed: () => actionPressed = true,
              ),
            ],
          ),
        ),
      ),
    );

    final material = tester.widget<Material>(
      find.descendant(
        of: find.byType(AppFloatingHeader),
        matching: find.byType(Material),
      ).first,
    );
    expect(
      material.borderRadius,
      BorderRadius.circular(AppFloatingHeader.cornerRadius),
    );
    expect(material.clipBehavior, Clip.antiAlias);
    expect(material.elevation, 2);

    final sizedBox = tester.widget<SizedBox>(
      find.descendant(
        of: find.byType(AppFloatingHeader),
        matching: find.byWidgetPredicate(
          (widget) =>
              widget is SizedBox &&
              widget.height == AppFloatingHeader.barHeight,
        ),
      ),
    );
    expect(sizedBox.height, AppFloatingHeader.barHeight);

    expect(find.text('Moves'), findsOneWidget);
    expect(find.byType(BackButton), findsOneWidget);

    await tester.tap(find.byType(BackButton));
    await tester.tap(find.byIcon(Icons.tune));
    expect(backPressed, isTrue);
    expect(actionPressed, isTrue);
  });

  testWidgets('AppFloatingHeader hides back button when showBackButton is false', (
    tester,
  ) async {
    await tester.pumpWidget(
      _wrap(
        const Scaffold(
          body: AppFloatingHeader(
            title: 'Guess',
            showBackButton: false,
          ),
        ),
      ),
    );

    expect(find.text('Guess'), findsOneWidget);
    expect(find.byType(BackButton), findsNothing);
  });

  testWidgets('AppFloatingHeader dark mode uses flat elevation', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData.dark(),
        home: const Scaffold(
          body: AppFloatingHeader(title: 'Dark'),
        ),
      ),
    );

    final material = tester.widget<Material>(
      find.descendant(
        of: find.byType(AppFloatingHeader),
        matching: find.byType(Material),
      ).first,
    );
    expect(material.elevation, 0);
  });

  testWidgets(
    'AppFloatingHeaderScaffold constrains header and body to maxContentWidth on wide viewports',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(1200, 800));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await tester.pumpWidget(
        _wrap(
          const AppFloatingHeaderScaffold(
            title: 'Leaderboard',
            body: ColoredBox(
              key: Key('wide_body'),
              color: Colors.blue,
              child: SizedBox.expand(),
            ),
          ),
        ),
      );

      final headerRect = tester.getRect(find.byType(AppFloatingHeader));
      final bodyRect = tester.getRect(find.byKey(const Key('wide_body')));

      expect(headerRect.width, ResponsiveLayout.maxContentWidth);
      expect(bodyRect.width, ResponsiveLayout.maxContentWidth);
      expect(headerRect.left, closeTo(bodyRect.left, 0.01));
      expect(headerRect.right, closeTo(bodyRect.right, 0.01));
      expect(headerRect.bottom, lessThanOrEqualTo(bodyRect.top));
    },
  );
}
