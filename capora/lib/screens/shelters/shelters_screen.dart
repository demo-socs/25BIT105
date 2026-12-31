import 'package:flutter/material.dart';
import '../../models/shelter.dart';
import '../../services/shelter_service.dart';
import 'shelter_detail_screen.dart';

enum AvailabilityFilter { all, available, full }

class SheltersScreen extends StatefulWidget {
  const SheltersScreen({super.key});

  @override
  State<SheltersScreen> createState() => _SheltersScreenState();
}

class _SheltersScreenState extends State<SheltersScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _query = '';
  String _selectedType = 'All';
  String _selectedLocation = 'All Locations';
  AvailabilityFilter _availability = AvailabilityFilter.all;
  final Set<String> _selectedFacilities = {};

  static const List<String> _types = [
    'All',
    'Emergency',
    'Family',
    'Medical',
    'Youth',
  ];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<String> get _locations {
    final cities =
        ShelterService.sampleShelters.map((s) => s.city).toSet().toList()..sort();
    return ['All Locations', ...cities];
  }

  List<String> get _allFacilities {
    final facilities = <String>{};
    for (final s in ShelterService.sampleShelters) {
      facilities.addAll(s.amenities);
    }
    return facilities.toList()..sort();
  }

  void _resetFilters() {
    _searchController.clear();
    setState(() {
      _query = '';
      _selectedType = 'All';
      _selectedLocation = 'All Locations';
      _availability = AvailabilityFilter.all;
      _selectedFacilities.clear();
    });
  }

  Future<void> _showFacilityFilterSheet() async {
    final allFacilities = _allFacilities;
    final tempSelected = Set<String>.from(_selectedFacilities);
    var tempAvailability = _availability;

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (sheetCtx) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Availability & Facilities',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      TextButton(
                        onPressed: () {
                          setModalState(() {
                            tempAvailability = AvailabilityFilter.all;
                            tempSelected.clear();
                          });
                        },
                        child: const Text('Clear'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Availability',
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                  const SizedBox(height: 8),
                  SegmentedButton<AvailabilityFilter>(
                    segments: const [
                      ButtonSegment(
                        value: AvailabilityFilter.all,
                        label: Text('All'),
                      ),
                      ButtonSegment(
                        value: AvailabilityFilter.available,
                        label: Text('Available'),
                      ),
                      ButtonSegment(
                        value: AvailabilityFilter.full,
                        label: Text('Full'),
                      ),
                    ],
                    selected: {tempAvailability},
                    onSelectionChanged: (sel) {
                      setModalState(() => tempAvailability = sel.first);
                    },
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Required Facilities',
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: allFacilities.map((facility) {
                      final selected = tempSelected.contains(facility);
                      return FilterChip(
                        label: Text(facility),
                        selected: selected,
                        onSelected: (val) {
                          setModalState(() {
                            if (val) {
                              tempSelected.add(facility);
                            } else {
                              tempSelected.remove(facility);
                            }
                          });
                        },
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 20),
                  FilledButton(
                    onPressed: () {
                      setState(() {
                        _availability = tempAvailability;
                        _selectedFacilities
                          ..clear()
                          ..addAll(tempSelected);
                      });
                      Navigator.of(sheetCtx).pop();
                    },
                    child: const Text('Apply Filters'),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: ShelterService.instance,
      builder: (context, _) {
        final scheme = Theme.of(context).colorScheme;
        final allShelters = ShelterService.instance.shelters;
    final q = _query.toLowerCase();

    final shelters = allShelters.where((s) {
      final matchesQuery = q.isEmpty ||
          s.name.toLowerCase().contains(q) ||
          s.city.toLowerCase().contains(q) ||
          s.address.toLowerCase().contains(q);
      final matchesLocation =
          _selectedLocation == 'All Locations' || s.city == _selectedLocation;
      final matchesType = _selectedType == 'All' || s.type == _selectedType;
      final matchesAvailability = switch (_availability) {
        AvailabilityFilter.all => true,
        AvailabilityFilter.available =>
          s.isAcceptingIntake && s.availableBeds > 0,
        AvailabilityFilter.full => !s.isAcceptingIntake || s.availableBeds == 0,
      };
      final matchesFacilities = _selectedFacilities.every(
        (f) => s.amenities.contains(f),
      );
      return matchesQuery &&
          matchesLocation &&
          matchesType &&
          matchesAvailability &&
          matchesFacilities;
    }).toList();

    final activeFilterCount = _selectedFacilities.length +
        (_availability != AvailabilityFilter.all ? 1 : 0);

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _searchController,
                  decoration: InputDecoration(
                    hintText: 'Search by shelter name or location...',
                    prefixIcon: const Icon(Icons.search_rounded),
                    suffixIcon: _query.isNotEmpty
                        ? IconButton(
                            tooltip: 'Clear search',
                            icon: const Icon(Icons.close_rounded),
                            onPressed: () {
                              _searchController.clear();
                              setState(() => _query = '');
                            },
                          )
                        : null,
                  ),
                  onChanged: (value) => setState(() => _query = value.trim()),
                ),
              ),
              const SizedBox(width: 8),
              Badge(
                isLabelVisible: activeFilterCount > 0,
                label: Text('$activeFilterCount'),
                child: IconButton.filledTonal(
                  tooltip: 'Filter availability & facilities',
                  onPressed: _showFacilityFilterSheet,
                  icon: const Icon(Icons.tune_rounded),
                ),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            children: [
              const Icon(Icons.location_on_outlined, size: 18),
              const SizedBox(width: 6),
              Expanded(
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    isExpanded: true,
                    value: _selectedLocation,
                    items: _locations
                        .map(
                          (loc) => DropdownMenuItem(
                            value: loc,
                            child: Text(loc),
                          ),
                        )
                        .toList(),
                    onChanged: (value) {
                      if (value != null) {
                        setState(() => _selectedLocation = value);
                      }
                    },
                  ),
                ),
              ),
              Text(
                '${shelters.length} of ${allShelters.length}',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
              ),
            ],
          ),
        ),
        SizedBox(
          height: 48,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            itemCount: _types.length,
            separatorBuilder: (_, _) => const SizedBox(width: 8),
            itemBuilder: (context, index) {
              final type = _types[index];
              return FilterChip(
                label: Text(type),
                selected: _selectedType == type,
                onSelected: (_) => setState(() => _selectedType = type),
              );
            },
          ),
        ),
        Expanded(
          child: shelters.isEmpty
              ? Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text('No matching shelters found.'),
                      const SizedBox(height: 8),
                      TextButton(
                        onPressed: _resetFilters,
                        child: const Text('Reset filters'),
                      ),
                    ],
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
                  itemCount: shelters.length,
                  itemBuilder: (context, index) {
                    final shelter = shelters[index];
                    return _ShelterCard(
                      shelter: shelter,
                      scheme: scheme,
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) =>
                                ShelterDetailScreen(shelter: shelter),
                          ),
                        );
                      },
                    );
                  },
                ),
        ),
      ],
    );
      },
    );
  }
}

class _ShelterCard extends StatelessWidget {
  final Shelter shelter;
  final ColorScheme scheme;
  final VoidCallback onTap;

  const _ShelterCard({
    required this.shelter,
    required this.scheme,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      shelter.name,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: shelter.isAcceptingIntake
                          ? Colors.teal.withAlpha(28)
                          : scheme.errorContainer,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      shelter.isAcceptingIntake
                          ? '${shelter.availableBeds} open'
                          : 'Full',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: shelter.isAcceptingIntake
                            ? Colors.teal
                            : scheme.onErrorContainer,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                '${shelter.type} • ${shelter.address}, ${shelter.city}',
                style: TextStyle(color: scheme.onSurfaceVariant),
              ),
              const SizedBox(height: 10),
              Text(
                'Capacity: ${shelter.totalBeds} • Occupied: ${shelter.occupiedBeds} • Available: ${shelter.availableBeds}',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
              ),
              const SizedBox(height: 6),
              ClipRRect(
                borderRadius: BorderRadius.circular(6),
                child: LinearProgressIndicator(
                  value: shelter.occupancyRate,
                  minHeight: 6,
                ),
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    shelter.hours,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  Text(
                    'View details →',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: scheme.primary,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
