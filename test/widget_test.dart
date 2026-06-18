import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fusion_stack/main.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('shows loading then main menu', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(const FusionStackApp());
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
    expect(find.text('Fusion Stack'), findsOneWidget);
    expect(find.text('PLAY'), findsOneWidget);
    expect(find.text('Shop'), findsOneWidget);
    expect(find.text('Badges'), findsOneWidget);
  });
}
