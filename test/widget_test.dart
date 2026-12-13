import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mowee/widgets/empty_state.dart';

void main() {
  testWidgets('EmptyState menampilkan judul', (tester) async {
    await tester.pumpWidget(const MaterialApp(
      home: Scaffold(
        body: EmptyState(
          icon: Icons.inbox,
          title: 'Belum ada bahan',
          subtitle: 'Tambah bahan pertama kamu',
        ),
      ),
    ));
    expect(find.text('Belum ada bahan'), findsOneWidget);
  });
}