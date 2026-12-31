class Shelter {
  final String id;
  final String name;
  final String type;
  final String address;
  final String city;
  final String phone;
  final String email;
  final String hours;
  final String coordinator;
  final int totalBeds;
  final int occupiedBeds;
  final bool isAcceptingIntake;
  final List<String> amenities;

  const Shelter({
    required this.id,
    required this.name,
    required this.type,
    required this.address,
    required this.city,
    required this.phone,
    required this.email,
    required this.hours,
    required this.coordinator,
    required this.totalBeds,
    required this.occupiedBeds,
    required this.isAcceptingIntake,
    required this.amenities,
  });

  int get availableBeds => (totalBeds - occupiedBeds).clamp(0, totalBeds);
  double get occupancyRate => totalBeds == 0 ? 0.0 : occupiedBeds / totalBeds;
}
