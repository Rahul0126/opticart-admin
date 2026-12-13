import 'package:flutter_test/flutter_test.dart';
import 'package:opticart_admin/main.dart';

void main() {
  testWidgets('admin dashboard renders overview and store actions', (tester) async {
    await tester.pumpWidget(const OpticartAdminApp());

    expect(find.text('Here’s your store overview'), findsOneWidget);
    expect(find.text('Sales overview'), findsOneWidget);
    expect(find.text('Quick actions'), findsOneWidget);
    expect(find.text('Recent orders'), findsOneWidget);
  });
}

