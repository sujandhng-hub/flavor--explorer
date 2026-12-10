
import 'package:flutter/material.dart';

import '../models/meal.dart';
import '../services/meal_api.dart';
import '../services/favorites_storage.dart';
import '../widgets/meal_card.dart';
import 'meal_detail_screen.dart';

class FavoritesScreen extends StatefulWidget {
  const FavoritesScreen({super.key});

  @override
  State<FavoritesScreen> createState() =>
      _FavoritesScreenState();
}

class _FavoritesScreenState extends State<FavoritesScreen> {
  final FavoritesStorage _storage = FavoritesStorage();
  final MealApi _mealApi = MealApi();

  late Future<List<Meal>> _favoritesFuture;

  @override
  void initState() {
    super.initState();

    _favoritesFuture = _loadFavorites();

    FavoritesStorage.favoritesChanged.addListener(
      _onFavoritesChanged,
    );
  }

  void _onFavoritesChanged() {
    if (!mounted) return;

    setState(() {
      _favoritesFuture = _loadFavorites();
    });
  }

  Future<List<Meal>> _loadFavorites() async {
    final ids = await _storage.getFavorites();

    final meals = await Future.wait(
      ids.map((id) => _mealApi.getMealDetails(id)),
    );

    return meals;
  }

  void _refreshFavorites() {
    setState(() {
      _favoritesFuture = _loadFavorites();
    });
  }

  Future<void> _removeFavorite(String id) async {
    await _storage.removeFavorite(id);
  }

  @override
  void dispose() {
    FavoritesStorage.favoritesChanged.removeListener(
      _onFavoritesChanged,
    );

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Favorites'),
      ),
      body: FutureBuilder<List<Meal>>(
        future: _favoritesFuture,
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
                  const Text('Could not load favorites.'),
                  ElevatedButton(
                    onPressed: _refreshFavorites,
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
                'You have no favorite meals yet.',
              ),
            );
          }

          return ListView.builder(
            itemCount: meals.length,
            itemBuilder: (context, index) {
              final meal = meals[index];

              return MealCard(
                meal: meal,
                isFavorite: true,
                onFavoriteTap: () {
                  _removeFavorite(meal.id);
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
