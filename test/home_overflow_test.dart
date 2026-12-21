import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gotrip/data/datasources/seed_data.dart';
import 'package:gotrip/services/app_service.dart';
import 'package:gotrip/ui/screens/home/home_screen.dart';
import 'package:gotrip/ui/widgets/cards/open_trip_card.dart';

void main() {
  setUpAll(() async {
    await AppService().initialize();
  });

  testWidgets(
    'HomeScreen tidak mengalami overflow pada layar 320x640 dengan textScale 1.3',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(320, 640));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await tester.pumpWidget(
        MaterialApp(
          home: MediaQuery(
            data: const MediaQueryData(
              size: Size(320, 640),
              textScaler: TextScaler.linear(1.3),
            ),
            child: const HomeScreen(),
          ),
        ),
      );

      await tester.pump();
      await tester.pump(const Duration(milliseconds: 250));

      expect(tester.takeException(), isNull);

      // Uji pergantian kategori untuk memastikan pill kategori & daftar trip tetap aman.
      await tester.tap(find.text('Gunung'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 250));

      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'OpenTripCard compact tidak mengalami overflow pada layar sempit dan textScale 1.3',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(320, 640));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final sampleTrip = SeedData.openTrips.first;

      await tester.pumpWidget(
        MaterialApp(
          home: MediaQuery(
            data: const MediaQueryData(
              size: Size(320, 640),
              textScaler: TextScaler.linear(1.3),
            ),
            child: Scaffold(
              body: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: OpenTripCard(
                  trip: sampleTrip,
                  isCompact: true,
                  onTap: () {},
                ),
              ),
            ),
          ),
        ),
      );

      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));

      expect(tester.takeException(), isNull);
    },
  );
}
