import 'package:flutter/material.dart';
import '../../utils/constants.dart';
import '../../models/plant_model.dart';
import 'plant_details_page.dart';
import '../../services/care_schedule_service.dart';
import '../../services/favorites_service.dart';
import '../../services/statistics_service.dart';

class PlantLibraryPage extends StatefulWidget {
  const PlantLibraryPage({super.key});

  @override
  State<PlantLibraryPage> createState() => _PlantLibraryPageState();
}

class _PlantLibraryPageState extends State<PlantLibraryPage> {
  final TextEditingController _searchController = TextEditingController();
  String _selectedCategory = 'Tous';
  List<PlantModel> _filteredPlants = [];
  final CareScheduleService _careScheduleService = CareScheduleService();
  final FavoritesService _favoritesService = FavoritesService();

  @override
  void initState() {
    super.initState();
    _loadPlants();
    _favoritesService.addListener(_onFavoritesChanged);
  }

  Future<void> _loadPlants() async {
    final userPlants = await StatisticsService().getPlantList();
    if (mounted) {
      setState(() {
        _filteredPlants = PlantDatabase.getCombinedPlants(userPlants);
      });
    }
  }

  void _onFavoritesChanged() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _favoritesService.removeListener(_onFavoritesChanged);
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _filterPlants(String query) async {
    final userPlants = await StatisticsService().getPlantList();
    final allPlants = PlantDatabase.getCombinedPlants(userPlants);
    
    if (!mounted) return;

    setState(() {
      if (query.isEmpty && _selectedCategory == 'Tous') {
        _filteredPlants = allPlants;
      } else if (_selectedCategory == 'Mes Plantes') {
        // Pour "Mes Plantes", on affiche celles qui sont dans la liste userPlants
        // même si elles ont une autre catégorie dans la base de données (ex: Poivron -> Légumes)
        _filteredPlants = allPlants.where((plant) {
          final matchesSearch = query.isEmpty ||
              plant.name.toLowerCase().contains(query.toLowerCase()) ||
              plant.scientificName.toLowerCase().contains(query.toLowerCase());
          
          final isUserPlant = userPlants.any((pName) => pName.toLowerCase() == plant.name.toLowerCase()) || 
                              plant.category == 'Mes Plantes';
                              
          return matchesSearch && isUserPlant;
        }).toList();
      } else {
        _filteredPlants = allPlants.where((plant) {
          final matchesSearch = query.isEmpty ||
              plant.name.toLowerCase().contains(query.toLowerCase()) ||
              plant.scientificName.toLowerCase().contains(query.toLowerCase());
          final matchesCategory = _selectedCategory == 'Tous' ||
              plant.category == _selectedCategory;
          return matchesSearch && matchesCategory;
        }).toList();
      }
    });
  }

  void _selectCategory(String category) {
    setState(() {
      _selectedCategory = category;
      _filterPlants(_searchController.text);
    });
  }

  Future<void> _addToCareSchedule(PlantModel plant) async {
    await _careScheduleService.generateDefaultReminders(
      plantId: plant.name,
      plantName: plant.name,
      imagePath: null,
    );
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${plant.name} ajouté au planning de soins'),
          backgroundColor: AppColors.primary,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          // En-tête personnalisé
          Container(
            decoration: const BoxDecoration(
              color: AppColors.primary,
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(30),
                bottomRight: Radius.circular(30),
              ),
            ),
            child: SafeArea(
              bottom: false,
              child: Padding(
                padding: const EdgeInsets.all(20.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Bibliothèque Plantes',
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.close,
                              color: Colors.white, size: 28),
                          onPressed: () => Navigator.pop(context),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),

          // Contenu
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 24),

                  // Barre de recherche
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Bibliothèque',
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            color: AppColors.textDark,
                          ),
                        ),
                        const SizedBox(height: 16),
                        TextField(
                          controller: _searchController,
                          onChanged: _filterPlants,
                          decoration: InputDecoration(
                            hintText: 'Rechercher une plante...',
                            prefixIcon: const Icon(Icons.search,
                                color: AppColors.textLight),
                            filled: true,
                            fillColor: Colors.white,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide.none,
                            ),
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 14,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 32),

                  // Catégories
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Catégories',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: AppColors.textDark,
                          ),
                        ),
                        const SizedBox(height: 16),
                        GridView.count(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          crossAxisCount: 2,
                          mainAxisSpacing: 16,
                          crossAxisSpacing: 16,
                          childAspectRatio: 1.3,
                          children: [
                            _buildCategoryCard('Légumes', '🍅', Colors.red),
                            _buildCategoryCard('Fleurs', '🌸', Colors.pink),
                            _buildCategoryCard('Arbres', '🌳', Colors.green),
                            _buildCategoryCard('Herbes', '🌿', Colors.lightGreen),
                            _buildCategoryCard('Mes Plantes', '📸', Colors.blueGrey),
                          ],
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 32),

                  // Populaires
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _selectedCategory == 'Tous'
                              ? 'Populaires'
                              : _selectedCategory,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: AppColors.textDark,
                          ),
                        ),
                        const SizedBox(height: 16),
                        _filteredPlants.isEmpty
                            ? const Center(
                                child: Padding(
                                  padding: EdgeInsets.all(32.0),
                                  child: Text(
                                    'Aucune plante trouvée',
                                    style: TextStyle(
                                      color: AppColors.textLight,
                                      fontSize: 16,
                                    ),
                                  ),
                                ),
                              )
                            : GridView.builder(
                                shrinkWrap: true,
                                physics: const NeverScrollableScrollPhysics(),
                                gridDelegate:
                                    const SliverGridDelegateWithFixedCrossAxisCount(
                                  crossAxisCount: 2,
                                  mainAxisSpacing: 16,
                                  crossAxisSpacing: 16,
                                  childAspectRatio: 0.85,
                                ),
                                itemCount: _filteredPlants.length,
                                itemBuilder: (context, index) {
                                  final plant = _filteredPlants[index];
                                  return _buildPlantCard(plant);
                                },
                              ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryCard(String name, String emoji, Color color) {
    final isSelected = _selectedCategory == name;
    return InkWell(
      onTap: () => _selectCategory(name),
      borderRadius: BorderRadius.circular(16),
      child: Container(
        decoration: BoxDecoration(
          color: isSelected ? color.withOpacity(0.2) : Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: isSelected ? Border.all(color: color, width: 2) : null,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              emoji,
              style: const TextStyle(fontSize: 48),
            ),
            const SizedBox(height: 8),
            Text(
              name,
              style: TextStyle(
                fontSize: 16,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.w600,
                color: isSelected ? color : AppColors.textDark,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPlantCard(PlantModel plant) {
    return InkWell(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => PlantDetailsPage(plant: plant),
          ),
        );
      },
      onLongPress: () => _addToCareSchedule(plant),
      borderRadius: BorderRadius.circular(16),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Stack(
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Container(
                  height: 120,
                  decoration: BoxDecoration(
                    color: AppColors.primary.withOpacity(0.1),
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(16),
                      topRight: Radius.circular(16),
                    ),
                  ),
                  child: Center(
                    child: Text(
                      plant.emoji,
                      style: const TextStyle(fontSize: 64),
                    ),
                  ),
                ),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text(
                              plant.emoji,
                              style: const TextStyle(fontSize: 16),
                            ),
                            const SizedBox(width: 4),
                            Expanded(
                          child: Text(
                            plant.name,
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              color: AppColors.textDark,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      plant.scientificName,
                      style: const TextStyle(
                        fontSize: 11,
                        color: AppColors.textLight,
                        fontStyle: FontStyle.italic,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
            Positioned(
              top: 8,
              right: 8,
              child: InkWell(
                onTap: () {
                  _favoritesService.toggleFavorite(plant.id);
                },
                borderRadius: BorderRadius.circular(20),
                child: Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.8),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    _favoritesService.isFavorite(plant.id)
                        ? Icons.favorite
                        : Icons.favorite_border,
                    color: _favoritesService.isFavorite(plant.id)
                        ? Colors.red
                        : Colors.grey,
                    size: 20,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
