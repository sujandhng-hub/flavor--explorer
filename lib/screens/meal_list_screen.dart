
import 'package:flutter/material.dart';

import '../models/meal.dart';
import '../services/meal_api.dart';
import '../services/favorites_storage.dart';
import '../widgets/meal_card.dart';
import 'meal_detail_screen.dart';

class MealListScreen extends StatefulWidget {
  final String category;

  const MealListScreen({
    super.key,
    required this.category,
  });

  @override
  State<MealListScreen> createState() =>
      _MealListScreenState();
}

class _MealListScreenState extends State<MealListScreen> {
  final MealApi _mealApi = MealApi();
  final FavoritesStorage _favoritesStorage =
      FavoritesStorage();

  Set<String> _favoriteIds = {};

  late Future<List<Meal>> _mealsFuture;

  @override
  void initState() {
    super.initState();

    _mealsFuture =
        _mealApi.getMealsByCategory(widget.category);

    _loadFavoriteIds();
  }

  Future<void> _loadFavoriteIds() async {
    final ids = await _favoritesStorage.getFavorites();

    if (!mounted) return;

    setState(() {
      _favoriteIds = ids.toSet();
    });
  }

  void _retryLoading() {
    setState(() {
      _mealsFuture =
          _mealApi.getMealsByCategory(widget.category);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.category),
      ),
      body: FutureBuilder<List<Meal>>(
        future: _mealsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState ==
              ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          if (snapshot.hasError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text('Could not load meals.'),
                  const SizedBox(height: 12),
                  ElevatedButton(
                    onPressed: _retryLoading,
                    child: const Text('Retry'),
                  ),
                ],
              ),
            );
          }

          final meals = snapshot.data ?? [];

          if (meals.isEmpty) {
            return const Center(
              child: Text(
                'No meals found in this category.',
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(8),
            itemCount: meals.length,
            itemBuilder: (context, index) {
              final meal = meals[index];

              return MealCard(
                meal: meal,
                isFavorite:
                    _favoriteIds.contains(meal.id),
                onFavoriteTap: () async {
                  if (_favoriteIds.contains(meal.id)) {
                    await _favoritesStorage
                        .removeFavorite(meal.id);
                  } else {
                    await _favoritesStorage
                        .addFavorite(meal.id);
                  }

                  await _loadFavoriteIds();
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
          );
        },
      ),
    );
  }
}
