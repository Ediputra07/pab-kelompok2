import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_app/widgets/connection_banner.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('pesan luring hilang saat koneksi pulih dan konten tetap ada', (
    tester,
  ) async {
    final status = StreamController<bool>();
    addTearDown(status.close);
    await tester.pumpWidget(
      MaterialApp(
        home: ConnectionBanner(
          status: status.stream,
          child: const Text('Koleksi'),
        ),
      ),
    );
    status.add(false);
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.wifi_off_rounded), findsOneWidget);
    expect(find.text('Koleksi'), findsOneWidget);
    status.add(true);
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.wifi_off_rounded), findsNothing);
    expect(find.text('Koleksi'), findsOneWidget);
  });
}
