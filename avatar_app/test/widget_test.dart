// This is a basic Flutter widget test for the Avatar Maker App.

import 'package:flutter_test/flutter_test.dart';
import 'package:avatar_app/main.dart';

void main() {
  testWidgets('Avatar Maker App loads correctly', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const AvatarApp());

    // Verify that the app loads with the Avatar Maker title
    expect(find.text('Avatar Maker'), findsOneWidget);

    // Verify loading state is shown initially
    expect(find.text('Loading avatar parts...'), findsOneWidget);
  });
}
