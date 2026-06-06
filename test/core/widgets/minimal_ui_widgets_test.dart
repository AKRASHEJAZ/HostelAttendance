import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hostel_attendance/app/theme/app_theme.dart';
import 'package:hostel_attendance/core/widgets/app_empty_state_card.dart';
import 'package:hostel_attendance/core/widgets/app_page_header.dart';
import 'package:hostel_attendance/core/widgets/app_section_card.dart';

void main() {
  Widget buildFrame(Widget child) {
    return MaterialApp(
      theme: AppTheme.dark(),
      home: Scaffold(body: Center(child: child)),
    );
  }

  testWidgets('page and section headers stay minimal without subtitle', (
    tester,
  ) async {
    await tester.pumpWidget(
      buildFrame(
        const Column(
          children: [
            AppPageHeader(title: 'Rooms'),
            AppSectionCard(title: 'Date'),
          ],
        ),
      ),
    );

    expect(find.text('Rooms'), findsOneWidget);
    expect(find.text('Date'), findsOneWidget);
    expect(find.byType(TextButton), findsNothing);
  });

  testWidgets('empty state hides message and action when omitted', (
    tester,
  ) async {
    await tester.pumpWidget(
      buildFrame(
        const AppEmptyStateCard(
          icon: Icons.people_outline,
          title: 'No students',
        ),
      ),
    );

    expect(find.text('No students'), findsOneWidget);
    expect(find.byType(ElevatedButton), findsNothing);
  });
}
