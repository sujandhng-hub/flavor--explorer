
import 'package:flutter/material.dart';

import '../models/meal.dart';
import '../services/meal_api.dart';
import '../services/favorites_storage.dart';
import '../widgets/meal_card.dart';
import 'meal_detail_screen.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final MealApi _mealApi = MealApi();
  final FavoritesStorage _storage = FavoritesStorage();

  final TextEditingController _controller =
      TextEditingController();

  List<Meal> _meals = [];
  Set<String> _favoriteIds = {};

  bool _isLoading = false;
  bool _hasSearched = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadFavoriteIds();
  }

  Future<void> _loadFavoriteIds() async {
    final ids = await _storage.getFavorites();

    if (!mounted) return;

    setState(() {
      _favoriteIds = ids.toSet();
    });
  }

  Future<void> _toggleFavorite(String mealId) async {
    if (_favoriteIds.contains(mealId)) {
      await _storage.removeFavorite(mealId);
    } else {
      await _storage.addFavorite(mealId);
    }

    await _loadFavoriteIds();
  }

  Future<void> _searchMeals() async {
    final query = _controller.text.trim();

    if (query.isEmpty) {
      setState(() {
        _meals = [];
        _hasSearched = false;
        _error = null;
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _hasSearched = true;
      _error = null;
    });

    try {
      final results = await _mealApi.searchMeals(query);

      if (!mounted) return;

      setState(() {
        _meals = results;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _error = 'Could not search meals. Please try again.';
        _isLoading = false;
      });
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Search Recipes'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              controller: _controller,
              decoration: InputDecoration(
                hintText: 'Enter a meal name...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: IconButton(
                  icon: const Icon(Icons.clear),
                  onPressed: () {
                    _controller.clear();
                    setState(() {
                      _meals = [];
                      _hasSearched = false;
                      _error = null;
                    });
                  },
                ),
                border: const OutlineInputBorder(),
              ),
              onSubmitted: (_) => _searchMeals(),
            ),
          ),
          ElevatedButton(
            onPressed: _isLoading ? null : _searchMeals,
            child: const Text('Search'),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: _isLoading
                ? const Center(
                    child: CircularProgressIndicator(),
                  )
                : _error != null
                    ? Center(child: Text(_error!))
                    : !_hasSearched
                        ? const Center(
                            child: Text('Search for a recipe!'),
                          )
                        : _meals.isEmpty
                            ? const Center(
                                child: Text('No meals found.'),
                              )
                            : ListView.builder(
                                itemCount: _meals.length,
                                itemBuilder: (context, index) {
                                  final meal = _meals[index];

                                  return MealCard(
                                    meal: meal,
                                    isFavorite: _favoriteIds
                                        .contains(meal.id),
                                    onFavoriteTap: () {
                                      _toggleFavorite(meal.id);
                                    },
                                    onTap: () {
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (context) {
                                            return MealDetailScreen(
                                              mealId: meal.id,
                                            );
                                          },
                                        ),
                                      );
                                    },
                                  );
                                },
                              ),
          ),
        ],
      ),
    );
  }
}
