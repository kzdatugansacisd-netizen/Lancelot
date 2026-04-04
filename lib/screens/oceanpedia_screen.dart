import 'package:flutter/material.dart';
import '../models/marine_creature.dart';
import 'creature_detail_screen.dart';

class OceanpediaScreen extends StatefulWidget {
  const OceanpediaScreen({super.key});

  @override
  State<OceanpediaScreen> createState() => _OceanpediaScreenState();
}

class _OceanpediaScreenState extends State<OceanpediaScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final TextEditingController _searchController = TextEditingController();
  List<MarineCreature> _allCreatures = [];
  List<MarineCreature> _filteredCreatures = [];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
    _loadCreatures();
    _searchController.addListener(_filterCreatures);
  }

  @override
  void dispose() {
    _tabController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _loadCreatures() {
    _allCreatures = _getSampleCreatures();
    _filteredCreatures = List.from(_allCreatures);
  }

  void _filterCreatures() {
    final query = _searchController.text.toLowerCase();
    setState(() {
      if (query.isEmpty) {
        _filteredCreatures = List.from(_allCreatures);
      } else {
        _filteredCreatures = _allCreatures.where((creature) {
          return creature.name.toLowerCase().contains(query) ||
              creature.scientificName.toLowerCase().contains(query) ||
              creature.description.toLowerCase().contains(query);
        }).toList();
      }
    });
  }

  List<MarineCreature> _getCreaturesByType(CreatureType type) {
    return _filteredCreatures.where((c) => c.type == type).toList();
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 4,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Oceanpedia'),
          backgroundColor: Colors.blue.shade700,
          foregroundColor: Colors.white,
          bottom: TabBar(
            controller: _tabController,
            isScrollable: true,
            indicatorColor: Colors.white,
            labelColor: Colors.white,
            unselectedLabelColor: Colors.white70,
            tabs: const [
              Tab(icon: Icon(Icons.list), text: 'All'),
              Tab(icon: Icon(Icons.pets), text: 'Fish'),
              Tab(icon: Icon(Icons.grain), text: 'Corals'),
              Tab(icon: Icon(Icons.nights_stay), text: 'Deep Sea'),
            ],
          ),
        ),
        body: Column(
          children: [
            // Header Section
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [Colors.blue.shade500, Colors.blue.shade700, Colors.blue.shade900],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              child: Column(
                children: [
                  // Stats Row
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        _buildStatChip(
                          Icons.pets,
                          '${_allCreatures.length}',
                          'Creatures',
                          Colors.orange,
                        ),
                        const SizedBox(width: 8),
                        _buildStatChip(
                          Icons.warning,
                          '${_allCreatures.where((c) => c.conservationStatus == ConservationStatus.endangered || c.conservationStatus == ConservationStatus.criticallyEndangered).length}',
                          'Endangered',
                          Colors.red,
                        ),
                        const SizedBox(width: 8),
                        _buildStatChip(
                          Icons.category,
                          '3',
                          'Categories',
                          Colors.green,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  // Search Bar
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.1),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: TextField(
                      controller: _searchController,
                      decoration: InputDecoration(
                        hintText: 'Search marine creatures...',
                        hintStyle: TextStyle(color: Colors.grey.shade400),
                        prefixIcon: Icon(Icons.search, color: Colors.blue.shade600),
                        border: InputBorder.none,
                        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                        suffixIcon: _searchController.text.isNotEmpty
                            ? IconButton(
                                icon: Icon(Icons.clear, color: Colors.grey.shade400),
                                onPressed: () => _searchController.clear(),
                              )
                            : null,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Tab Content
            Expanded(
              child: TabBarView(
                controller: _tabController,
                children: [
                  _buildCreatureList(_filteredCreatures),
                  _buildCreatureList(_getCreaturesByType(CreatureType.fish)),
                  _buildCreatureList(_getCreaturesByType(CreatureType.coral)),
                  _buildCreatureList(_getCreaturesByType(CreatureType.deepSea)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatChip(IconData icon, String value, String label, Color color) {
    return Container(
      width: 100,
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.15),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white.withOpacity(0.2)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, color: color, size: 16),
              const SizedBox(width: 4),
              Flexible(
                child: Text(
                  value,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              color: Colors.white.withOpacity(0.8),
              fontSize: 11,
            ),
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  Widget _buildCreatureList(List<MarineCreature> creatures) {
    if (creatures.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.search_off, size: 64, color: Colors.grey.shade300),
            const SizedBox(height: 16),
            Text(
              'No creatures found',
              style: TextStyle(fontSize: 18, color: Colors.grey.shade500),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: creatures.length,
      itemBuilder: (context, index) {
        return _buildCreatureCard(creatures[index]);
      },
    );
  }

  Widget _buildCreatureCard(MarineCreature creature) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: InkWell(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => CreatureDetailScreen(creature: creature),
            ),
          );
        },
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Conservation status indicator
                Container(
                  width: 6,
                  decoration: BoxDecoration(
                    color: creature.conservationStatusColor,
                    borderRadius: BorderRadius.circular(3),
                  ),
                ),
                const SizedBox(width: 12),

                // Icon
                Container(
                  width: 60,
                  height: 60,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [Colors.blue.shade100, Colors.cyan.shade100],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    creature.typeIcon,
                    size: 32,
                    color: Colors.blue.shade700,
                  ),
                ),
                const SizedBox(width: 12),

                // Info
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        creature.name,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        creature.scientificName,
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey.shade600,
                          fontStyle: FontStyle.italic,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 4,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                            decoration: BoxDecoration(
                              color: creature.conservationStatusColor.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(
                                color: creature.conservationStatusColor.withOpacity(0.3),
                              ),
                            ),
                            child: Text(
                              creature.conservationStatusText,
                              style: TextStyle(
                                fontSize: 10,
                                color: creature.conservationStatusColor,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                            decoration: BoxDecoration(
                              color: Colors.blue.shade50,
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: Colors.blue.shade200),
                            ),
                            child: Text(
                              creature.typeText,
                              style: TextStyle(
                                fontSize: 10,
                                color: Colors.blue.shade700,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                // Arrow
                const SizedBox(width: 8),
                Icon(Icons.chevron_right, color: Colors.grey.shade400),
              ],
            ),
          ),
        ),
      ),
    );
  }

  List<MarineCreature> _getSampleCreatures() {
    return [
      MarineCreature(
        id: '1',
        name: 'Clownfish',
        scientificName: 'Amphiprioninae',
        type: CreatureType.fish,
        description: 'Clownfish are colorful marine fish that form symbiotic relationships with sea anemones. They are native to warmer waters of the Indian and Pacific oceans.',
        uniqueTraits: [
          'Forms symbiotic relationship with sea anemones',
          'Can change sex during their lifetime',
          'Has a protective mucus layer that prevents stings',
          'Lives in a strict social hierarchy'
        ],
        trivia: [
          'Clownfish are all born male, with the dominant fish changing to female when needed.',
          'They can live up to 10 years in the wild.',
          'The movie "Finding Nemo" greatly increased their popularity.',
          'They communicate through popping and clicking sounds.'
        ],
        habitat: 'Coral reefs and lagoons',
        diet: 'Omnivore - algae, zooplankton, and anemone parasites',
        size: '3-4 inches (8-10 cm)',
        lifespan: '6-10 years',
        conservationStatus: ConservationStatus.leastConcern,
        imageUrl: '',
        funFacts: [
          'Clownfish are terrible swimmers and tend to stay close to their anemone home.',
          'They lay up to 1,000 eggs at a time.',
          'The male clownfish is the primary caregiver for the eggs.'
        ],
        location: 'Indo-Pacific Ocean, Red Sea, Great Barrier Reef',
        behavior: 'Territorial and social, living in small groups with a dominant breeding pair'
      ),
      MarineCreature(
        id: '2',
        name: 'Great White Shark',
        scientificName: 'Carcharodon carcharias',
        type: CreatureType.fish,
        description: 'The great white shark is a large predatory fish found in coastal waters around the world. It is known for its size and powerful predatory behavior.',
        uniqueTraits: [
          'Largest predatory fish in the ocean',
          'Can detect blood from miles away',
          'Has multiple rows of replaceable teeth',
          'Can breach completely out of the water'
        ],
        trivia: [
          'Great whites can go up to three months without eating.',
          'They have been around for over 400 million years.',
          'Their liver can make up 24% of their body weight.',
          'They can swim at speeds up to 35 mph (56 km/h).'
        ],
        habitat: 'Coastal and offshore waters',
        diet: 'Carnivore - fish, seals, sea lions, and dolphins',
        size: '15-20 feet (4.6-6.1 m)',
        lifespan: '70+ years',
        conservationStatus: ConservationStatus.vulnerable,
        imageUrl: '',
        funFacts: [
          'Great whites have about 300 teeth arranged in up to 7 rows.',
          'They can detect one drop of blood in 25 gallons of water.',
          'They are responsible for most unprovoked shark attacks on humans.'
        ],
        location: 'Coastal waters of all major oceans',
        behavior: 'Solitary hunter, migratory patterns following food sources'
      ),
      MarineCreature(
        id: '3',
        name: 'Brain Coral',
        scientificName: 'Faviidae family',
        type: CreatureType.coral,
        description: 'Brain coral is a type of stony coral named for its resemblance to a human brain. These corals are essential reef builders and provide habitat for many marine species.',
        uniqueTraits: [
          'Grows in a brain-like pattern',
          'Can live for hundreds of years',
          'Forms massive colonies',
          'Provides shelter for many fish species'
        ],
        trivia: [
          'Some brain corals can live over 900 years.',
          'They are nocturnal, extending tentacles at night to feed.',
          'Brain corals can grow up to 6 feet tall.',
          'They get their color from algae living in their tissues.'
        ],
        habitat: 'Shallow tropical and subtropical waters',
        diet: 'Carnivore - zooplankton, small fish',
        size: 'Up to 6 feet (1.8 m) in diameter',
        lifespan: '200-900 years',
        conservationStatus: ConservationStatus.vulnerable,
        imageUrl: '',
        funFacts: [
          'Brain corals have a symbiotic relationship with zooxanthellae algae.',
          'They can reproduce both sexually and asexually.',
          'Their growth rate is only about 0.3-2 cm per year.'
        ],
        location: 'Caribbean Sea, Atlantic Ocean, Indo-Pacific',
        behavior: 'Sessile (stationary), extends feeding tentacles at night'
      ),
      MarineCreature(
        id: '4',
        name: 'Anglerfish',
        scientificName: 'Lophiiformes',
        type: CreatureType.deepSea,
        description: 'Anglerfish are deep-sea predators known for their distinctive method of predation using a bioluminescent lure to attract prey in the dark depths.',
        uniqueTraits: [
          'Bioluminescent lure on head',
          'Enormous mouth with hinged jaws',
          'Can swallow prey larger than itself',
          'Extreme sexual dimorphism'
        ],
        trivia: [
          'Male anglerfish are tiny and fuse with females to reproduce.',
          'Their lure can glow in the complete darkness of the deep sea.',
          'Some species can live at depths of 3,000 feet (900 m).',
          'They have been around for over 100 million years.'
        ],
        habitat: 'Deep ocean waters, below 1,000 feet',
        diet: 'Carnivore - fish, crustaceans, anything they can swallow',
        size: '8 inches to 3 feet (20 cm to 1 m) depending on species',
        lifespan: '20-30 years',
        conservationStatus: ConservationStatus.dataDeficient,
        imageUrl: '',
        funFacts: [
          'The male anglerfish is called a "sexual parasite" when fused to female.',
          'Their stomachs can expand to accommodate prey twice their size.',
          'They have no swim bladder, allowing them to maintain depth.'
        ],
        location: 'Worldwide in deep ocean waters',
        behavior: 'Ambush predator, uses bioluminescent lure to attract prey'
      ),
      MarineCreature(
        id: '5',
        name: 'Sea Turtle',
        scientificName: 'Cheloniidae',
        type: CreatureType.fish,
        description: 'Sea turtles are ancient marine reptiles that have existed for over 100 million years. They are known for their long-distance migrations and nesting behavior.',
        uniqueTraits: [
          'Can hold breath for hours',
          'Migrate thousands of miles',
          'Return to birth beach to nest',
          'Live in all oceans except the Arctic'
        ],
        trivia: [
          'Sea turtles can live over 80 years.',
          'Temperature determines the sex of hatchlings.',
          'They can navigate using Earth\'s magnetic field.',
          'Some species can travel 10,000 miles annually.'
        ],
        habitat: 'Tropical and subtropical marine waters',
        diet: 'Varies by species - jellyfish, seaweed, crabs',
        size: '2-6 feet (60-180 cm)',
        lifespan: '50-80 years',
        conservationStatus: ConservationStatus.endangered,
        imageUrl: '',
        funFacts: [
          'Sea turtles cry salty tears to remove excess salt.',
          'They cannot retract their heads into their shells.',
          'Baby turtles are called "hatchlings".'
        ],
        location: 'All tropical and subtropical oceans',
        behavior: 'Solitary except during migration and nesting'
      ),
      MarineCreature(
        id: '6',
        name: 'Vampire Squid',
        scientificName: 'Vampyroteuthis infernalis',
        type: CreatureType.deepSea,
        description: 'Despite its name, the vampire squid is not a true squid and feeds on marine snow rather than blood. It lives in the deep ocean where little to no light penetrates.',
        uniqueTraits: [
          'Bioluminescent photophores',
          'Can invert its mantle over body like a cloak',
          'Filament-like arms instead of tentacles',
          'Produces bioluminescent mucus'
        ],
        trivia: [
          'Its scientific name means "vampire squid from hell".',
          'It\'s the only living member of its order.',
          'Can survive in oxygen minimum zones.',
          'Lives at depths where oxygen levels are too low for most animals.'
        ],
        habitat: 'Deep ocean, 2,000-3,000 feet depth',
        diet: 'Detritivore - marine snow, dead organisms',
        size: '6 inches (15 cm)',
        lifespan: 'Unknown, estimated 8-10 years',
        conservationStatus: ConservationStatus.leastConcern,
        imageUrl: '',
        funFacts: [
          'When threatened, it displays a "fireworks" display of bioluminescence.',
          'It has the largest eyes relative to body size of any animal.',
          'Instead of ink, it ejects bioluminescent mucus.'
        ],
        location: 'Tropical and subtropical deep waters worldwide',
        behavior: 'Slow-moving, uses bioluminescence for camouflage and communication'
      ),
      MarineCreature(
        id: '7',
        name: 'Staghorn Coral',
        scientificName: 'Acropora cervicornis',
        type: CreatureType.coral,
        description: 'Staghorn coral is a fast-growing branching coral that resembles antlers. It is one of the most important reef-building corals in the Caribbean.',
        uniqueTraits: [
          'Fastest growing coral species',
          'Branching structure provides habitat',
          'Fragments easily and reattaches',
          'Sensitive to water temperature changes'
        ],
        trivia: [
          'Can grow up to 8 inches (20 cm) per year.',
          'Has been declining by 95% since 1980.',
          'Reproduces through both spawning and fragmentation.',
          'Provides critical habitat for over 25% of marine species.'
        ],
        habitat: 'Shallow reef environments, 15-60 feet deep',
        diet: 'Photosynthesis from zooxanthellae algae',
        size: 'Up to 6 feet (1.8 m) tall',
        lifespan: 'Hundreds of years (colonial)',
        conservationStatus: ConservationStatus.criticallyEndangered,
        imageUrl: '',
        funFacts: [
          'Staghorn coral was one of the first species listed under the Endangered Species Act.',
          'It can reproduce asexually through fragmentation.',
          'Its branches are fragile and easily broken by storms.'
        ],
        location: 'Caribbean Sea, Florida Keys, Bahamas',
        behavior: 'Sessile, extends polyps to feed at night'
      ),
      MarineCreature(
        id: '8',
        name: 'Giant Squid',
        scientificName: 'Architeuthis dux',
        type: CreatureType.deepSea,
        description: 'The giant squid is one of the largest living organisms and the largest mollusk. These mysterious creatures live in the deep ocean and are rarely seen by humans.',
        uniqueTraits: [
          'Largest invertebrate on Earth',
          'Largest eyes in the animal kingdom',
          'Arms lined with suckers and hooks',
          'Can change color rapidly'
        ],
        trivia: [
          'Eyes can be up to 11 inches (27 cm) in diameter.',
          'Can grow up to 43 feet (13 m) long.',
          'Have been found in all world oceans.',
          'First live footage was captured in 2004.'
        ],
        habitat: 'Deep ocean waters, 1,000-3,000 feet deep',
        diet: 'Carnivore - deep-sea fish, other squid',
        size: 'Up to 43 feet (13 m)',
        lifespan: 'Unknown, estimated 5 years',
        conservationStatus: ConservationStatus.leastConcern,
        imageUrl: '',
        funFacts: [
          'Giant squid have three hearts and blue blood.',
          'Their tentacles can regenerate if lost.',
          'They squirt ink to escape predators.'
        ],
        location: 'All major oceans, most common in North Atlantic',
        behavior: 'Solitary predator, rises to surface at night to feed'
      ),
    ];
  }
}
