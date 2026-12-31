import 'package:flutter_test/flutter_test.dart';
import 'package:capora/services/shelter_service.dart';

void main() {
  group('ShelterService', () {
    test('checkIn and checkOut update occupied and available beds', () {
      final service = ShelterService.instance;
      final before = service.getById('sh-1');
      final initialOccupied = before.occupiedBeds;

      expect(service.checkIn('sh-1', guestName: 'Guest A'), isTrue);
      expect(service.getById('sh-1').occupiedBeds, initialOccupied + 1);

      expect(service.checkOut('sh-1', guestName: 'Guest A'), isTrue);
      expect(service.getById('sh-1').occupiedBeds, initialOccupied);
    });

    test('updateCapacity clamps occupied beds within totalBeds', () {
      final service = ShelterService.instance;
      final ok = service.updateCapacity(
        'sh-2',
        totalBeds: 50,
        occupiedBeds: 42,
        isAcceptingIntake: true,
      );
      expect(ok, isTrue);
      final updated = service.getById('sh-2');
      expect(updated.totalBeds, 50);
      expect(updated.availableBeds, 8);
    });
  });
}
