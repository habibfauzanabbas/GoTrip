import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gotrip/data/datasources/seed_data.dart';
import 'package:gotrip/data/models/booking_model.dart';
import 'package:gotrip/data/models/destination_model.dart';
import 'package:gotrip/data/models/open_trip_model.dart';
import 'package:gotrip/ui/widgets/common/app_image.dart';

void main() {
  const expectedAssetsByDestId = <String, String>{
    'dest_001': 'assets/images/pesawaran.jpeg',
    'dest_002': 'assets/images/ratai.jpg',
    'dest_003': 'assets/images/nirwana.jpg',
    'dest_004': 'assets/images/seribu.jpg',
    'dest_005': 'assets/images/rajabasa.jpeg',
    'dest_006': 'assets/images/pesagi.jpg',
    'dest_007': 'assets/images/tanggamus.jpg',
    'dest_008': 'assets/images/pahawang.jpg',
    'dest_009': 'assets/images/tegal_mas.jpeg',
  };

  group('Pemetaan foto lokal destinasi & open trip', () {
    test('SeedData memakai 8 foto lokal yang sama untuk destinasi dan open trip', () {
      for (final entry in expectedAssetsByDestId.entries) {
        final dest = SeedData.destinations.firstWhere((d) => d.id == entry.key);
        final trip =
            SeedData.openTrips.firstWhere((t) => t.destinationId == entry.key);

        expect(dest.imageUrl, entry.value);
        expect(dest.images, [entry.value]);
        expect(trip.imageUrl, entry.value);
      }

      // Destinasi lain tetap memakai URL seperti sebelumnya dan tidak dihapus.
      final mahitam =
          SeedData.destinations.firstWhere((d) => d.id == 'dest_010');
      final mutun =
          SeedData.destinations.firstWhere((d) => d.id == 'dest_011');
      expect(mahitam.imageUrl, startsWith('https://'));
      expect(mutun.imageUrl, startsWith('https://'));
    });

    test('fromJson Firestore otomatis memakai path lokal meski URL lama tersimpan', () {
      final dest = DestinationModel.fromJson({
        'id': 'dest_006',
        'name': 'Gunung Pesagi',
        'images': [
          'https://images.unsplash.com/photo-1513836279014-a89f7a76ae86?w=1080',
        ],
        'vrUrl':
            'https://images.unsplash.com/photo-1513836279014-a89f7a76ae86?w=1600',
        'category': 'gunung',
        'rating': 4.9,
        'reviewCount': 58,
        'hasVR': true,
      });
      expect(dest.imageUrl, 'assets/images/pesagi.jpg');
      expect(dest.images, ['assets/images/pesagi.jpg']);
      expect(dest.vrUrl, 'assets/images/pesagi.jpg');

      final tripByNameOnly = OpenTripModel.fromJson({
        'id': 'custom_trip',
        'destinationId': 'custom_dest',
        'destinationName': 'Pulau Tegal Mas',
        'imageUrl': 'https://images.unsplash.com/photo-old-url.jpg',
        'price': 185000,
        'capacity': 25,
        'availableSlots': 12,
      });
      expect(tripByNameOnly.imageUrl, 'assets/images/tegal_mas.jpeg');

      final booking = BookingModel.fromJson({
        'id': 'GT-2027-00001',
        'tripId': 'trip_008',
        'destinationId': 'dest_008',
        'tripName': 'Open Trip Pulau Pahawang',
        'destinationName': 'Pulau Pahawang',
        'imageUrl': 'https://images.unsplash.com/photo-old-url.jpg',
      });
      expect(booking.imageUrl, 'assets/images/pahawang.jpg');
    });
  });

  group('Widget AppImage', () {
    testWidgets('memakai Image.asset untuk path lokal dan CachedNetworkImage untuk http',
        (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: Column(
              children: [
                AppImage(
                  imageUrl: 'assets/images/pesagi.jpg',
                  width: 100,
                  height: 80,
                ),
                AppImage(
                  imageUrl: 'https://example.com/pesawaran.jpg',
                  width: 100,
                  height: 80,
                ),
                AppImage(
                  imageUrl: '',
                  width: 100,
                  height: 80,
                ),
              ],
            ),
          ),
        ),
      );

      await tester.pump();

      expect(find.byType(Image), findsAtLeastNWidgets(1));
      expect(find.byType(CachedNetworkImage), findsOneWidget);
      expect(find.byIcon(Icons.landscape_rounded), findsOneWidget);
    });
  });
}
