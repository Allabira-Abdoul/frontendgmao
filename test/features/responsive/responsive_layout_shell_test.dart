import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/features/responsive/responsive_layout_shell.dart';

void main() {
  Widget createTestWidget({required int currentIndex}) {
    return MaterialApp(
      home: Scaffold(
        body: ResponsiveLayoutShell(
          currentIndex: currentIndex,
          child: const Text('Test Child Content'),
        ),
      ),
    );
  }

  group('ResponsiveLayoutShell Widget Tests', () {
    testWidgets('renders mobile layout when width is under 800', (WidgetTester tester) async {
      tester.view.physicalSize = const Size(400, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(createTestWidget(currentIndex: 0));
      await tester.pumpAndSettle();

      // Mobile app bar should be visible
      expect(find.text('SkyOps CMMS'), findsOneWidget);
      // Bottom navigation bar should be visible
      expect(find.byType(BottomNavigationBar), findsOneWidget);
      
      // Desktop sidebar should not be visible
      expect(find.text('SkyOps Terminal A'), findsNothing);
      
      // Content should be visible
      expect(find.text('Test Child Content'), findsOneWidget);
    });

    testWidgets('renders desktop layout when width is 800 or more', (WidgetTester tester) async {
      tester.view.physicalSize = const Size(1024, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(createTestWidget(currentIndex: 0));
      await tester.pumpAndSettle();

      // Desktop sidebar should be visible
      expect(find.text('SkyOps Terminal A'), findsOneWidget);
      expect(find.text('New Work Order'), findsOneWidget);
      
      // Bottom navigation bar should not be visible
      expect(find.byType(BottomNavigationBar), findsNothing);
      
      // Content should be visible
      expect(find.text('Test Child Content'), findsOneWidget);
    });
  });
}
