
import 'dart:convert';
import 'package:http/http.dart' as http;

import '../models/category.dart';
import '../models/meal.dart';

class MealService {
  static const String baseUrl =
      'https://www.themealdb.com/api/json/v1/1';

  // 1. Get all meal categories
  Future<List<MealCategory>> getCategories() async {
    final response = await http.get(
      Uri.parse('$baseUrl/categories.php'),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      final List categories = data['categories'] ?? [];

      return categories
          .map((json) => MealCategory.fromJson(json))
          .toList();
    } else {
      throw Exception('Failed to load categories');
    }
  }

  // 2. Get meals from a selected category
  Future<List<Meal>> getMealsByCategory(
    String category,
  ) async {
    final uri = Uri.parse('$baseUrl/filter.php').replace(
      queryParameters: {'c': category},
    );

    final response = await http.get(uri);

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      final List meals = data['meals'] ?? [];

      return meals
          .map((json) => Meal.fromJson(json))
          .toList();
    } else {
      throw Exception('Failed to load meals');
    }
  }

  // 3. Search meals within a selected category
  Future<List<Meal>> searchMeals(
    String query,
    String category,
  ) async {
    if (query.trim().isEmpty) {
      return getMealsByCategory(category);
    }

    final uri = Uri.parse('$baseUrl/search.php').replace(
      queryParameters: {'s': query.trim()},
    );

    final response = await http.get(uri);

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      final List meals = data['meals'] ?? [];

      return meals
          .map((json) => Meal.fromJson(json))
          .where(
            (meal) =>
                meal.category?.toLowerCase() ==
                category.toLowerCase(),
          )
          .toList();
    } else {
      throw Exception('Failed to search meals');
    }
  }

  // 4. Get full recipe details using meal ID
  Future<Meal?> getMealDetails(String id) async {
    final uri = Uri.parse('$baseUrl/lookup.php').replace(
      queryParameters: {'i': id},
    );

    final response = await http.get(uri);

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      final List meals = data['meals'] ?? [];

      if (meals.isEmpty) {
        return null;
      }

      return Meal.fromJson(meals.first);
    } else {
      throw Exception('Failed to load recipe details');
    }
  }

  // 5. Get a random recipe
  Future<Meal> getRandomMeal() async {
    final response = await http.get(
      Uri.parse('$baseUrl/random.php'),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      final List meals = data['meals'] ?? [];

      if (meals.isEmpty) {
        throw Exception('No random recipe found');
      }

      return Meal.fromJson(meals.first);
    } else {
      throw Exception('Failed to load random recipe');
    }
  }
}
