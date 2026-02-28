import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/app_models.dart';
import '../services/project_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/common_widgets.dart';

class SetupScreen extends StatelessWidget {
  const SetupScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<ProjectProvider>(
      builder: (context, provider, _) {
        return SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 100),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ─── Genre Selection ───
              const SectionHeader(
                title: 'Genre',
                subtitle: 'Choose the style of your short',
                icon: Icons.movie_filter,
                iconColor: AppTheme.neonPurple,
              ),
              const SizedBox(height: 4),
              _buildGenreGrid(provider),
              const SizedBox(height: 28),

              // ─── Tone & Manner ───
              const SectionHeader(
                title: 'Tone & Manner',
                subtitle: 'Set the mood and atmosphere',
                icon: Icons.tune,
                iconColor: AppTheme.neonBlue,
              ),
              const SizedBox(height: 4),
              _buildToneList(provider),
              const SizedBox(height: 28),

              // ─── Subtitle Languages ───
              const SectionHeader(
                title: 'Subtitle Languages',
                subtitle: 'Select output languages for captions',
                icon: Icons.subtitles,
                iconColor: AppTheme.neonGreen,
              ),
              const SizedBox(height: 4),
              _buildLanguageChips(provider),
              const SizedBox(height: 32),

              // ─── Next Button ───
              GlowButton(
                label: 'Continue to Storyline',
                icon: Icons.arrow_forward,
                onPressed: provider.project.genre != null && provider.project.tone != null
                    ? () => provider.nextStep()
                    : null,
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildGenreGrid(ProjectProvider provider) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: 10,
        crossAxisSpacing: 10,
        childAspectRatio: 2.5,
      ),
      itemCount: Genre.values.length,
      itemBuilder: (context, index) {
        final genre = Genre.values[index];
        final isSelected = provider.project.genre == genre;
        return GlassCard(
          isSelected: isSelected,
          borderColor: genre.color,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          onTap: () => provider.setGenre(genre),
          child: Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: genre.color.withValues(alpha: isSelected ? 0.3 : 0.15),
                ),
                child: Icon(genre.icon, color: genre.color, size: 18),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  genre.label,
                  style: TextStyle(
                    color: isSelected ? Colors.white : AppTheme.textSecondary,
                    fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                    fontSize: 14,
                  ),
                ),
              ),
              if (isSelected)
                Icon(Icons.check_circle, color: genre.color, size: 18),
            ],
          ),
        );
      },
    );
  }

  Widget _buildToneList(ProjectProvider provider) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: ToneAndManner.values.map((tone) {
        final isSelected = provider.project.tone == tone;
        return GestureDetector(
          onTap: () => provider.setTone(tone),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(30),
              color: isSelected
                  ? AppTheme.neonPurple.withValues(alpha: 0.2)
                  : AppTheme.bgCard,
              border: Border.all(
                color: isSelected ? AppTheme.neonPurple : AppTheme.borderColor,
                width: isSelected ? 2 : 1,
              ),
              boxShadow: isSelected
                  ? AppTheme.neonGlow(AppTheme.neonPurple, blur: 10)
                  : null,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  tone.icon,
                  color: isSelected ? AppTheme.neonPurple : AppTheme.textMuted,
                  size: 16,
                ),
                const SizedBox(width: 6),
                Text(
                  tone.label,
                  style: TextStyle(
                    color: isSelected ? Colors.white : AppTheme.textSecondary,
                    fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildLanguageChips(ProjectProvider provider) {
    return Wrap(
      spacing: 10,
      runSpacing: 10,
      children: SubtitleLanguage.values.map((lang) {
        final isSelected = provider.project.subtitleLanguages.contains(lang);
        return GestureDetector(
          onTap: () => provider.toggleSubtitleLanguage(lang),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              color: isSelected
                  ? AppTheme.neonGreen.withValues(alpha: 0.15)
                  : AppTheme.bgCard,
              border: Border.all(
                color: isSelected ? AppTheme.neonGreen : AppTheme.borderColor,
                width: isSelected ? 2 : 1,
              ),
              boxShadow: isSelected
                  ? AppTheme.neonGlow(AppTheme.neonGreen, blur: 8)
                  : null,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  lang.flag,
                  style: const TextStyle(fontSize: 20),
                ),
                const SizedBox(width: 8),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      lang.label,
                      style: TextStyle(
                        color: isSelected ? Colors.white : AppTheme.textSecondary,
                        fontWeight: FontWeight.w600,
                        fontSize: 13,
                      ),
                    ),
                    Text(
                      lang.code,
                      style: TextStyle(
                        color: isSelected
                            ? AppTheme.neonGreen
                            : AppTheme.textMuted,
                        fontSize: 11,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
                if (isSelected) ...[
                  const SizedBox(width: 8),
                  const Icon(Icons.check_circle, color: AppTheme.neonGreen, size: 18),
                ],
              ],
            ),
          ),
        );
      }).toList(),
    );
  }
}
