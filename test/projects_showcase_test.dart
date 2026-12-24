import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:portfolio/main.dart';
import 'package:portfolio/theme/app_theme.dart';
import 'package:portfolio/widgets/project_card.dart';

void main() {
  Future<void> pumpApp(WidgetTester tester, Size size) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const PortfolioApp());
    await tester.pump(const Duration(milliseconds: 600));
  }

  Finder cardFor(String title) =>
      find.ancestor(of: find.text(title), matching: find.byType(ProjectCard));

  for (final (name, size) in [
    ('desktop', const Size(1280, 900)),
    ('mobile', const Size(800, 900)),
  ]) {
    testWidgets('all projects are listed on $name', (tester) async {
      await pumpApp(tester, size);

      expect(find.byType(ProjectCard), findsNWidgets(6));
      expect(cardFor('Papa Johns Ordering App'), findsOneWidget);
      expect(cardFor('GO Smart HR App'), findsOneWidget);

      // The two newest apps come before every other project.
      double top(String title) => tester.getTopLeft(cardFor(title)).dy;
      for (final title in ['Papa Johns Ordering App', 'GO Smart HR App']) {
        expect(top(title), lessThan(top('Step2English')));
        expect(top(title), lessThan(top("Stack'd Burger POS & Ordering")));
        expect(top(title), lessThan(top('Mostasmer')));
      }

      await tester.pumpWidget(const SizedBox());
    });
  }

  for (final (title, slides) in [
    ('Papa Johns Ordering App', 9),
    ('GO Smart HR App', 11),
  ]) {
    testWidgets('$title showcase opens and pages through slides', (
      tester,
    ) async {
      await pumpApp(tester, const Size(1280, 900));

      final project = tester.widget<ProjectCard>(cardFor(title)).project;
      expect(project.showcaseImages, hasLength(slides));
      for (final path in [
        project.projectImageUrl!,
        ...project.showcaseImages,
      ]) {
        expect((await rootBundle.load(path)).lengthInBytes, greaterThan(0));
      }

      // Show the card alone, clear of the floating navbar.
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              child: Center(
                child: SizedBox(
                  width: 520,
                  child: ProjectCard(
                    project: project,
                    onLaunchUrl: (_) {},
                    theme: AppThemes.cyberIndigo,
                  ),
                ),
              ),
            ),
          ),
        ),
      );

      final button = find.text('View Screens');
      await tester.ensureVisible(button);
      await tester.pump();
      await tester.tap(button);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.text('1 / $slides'), findsOneWidget);

      await tester.tap(find.byTooltip('Next'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.text('2 / $slides'), findsOneWidget);

      await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.text('1 / $slides'), findsOneWidget);

      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.text('1 / $slides'), findsNothing);

      await tester.pumpWidget(const SizedBox());
    });
  }
}
