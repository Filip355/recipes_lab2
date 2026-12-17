
import 'dart:async';
import 'package:flutter/material.dart';

import '../models/meal.dart';
import '../services/meal_service.dart';
import '../widgets/meal_card.dart';
import 'recipe_detail_screen.dart';

class MealsScreen extends StatefulWidget {
  final String categoryName;

  const MealsScreen({
    super.key,
    required this.categoryName,
  });

  @override
  State<MealsScreen> createState() => _MealsScreenState();
}

class _MealsScreenState extends State<MealsScreen> {
  final MealService _mealService = MealService();
  final TextEditingController _searchController =
      TextEditingController();

  late Future<List<Meal>> _mealsFuture;
  Timer? _debounce;

  @override
  void initState() {
    super.initState();

    _mealsFuture = _mealService.getMealsByCategory(
      widget.categoryName,
    );
  }

  // Get meals using the current search query
  Future<List<Meal>> _fetchMeals(String query) {
    if (query.trim().isEmpty) {
      return _mealService.getMealsByCategory(
        widget.categoryName,
      );
    }

    return _mealService.searchMeals(
      query.trim(),
      widget.categoryName,
    );
  }

  // Search meals within the selected category
  void _searchMeals(String query) {
    _debounce?.cancel();

    setState(() {});

    _debounce = Timer(
      const Duration(milliseconds: 350),
      () {
        if (!mounted) return;

        setState(() {
          _mealsFuture = _fetchMeals(query);
        });
      },
    );
  }

  // Clear the search field
  void _clearSearch() {
    _debounce?.cancel();
    _searchController.clear();

    setState(() {
      _mealsFuture = _mealService.getMealsByCategory(
        widget.categoryName,
      );
    });
  }

  // Reload meals if an error occurs
  void _reloadMeals() {
    setState(() {
      _mealsFuture = _fetchMeals(
        _searchController.text,
      );
    });
  }

  // Open the recipe details screen
  void _openMeal(Meal meal) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => RecipeDetailScreen(
          mealId: meal.id,
        ),
      ),
    );
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('${widget.categoryName} Recipes'),
        centerTitle: true,
        backgroundColor: Colors.orange,
        foregroundColor: Colors.white,
      ),

      body: Column(
        children: [
          // Search field
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              controller: _searchController,
              onChanged: _searchMeals,
              decoration: InputDecoration(
                hintText: 'Search meals...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: _clearSearch,
                      )
                    : null,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),

          // Meals from API
          Expanded(
            child: FutureBuilder<List<Meal>>(
              future: _mealsFuture,
              builder: (context, snapshot) {
                // Loading state
                if (snapshot.connectionState ==
                    ConnectionState.waiting) {
                  return const Center(
                    child: CircularProgressIndicator(),
                  );
                }

                // Error state
                if (snapshot.hasError) {
                  return Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Text(
                          'Failed to load meals',
                        ),
                        const SizedBox(height: 12),
                        ElevatedButton(
                          onPressed: _reloadMeals,
                          child: const Text('Try Again'),
                        ),
                      ],
                    ),
                  );
                }

                final meals = snapshot.data ?? [];

                if (meals.isEmpty) {
                  return const Center(
                    child: Text(
                      'No meals found',
                      style: TextStyle(fontSize: 18),
                    ),
                  );
                }

                // Display meals in a responsive grid
                return LayoutBuilder(
                  builder: (context, constraints) {
                    int columns = 2;

                    if (constraints.maxWidth >= 1100) {
                      columns = 5;
                    } else if (constraints.maxWidth >= 800) {
                      columns = 4;
                    } else if (constraints.maxWidth >= 550) {
                      columns = 3;
                    }

                    return GridView.builder(
                      padding: const EdgeInsets.all(12),
                      gridDelegate:
                          SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: columns,
                        crossAxisSpacing: 12,
                        mainAxisSpacing: 12,
                        childAspectRatio: 0.85,
                      ),
                      itemCount: meals.length,
                      itemBuilder: (context, index) {
                        final meal = meals[index];

                        return MealCard(
                          meal: meal,
                          onTap: () => _openMeal(meal),
                        );
                      },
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
