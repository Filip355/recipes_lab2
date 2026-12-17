
import 'package:flutter/material.dart';

import '../models/category.dart';
import '../services/meal_service.dart';
import '../widgets/category_card.dart';
import 'meals_screen.dart';
import 'recipe_detail_screen.dart';

class CategoriesScreen extends StatefulWidget {
  const CategoriesScreen({super.key});

  @override
  State<CategoriesScreen> createState() =>
      _CategoriesScreenState();
}

class _CategoriesScreenState extends State<CategoriesScreen> {
  final MealService _mealService = MealService();

  late Future<List<MealCategory>> _categoriesFuture;

  String _searchQuery = '';
  bool _loadingRandom = false;

  @override
  void initState() {
    super.initState();
    _categoriesFuture = _mealService.getCategories();
  }

  // Reload categories if fetching fails
  void _reloadCategories() {
    setState(() {
      _categoriesFuture = _mealService.getCategories();
    });
  }

  // Open the selected category
  void _openCategory(MealCategory category) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => MealsScreen(
          categoryName: category.name,
        ),
      ),
    );
  }

  // Get and display a random recipe
  Future<void> _openRandomRecipe() async {
    if (_loadingRandom) return;

    setState(() {
      _loadingRandom = true;
    });

    try {
      final randomMeal = await _mealService.getRandomMeal();

      if (!mounted) return;

      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => RecipeDetailScreen(
            mealId: randomMeal.id,
            initialMeal: randomMeal,
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to load random recipe: $e'),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _loadingRandom = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Recipe Categories'),
        centerTitle: true,
        backgroundColor: Colors.orange,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            tooltip: 'Random Recipe',
            onPressed:
                _loadingRandom ? null : _openRandomRecipe,
            icon: _loadingRandom
                ? const SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                : const Icon(Icons.shuffle),
          ),
        ],
      ),

      body: Column(
        children: [
          // Search field
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              decoration: InputDecoration(
                hintText: 'Search categories...',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              onChanged: (value) {
                setState(() {
                  _searchQuery = value.toLowerCase().trim();
                });
              },
            ),
          ),

          // Categories from API
          Expanded(
            child: FutureBuilder<List<MealCategory>>(
              future: _categoriesFuture,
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
                          'Failed to load categories',
                        ),
                        const SizedBox(height: 12),
                        ElevatedButton(
                          onPressed: _reloadCategories,
                          child: const Text('Try Again'),
                        ),
                      ],
                    ),
                  );
                }

                final categories = snapshot.data ?? [];

                // Filter categories based on search
                final filteredCategories = categories.where(
                  (category) {
                    return category.name
                        .toLowerCase()
                        .contains(_searchQuery);
                  },
                ).toList();

                if (filteredCategories.isEmpty) {
                  return const Center(
                    child: Text('No categories found'),
                  );
                }

                // Display categories
                return ListView.builder(
                  itemCount: filteredCategories.length,
                  itemBuilder: (context, index) {
                    final category =
                        filteredCategories[index];

                    return CategoryCard(
                      category: category,
                      onTap: () => _openCategory(category),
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
