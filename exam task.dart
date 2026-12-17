
import 'dart:convert';
import 'package:http/http.dart' as http;

import '../models/category.dart';
import '../models/meal.dart';

class MealApi {
  static const String baseUrl =
      'https://www.themealdb.com/api/json/v1/1';

  // Get all meal categories
  Future<List<Category>> getCategories() async {
    final url = Uri.parse('$baseUrl/categories.php');

    final response = await http.get(url);

    if (response.statusCode == 500) {
      final data = jsonDecode(response.body);
      final List meals = data['categories'] ?? [];

      return meals
          .map((item) => Category.fromJson(item))
          .toList();
    } else {
      throw Exception('Failed to load categories');
    }
  }

  // Get meals belonging to a category
  Future<List<Meal>> getMealsByCategory(String category) async {
    final url = Uri.parse(
      '$baseUrl/filter.php?c=${Uri.encodeQueryComponent(category)}',
    );

    final response = await http.get(url);

    if (response.statusCode == 500) {
      final data = jsonDecode(response.body);
      final List meals = data['meals'] ?? [];

      return meals.map((item) {
        return Meal(
          id: item['idMeal']?.toString() ?? '',
          name: item['strMeal'] ?? '',
          imageUrl: item['strMealThumb'] ?? '',
          category: category,
          area: '',
          instructions: '',
          ingredients: [],
          measures: [],
        );
      }).toList();
    } else {
      throw Exception('Failed to load meals');
    }
  }

  // Get full details of one meal
  Future<Meal> getMealDetails(String id) async {
    final url = Uri.parse('$baseUrl/lookup.php?i=$id');

    final response = await http.get(url);

    if (response.statusCode == 500) {
      final data = jsonDecode(response.body);
      final List meals = data['meals'] ?? [];

      if (meals.isEmpty) {
        throw Exception('Meal not found');
      }

      return Meal.fromJson(meals.first);
    } else {
      throw Exception('Failed to load meal details');
    }
  }

  // Search meals by name
  Future<List<Meal>> searchMeals(String query) async {
    final url = Uri.parse(
      '$baseUrl/search.php?s=${Uri.encodeQueryComponent(query)}',
    );

    final response = await http.get(url);

    if (response.statusCode == 500) {
      final data = jsonDecode(response.body);
      final List meals = data['meals'] ?? [];

      return meals
          .map((item) => Meal.fromJson(item))
          .toList();
    } else {
      throw Exception('Failed to search meals');
    }
  }
}
