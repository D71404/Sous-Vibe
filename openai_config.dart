import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';

// n8n webhook endpoint for recipe generation
const _endpoint = 'https://n8n.srv904629.hstgr.cloud/webhook/cf3c0d06-5fcf-4242-8cfe-872a1c04b0bf';

/// Data model returned by the recipe generation request.
class RecipeResult {
  const RecipeResult({
    required this.title,
    required this.cookTime,
    required this.calories,
    required this.ingredients,
    required this.steps,
  });

  final String title;
  final String cookTime;
  final String calories;
  final List<String> ingredients;
  final List<String> steps;

  factory RecipeResult.fromJson(Map<String, dynamic> json) {
    final stepsData = json['steps'];
    final ingredientsData = json['ingredients'];
    return RecipeResult(
      title: json['title']?.toString() ?? 'Sous-Vibe Recipe',
      cookTime: json['cookTime']?.toString() ?? '—',
      calories: json['calories']?.toString() ?? '—',
      ingredients: ingredientsData is List
          ? ingredientsData.map((item) => item.toString()).toList()
          : const <String>[],
      steps: stepsData is List
          ? stepsData.map((step) => step.toString()).toList()
          : const <String>[],
    );
  }

  Map<String, dynamic> toJson() => {
        'title': title,
        'cookTime': cookTime,
        'calories': calories,
        'ingredients': ingredients,
        'steps': steps,
      };
}

/// Handles interaction with the n8n webhook for recipe generation.
class OpenAIRecipeService {
  OpenAIRecipeService({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;

  Future<RecipeResult> generateRecipe({
    required XFile image,
    required String vibe,
  }) async {
    final imageBytes = await image.readAsBytes();
    final imageBase64 = base64Encode(imageBytes);

    final payload = {
      'vibe': vibe,
      'image': imageBase64,
    };

    final response = await _client.post(
      Uri.parse(_endpoint),
      headers: {
        'Content-Type': 'application/json',
      },
      body: jsonEncode(payload),
    );

    final responseBody = utf8.decode(response.bodyBytes);
    if (response.statusCode >= 400) {
      throw Exception('Recipe generation failed (${response.statusCode}): $responseBody');
    }

    final decoded = jsonDecode(responseBody);
    if (decoded is! Map<String, dynamic>) {
      throw Exception('Unexpected n8n response shape.');
    }

    return RecipeResult.fromJson(decoded);
  }
}