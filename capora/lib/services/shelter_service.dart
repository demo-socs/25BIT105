import 'package:flutter/foundation.dart';
import '../models/shelter.dart';
import 'database_service.dart';

class ShelterCheckEvent {
  final String shelterId;
  final String shelterName;
  final String guestName;
  final bool isCheckIn;
  final DateTime timestamp;

  const ShelterCheckEvent({
    required this.shelterId,
    required this.shelterName,
    required this.guestName,
    required this.isCheckIn,
    required this.timestamp,
  });
}

class ShelterService extends ChangeNotifier {
  ShelterService._internal() {
    _hydrateFromDb();
  }
  static final ShelterService instance = ShelterService._internal();

  static const List<Shelter> sampleShelters = [
    Shelter(
      id: 'sh-1',
      name: 'Capora Central Haven',
      type: 'Emergency',
      description:
          'Primary 24/7 emergency shelter providing immediate overnight beds, hot meals, hygiene facilities, and on-site triage support.',
      eligibility: 'Adults 18+ seeking immediate emergency housing.',
      checkInPolicy: 'Walk-in intake available 24/7; photo ID optional.',
      address: '412 Oakwood Avenue',
      city: 'Metro North',
      phone: '+1 (555) 234-8910',
      email: 'central@capora.app',
      hours: 'Open 24/7',
      coordinator: 'Elena Vance',
      totalBeds: 80,
      occupiedBeds: 64,
      isAcceptingIntake: true,
      amenities: ['24/7 Intake', 'Hot Meals', 'Medical Bay', 'Showers', 'Wi-Fi'],
      unitBreakdown: {'Standard Cots': 60, 'Medical Bays': 12, 'Accessible': 8},
    ),
    Shelter(
      id: 'sh-2',
      name: 'Harborview Family Shelter',
      type: 'Family',
      description:
          'Dedicated family-friendly housing with private rooms, childcare support, laundry, and dedicated caseworkers.',
      eligibility: 'Families with children or expectant mothers.',
      checkInPolicy: 'Scheduled & referral intake daily from 06:00 AM.',
      address: '108 Harbor Boulevard',
      city: 'Eastside',
      phone: '+1 (555) 391-4420',
      email: 'harborview@capora.app',
      hours: '06:00 AM – 11:00 PM',
      coordinator: 'Marcus Lin',
      totalBeds: 45,
      occupiedBeds: 38,
      isAcceptingIntake: true,
      amenities: ['Private Rooms', 'Childcare', 'Laundry', 'Case Support'],
      unitBreakdown: {'Family Suites': 30, 'Crib Rooms': 10, 'Accessible': 5},
    ),
    Shelter(
      id: 'sh-3',
      name: 'St. Jude Medical Respite',
      type: 'Medical',
      description:
          'Post-hospital recovery and medical respite shelter staffed by licensed nurses with medication management.',
      eligibility: 'Individuals discharged from hospital needing recovery.',
      checkInPolicy: 'Hospital or clinic referral preferred; 24/7 nurse desk.',
      address: '720 Mercy Lane',
      city: 'Downtown',
      phone: '+1 (555) 602-1194',
      email: 'respite@capora.app',
      hours: 'Open 24/7',
      coordinator: 'Dr. Priya Nair',
      totalBeds: 30,
      occupiedBeds: 28,
      isAcceptingIntake: true,
      amenities: ['Nursing Care', 'Wheelchair Access', 'Pharmacy', 'Meals'],
      unitBreakdown: {'Recovery Beds': 20, 'Isolation Bays': 6, 'Accessible': 4},
    ),
    Shelter(
      id: 'sh-4',
      name: 'Pinecrest Youth & Young Adult',
      type: 'Youth',
      description:
          'Safe, supportive environment for youth and young adults featuring counseling, study spaces, and job readiness coaching.',
      eligibility: 'Youth & young adults aged 16–24.',
      checkInPolicy: 'Intake screening 07:00 AM – 10:00 PM.',
      address: '89 Pinecrest Drive',
      city: 'West Valley',
      phone: '+1 (555) 847-3309',
      email: 'pinecrest@capora.app',
      hours: '07:00 AM – 10:00 PM',
      coordinator: 'Jordan Brooks',
      totalBeds: 25,
      occupiedBeds: 25,
      isAcceptingIntake: false,
      amenities: ['Counseling', 'Study Lounge', 'Job Coaching', 'Meals'],
      unitBreakdown: {'Single Rooms': 18, 'Shared Pods': 7},
    ),
  ];

  final List<Shelter> _shelters = List<Shelter>.from(sampleShelters);
  final List<ShelterCheckEvent> _history = [];

  List<Shelter> get shelters => List.unmodifiable(_shelters);
  List<Shelter> get history => List.unmodifiable(_history);

  void _hydrateFromDb() {
    final rows = DatabaseService.instance.readTable('shelters');
    if (rows.isNotEmpty) {
      _shelters
        ..clear()
        ..addAll(rows.map(Shelter.fromJson));
    }
  }

  void _persistShelters() {
    DatabaseService.instance.writeTable(
      'shelters',
      _shelters.map((s) => s.toJson()).toList(),
    );
  }

  Shelter getById(String id) {
    return _shelters.firstWhere((s) => s.id == id);
  }

  List<Shelter> search(String query) {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return shelters;
    return _shelters
        .where(
          (s) =>
              s.name.toLowerCase().contains(q) ||
              s.city.toLowerCase().contains(q) ||
              s.address.toLowerCase().contains(q),
        )
        .toList();
  }

  bool checkIn(String shelterId, {String guestName = 'Walk-in Resident'}) {
    final index = _shelters.indexWhere((s) => s.id == shelterId);
    if (index == -1) return false;
    final shelter = _shelters[index];
    if (shelter.availableBeds <= 0) return false;

    _shelters[index] = shelter.copyWith(occupiedBeds: shelter.occupiedBeds + 1);
    _history.insert(
      0,
      ShelterCheckEvent(
        shelterId: shelter.id,
        shelterName: shelter.name,
        guestName: guestName.trim().isEmpty ? 'Walk-in Resident' : guestName.trim(),
        isCheckIn: true,
        timestamp: DateTime.now(),
      ),
    );
    notifyListeners();
    _persistShelters();
    return true;
  }

  bool checkOut(String shelterId, {String guestName = 'Resident'}) {
    final index = _shelters.indexWhere((s) => s.id == shelterId);
    if (index == -1) return false;
    final shelter = _shelters[index];
    if (shelter.occupiedBeds <= 0) return false;

    _shelters[index] = shelter.copyWith(occupiedBeds: shelter.occupiedBeds - 1);
    _history.insert(
      0,
      ShelterCheckEvent(
        shelterId: shelter.id,
        shelterName: shelter.name,
        guestName: guestName.trim().isEmpty ? 'Resident' : guestName.trim(),
        isCheckIn: false,
        timestamp: DateTime.now(),
      ),
    );
    notifyListeners();
    _persistShelters();
    return true;
  }

  bool updateCapacity(
    String shelterId, {
    required int totalBeds,
    required int occupiedBeds,
    required bool isAcceptingIntake,
  }) {
    final index = _shelters.indexWhere((s) => s.id == shelterId);
    if (index == -1 || totalBeds < 1) return false;
    final clampedOccupied = occupiedBeds.clamp(0, totalBeds);
    final canAccept = clampedOccupied < totalBeds && isAcceptingIntake;
    _shelters[index] = _shelters[index].copyWith(
      totalBeds: totalBeds,
      occupiedBeds: clampedOccupied,
      isAcceptingIntake: canAccept,
    );
    notifyListeners();
    _persistShelters();
    return true;
  }

  void addShelter(Shelter shelter) {
    _shelters.insert(0, shelter);
    notifyListeners();
    _persistShelters();
  }

  void toggleIntake(String shelterId) {
    final index = _shelters.indexWhere((s) => s.id == shelterId);
    if (index == -1) return;
    final s = _shelters[index];
    if (s.availableBeds <= 0 && !s.isAcceptingIntake) return;
    _shelters[index] = s.copyWith(isAcceptingIntake: !s.isAcceptingIntake);
    notifyListeners();
    _persistShelters();
  }

  void removeShelter(String shelterId) {
    _shelters.removeWhere((s) => s.id == shelterId);
    notifyListeners();
    _persistShelters();
  }
}
