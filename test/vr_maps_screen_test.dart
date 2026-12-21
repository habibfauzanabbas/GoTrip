import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gotrip/data/datasources/seed_data.dart';
import 'package:gotrip/ui/screens/vr_panorama/vr_panorama_screen.dart';

void main() {
  testWidgets(
    'VRPanoramaScreen menampilkan estimasi jarak dan pintasan Google Maps & Street View tanpa overflow',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(320, 640));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final destination = SeedData.destinations.first;

      await tester.pumpWidget(
        MaterialApp(
          home: MediaQuery(
            data: const MediaQueryData(
              size: Size(320, 640),
              textScaler: TextScaler.linear(1.3),
            ),
            child: VRPanoramaScreen(destination: destination),
          ),
        ),
      );

      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));
      expect(tester.takeException(), isNull);

      expect(find.text('Peta & Street View'), findsOneWidget);
      expect(find.text(destination.name), findsOneWidget);
      expect(find.text('Jarak Lurus'), findsOneWidget);

      await tester.scrollUntilVisible(
        find.text('Lihat Titik Lokasi di Peta'),
        150,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pump(const Duration(milliseconds: 200));
      expect(tester.takeException(), isNull);

      expect(find.text('Lihat Rute & Jarak di Google Maps'), findsOneWidget);
      expect(find.text('Buka Google Street View'), findsOneWidget);
      expect(find.text('Lihat Titik Lokasi di Peta'), findsOneWidget);

      await tester.scrollUntilVisible(
        find.text('Info Sekitar Lokasi'),
        150,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pump(const Duration(milliseconds: 200));
      expect(tester.takeException(), isNull);
      expect(find.text('Info Sekitar Lokasi'), findsOneWidget);
    },
  );
}
