import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:sousvibe/openai_config.dart';
import 'package:sousvibe/theme.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'recipe_result_page.dart';
import 'login_page.dart';

class SousVibeHome extends StatefulWidget {
  const SousVibeHome({super.key});

  @override
  State<SousVibeHome> createState() => _SousVibeHomeState();
}

class _SousVibeHomeState extends State<SousVibeHome> {
  String selectedVibe = 'Healthy';
  bool isProcessing = false;
  final ImagePicker _picker = ImagePicker();
  final OpenAIRecipeService _recipeService = OpenAIRecipeService();
  RecipeResult? latestRecipe;

  Future<void> _handleCameraTap() async {
    try {
      final image = await _picker.pickImage(
        source: ImageSource.camera,
        imageQuality: 70,
      );

      if (image == null) return;

      setState(() => isProcessing = true);

      final recipe = await _recipeService.generateRecipe(
        image: image,
        vibe: selectedVibe,
      );

      if (!mounted) return;

      setState(() => latestRecipe = recipe);

      await Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => RecipeResultPage(
            recipe: recipe,
            sourceImage: image,
          ),
        ),
      );
    } catch (error) {
      debugPrint('Camera flow error: $error');
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Unable to generate recipe. Please try again.')),
      );
    } finally {
      if (mounted) {
        setState(() => isProcessing = false);
      }
    }
  }

  Future<void> _handleSignOut() async {
    try {
      await Supabase.instance.client.auth.signOut();
      if (!mounted) return;
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const LoginPage()),
      );
    } catch (error) {
      debugPrint('Sign out error: $error');
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Failed to sign out')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: SousVibeColors.pureWhite,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text(
          'Sous-Vibe',
          style: GoogleFonts.playfairDisplay(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: SousVibeColors.almostBlack,
          ),
        ),
        centerTitle: false,
        actions: [
          IconButton(
            icon: Icon(Icons.logout, color: SousVibeColors.darkGrey),
            onPressed: _handleSignOut,
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 20),

            // Section 1: Vibe Selector
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Text(
                'Choose your Vibe',
                style: GoogleFonts.dmSans(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: SousVibeColors.almostBlack,
                ),
              ),
            ),

            const SizedBox(height: 16),

            SizedBox(
              height: 120,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 20),
                children: [
                  VibeCircle(
                    emoji: '🥗',
                    label: 'Healthy',
                    isSelected: selectedVibe == 'Healthy',
                    onTap: () => setState(() => selectedVibe = 'Healthy'),
                  ),
                  const SizedBox(width: 16),
                  VibeCircle(
                    emoji: '🌶️',
                    label: 'Spicy',
                    isSelected: selectedVibe == 'Spicy',
                    onTap: () => setState(() => selectedVibe = 'Spicy'),
                  ),
                  const SizedBox(width: 16),
                  VibeCircle(
                    emoji: '🧀',
                    label: 'Comfort',
                    isSelected: selectedVibe == 'Comfort',
                    onTap: () => setState(() => selectedVibe = 'Comfort'),
                  ),
                  const SizedBox(width: 16),
                  VibeCircle(
                    emoji: '⚡',
                    label: 'Quick',
                    isSelected: selectedVibe == 'Quick',
                    onTap: () => setState(() => selectedVibe = 'Quick'),
                  ),
                  const SizedBox(width: 16),
                  VibeCircle(
                    emoji: '🍷',
                    label: 'Date Night',
                    isSelected: selectedVibe == 'Date Night',
                    onTap: () => setState(() => selectedVibe = 'Date Night'),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 32),

            // Section 2: Latest Creation (Hero Card)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Text(
                'Fresh from your Fridge',
                style: GoogleFonts.dmSans(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: SousVibeColors.almostBlack,
                ),
              ),
            ),

            const SizedBox(height: 16),

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: latestRecipe != null
                  ? HeroRecipeCard(
                      title: latestRecipe!.title,
                      timeInMinutes: _extractTime(latestRecipe!.cookTime),
                      imageUrl: null,
                    )
                  : const PlaceholderHeroCard(),
            ),

            const SizedBox(height: 32),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.large(
        onPressed: isProcessing ? null : _handleCameraTap,
        backgroundColor: SousVibeColors.mustardYellow,
        child: isProcessing
            ? CircularProgressIndicator(
                strokeWidth: 3,
                valueColor: AlwaysStoppedAnimation<Color>(SousVibeColors.almostBlack),
              )
            : Icon(
                Icons.camera_alt,
                size: 32,
                color: SousVibeColors.almostBlack,
              ),
      ),
    );
  }

  int _extractTime(String? cookTime) {
    if (cookTime == null) return 25;
    final match = RegExp(r'(\d+)').firstMatch(cookTime);
    return match != null ? int.tryParse(match.group(1)!) ?? 25 : 25;
  }
}

class VibeCircle extends StatelessWidget {
  final String emoji;
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const VibeCircle({
    super.key,
    required this.emoji,
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            width: 70,
            height: 70,
            decoration: BoxDecoration(
              color: isSelected ? SousVibeColors.mustardYellow : SousVibeColors.lightGreyBorder,
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Text(
                emoji,
                style: const TextStyle(fontSize: 32),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            label,
            style: GoogleFonts.dmSans(
              fontSize: 12,
              fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
              color: isSelected ? SousVibeColors.almostBlack : SousVibeColors.darkGrey,
            ),
          ),
        ],
      ),
    );
  }
}

class HeroRecipeCard extends StatelessWidget {
  final String title;
  final int timeInMinutes;
  final String? imageUrl;

  const HeroRecipeCard({
    super.key,
    required this.title,
    required this.timeInMinutes,
    this.imageUrl,
  });

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: 4 / 3,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          image: imageUrl != null
              ? DecorationImage(
                  image: NetworkImage(imageUrl!),
                  fit: BoxFit.cover,
                )
              : null,
          color: imageUrl == null ? SousVibeColors.lightGreyBorder : null,
        ),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Colors.transparent,
                Colors.black.withValues(alpha: 0.7),
              ],
              stops: const [0.5, 1.0],
            ),
          ),
          child: Stack(
            children: [
              Positioned(
                top: 12,
                left: 12,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: SousVibeColors.mustardYellow,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    '$timeInMinutes min',
                    style: GoogleFonts.dmSans(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: SousVibeColors.almostBlack,
                    ),
                  ),
                ),
              ),
              Positioned(
                bottom: 16,
                left: 16,
                right: 16,
                child: Text(
                  title,
                  style: GoogleFonts.dmSans(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class PlaceholderHeroCard extends StatelessWidget {
  const PlaceholderHeroCard({super.key});

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: 4 / 3,
      child: Container(
        decoration: BoxDecoration(
          color: SousVibeColors.lightGreyBorder,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.photo_camera_outlined,
              size: 48,
              color: SousVibeColors.mediumGrey,
            ),
            const SizedBox(height: 12),
            Text(
              'No recipes yet',
              style: GoogleFonts.dmSans(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: SousVibeColors.darkGrey,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Tap the camera to create your first recipe',
              style: GoogleFonts.dmSans(
                fontSize: 12,
                color: SousVibeColors.mediumGrey,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
