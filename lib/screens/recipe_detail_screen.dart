
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../models/meal.dart';
import '../services/meal_service.dart';

class RecipeDetailScreen extends StatefulWidget {
  final String mealId;
  final Meal? initialMeal;

  const RecipeDetailScreen({
    super.key,
    required this.mealId,
    this.initialMeal,
  });

  @override
  State<RecipeDetailScreen> createState() =>
      _RecipeDetailScreenState();
}

class _RecipeDetailScreenState extends State<RecipeDetailScreen> {
  final MealService _mealService = MealService();

  late Future<Meal?> _mealFuture;

  @override
  void initState() {
    super.initState();

    if (widget.initialMeal != null) {
      _mealFuture = Future.value(widget.initialMeal);
    } else {
      _mealFuture = _mealService.getMealDetails(widget.mealId);
    }
  }

  // Reload recipe if an error occurs
  void _reloadRecipe() {
    setState(() {
      _mealFuture = _mealService.getMealDetails(widget.mealId);
    });
  }

  // Open the recipe's YouTube video
  Future<void> _openYouTube(String url) async {
    final uri = Uri.tryParse(url.trim());

    if (uri == null ||
        !uri.hasAuthority ||
        (uri.scheme != 'https' && uri.scheme != 'http')) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Invalid YouTube link'),
        ),
      );
      return;
    }

    try {
      final success = await launchUrl(uri);

      if (!success) {
        throw Exception('Could not open YouTube');
      }
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Unable to open YouTube video'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Recipe Details'),
        centerTitle: true,
        backgroundColor: Colors.orange,
        foregroundColor: Colors.white,
      ),

      body: FutureBuilder<Meal?>(
        future: _mealFuture,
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
                  const Text('Failed to load recipe'),
                  const SizedBox(height: 12),
                  ElevatedButton(
                    onPressed: _reloadRecipe,
                    child: const Text('Try Again'),
                  ),
                ],
              ),
            );
          }

          final meal = snapshot.data;

          if (meal == null) {
            return const Center(
              child: Text('Recipe not found'),
            );
          }

          return SingleChildScrollView(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  maxWidth: 850,
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment:
                        CrossAxisAlignment.start,
                    children: [
                      // Recipe image
                      ClipRRect(
                        borderRadius:
                            BorderRadius.circular(16),
                        child: Image.network(
                          meal.image,
                          width: double.infinity,
                          height: 280,
                          fit: BoxFit.cover,
                          errorBuilder:
                              (context, error, stackTrace) {
                            return const SizedBox(
                              height: 280,
                              child: Center(
                                child: Icon(
                                  Icons.restaurant,
                                  size: 70,
                                ),
                              ),
                            );
                          },
                        ),
                      ),

                      const SizedBox(height: 20),

                      // Recipe name
                      Text(
                        meal.name,
                        style: const TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      const SizedBox(height: 10),

                      // Recipe category
                      if (meal.category != null &&
                          meal.category!.isNotEmpty)
                        Chip(
                          label: Text(meal.category!),
                          backgroundColor:
                              Colors.orange.shade100,
                        ),

                      const SizedBox(height: 20),

                      // Ingredients section
                      const Text(
                        'Ingredients',
                        style: TextStyle(
                          fontSize: 23,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      const SizedBox(height: 12),

                      if (meal.ingredients.isEmpty)
                        const Text('No ingredients available')
                      else
                        ...meal.ingredients.map(
                          (ingredient) => Padding(
                            padding: const EdgeInsets.symmetric(
                              vertical: 5,
                            ),
                            child: Row(
                              crossAxisAlignment:
                                  CrossAxisAlignment.start,
                              children: [
                                const Icon(
                                  Icons.check_circle,
                                  color: Colors.orange,
                                  size: 20,
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    ingredient,
                                    style: const TextStyle(
                                      fontSize: 16,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),

                      const SizedBox(height: 25),

                      // Instructions section
                      const Text(
                        'Instructions',
                        style: TextStyle(
                          fontSize: 23,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      const SizedBox(height: 12),

                      Text(
                        meal.instructions?.trim().isNotEmpty ==
                                true
                            ? meal.instructions!
                            : 'No instructions available.',
                        style: const TextStyle(
                          fontSize: 16,
                          height: 1.6,
                        ),
                      ),

                      const SizedBox(height: 25),

                      // YouTube video button
                      if (meal.youtubeUrl != null &&
                          meal.youtubeUrl!.trim().isNotEmpty)
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton.icon(
                            onPressed: () => _openYouTube(
                              meal.youtubeUrl!,
                            ),
                            icon: const Icon(
                              Icons.play_circle_fill,
                            ),
                            label: const Text(
                              'Watch Recipe on YouTube',
                            ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.red,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.all(16),
                              textStyle: const TextStyle(
                                fontSize: 16,
                              ),
                            ),
                          ),
                        ),

                      const SizedBox(height: 20),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
