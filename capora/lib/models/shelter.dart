class Shelter {
  final String id;
  final String name;
  final String type;
  final String description;
  final String eligibility;
  final String checkInPolicy;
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
  final Map<String, int> unitBreakdown;

  const Shelter({
    required this.id,
    required this.name,
    required this.type,
    required this.description,
    required this.eligibility,
    required this.checkInPolicy,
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
    required this.unitBreakdown,
  });

  int get availableBeds => (totalBeds - occupiedBeds).clamp(0, totalBeds);
  double get occupancyRate => totalBeds == 0 ? 0.0 : occupiedBeds / totalBeds;
  int get occupancyPercent => (occupancyRate * 100).round();

  Shelter copyWith({
    int? totalBeds,
    int? occupiedBeds,
    bool? isAcceptingIntake,
  }) {
    final nextTotal = (totalBeds ?? this.totalBeds).clamp(1, 10000);
    final nextOccupied =
        (occupiedBeds ?? this.occupiedBeds).clamp(0, nextTotal);
    return Shelter(
      id: id,
      name: name,
      type: type,
      description: description,
      eligibility: eligibility,
      checkInPolicy: checkInPolicy,
      address: address,
      city: city,
      phone: phone,
      email: email,
      hours: hours,
      coordinator: coordinator,
      totalBeds: nextTotal,
      occupiedBeds: nextOccupied,
      isAcceptingIntake: isAcceptingIntake ?? (nextOccupied < nextTotal),
      amenities: amenities,
      unitBreakdown: unitBreakdown,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'type': type,
        'description': description,
        'eligibility': eligibility,
        'checkInPolicy': checkInPolicy,
        'address': address,
        'city': city,
        'phone': phone,
        'email': email,
        'hours': hours,
        'coordinator': coordinator,
        'totalBeds': totalBeds,
        'occupiedBeds': occupiedBeds,
        'isAcceptingIntake': isAcceptingIntake,
        'amenities': amenities,
        'unitBreakdown': unitBreakdown,
      };

  factory Shelter.fromJson(Map<String, dynamic> json) {
    final rawBreakdown = json['unitBreakdown'] as Map<String, dynamic>? ?? {};
    return Shelter(
      id: json['id'] as String,
      name: json['name'] as String,
      type: json['type'] as String,
      description: json['description'] as String,
      eligibility: json['eligibility'] as String,
      checkInPolicy: json['checkInPolicy'] as String,
      address: json['address'] as String,
      city: json['city'] as String,
      phone: json['phone'] as String,
      email: json['email'] as String,
      hours: json['hours'] as String,
      coordinator: json['coordinator'] as String,
      totalBeds: json['totalBeds'] as int,
      occupiedBeds: json['occupiedBeds'] as int,
      isAcceptingIntake: json['isAcceptingIntake'] as bool,
      amenities: List<String>.from(json['amenities'] as List? ?? const []),
      unitBreakdown: rawBreakdown.map((k, v) => MapEntry(k, (v as num).toInt())),
    );
  }
}
