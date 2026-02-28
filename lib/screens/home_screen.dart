import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/app_models.dart';
import '../services/project_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/common_widgets.dart';
import 'setup_screen.dart';
import 'storyline_screen.dart';
import 'synopsis_screen.dart';
import 'sequence_screen.dart';
import 'export_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<ProjectProvider>(
      builder: (context, provider, _) {
        return Scaffold(
          extendBodyBehindAppBar: true,
          appBar: _buildAppBar(context, provider),
          body: Container(
            decoration: const BoxDecoration(gradient: AppTheme.bgGradient),
            child: SafeArea(
              child: Column(
                children: [
                  // ─── Step Indicator ───
                  StepIndicator(currentStep: provider.currentStep),
                  const Divider(color: AppTheme.borderColor, height: 1),

                  // ─── Content ───
                  Expanded(
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 400),
                      transitionBuilder: (child, animation) {
                        return FadeTransition(
                          opacity: animation,
                          child: SlideTransition(
                            position: Tween<Offset>(
                              begin: const Offset(0.05, 0),
                              end: Offset.zero,
                            ).animate(CurvedAnimation(
                              parent: animation,
                              curve: Curves.easeOut,
                            )),
                            child: child,
                          ),
                        );
                      },
                      child: _buildCurrentScreen(provider.currentStep),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // ─── Bottom Nav for Sequences & Export ───
          bottomNavigationBar: provider.currentStep >= 3
              ? _buildBottomBar(context, provider)
              : null,
        );
      },
    );
  }

  PreferredSizeWidget _buildAppBar(BuildContext context, ProjectProvider provider) {
    return AppBar(
      leading: provider.currentStep > 0
          ? IconButton(
              icon: const Icon(Icons.arrow_back_ios, size: 20),
              onPressed: () => provider.previousStep(),
            )
          : null,
      title: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          ShaderMask(
            shaderCallback: (bounds) => AppTheme.primaryGradient.createShader(bounds),
            child: const Icon(Icons.movie_filter, color: Colors.white, size: 26),
          ),
          const SizedBox(width: 8),
          ShaderMask(
            shaderCallback: (bounds) => AppTheme.primaryGradient.createShader(bounds),
            child: const Text(
              'on Tap',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w800,
                letterSpacing: 0.5,
                fontSize: 22,
              ),
            ),
          ),
        ],
      ),
      actions: [
        if (provider.project.genre != null)
          Container(
            margin: const EdgeInsets.only(right: 12),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              color: provider.project.genre!.color.withValues(alpha: 0.2),
              border: Border.all(
                color: provider.project.genre!.color.withValues(alpha: 0.5),
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(provider.project.genre!.icon,
                    color: provider.project.genre!.color, size: 14),
                const SizedBox(width: 4),
                Text(
                  provider.project.genre!.label,
                  style: TextStyle(
                    color: provider.project.genre!.color,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }

  Widget _buildCurrentScreen(int step) {
    switch (step) {
      case 0:
        return const SetupScreen(key: ValueKey('setup'));
      case 1:
        return const StorylineScreen(key: ValueKey('storyline'));
      case 2:
        return const SynopsisScreen(key: ValueKey('synopsis'));
      case 3:
        return const SequenceScreen(key: ValueKey('sequence'));
      case 4:
        return const ExportScreen(key: ValueKey('export'));
      default:
        return const SetupScreen(key: ValueKey('setup'));
    }
  }

  Widget? _buildBottomBar(BuildContext context, ProjectProvider provider) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
      decoration: BoxDecoration(
        color: AppTheme.bgSecondary,
        border: const Border(top: BorderSide(color: AppTheme.borderColor)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.3),
            blurRadius: 20,
            offset: const Offset(0, -5),
          ),
        ],
      ),
      child: Row(
        children: [
          if (provider.currentStep == 3)
            Expanded(
              child: GlowButton(
                label: 'Continue to Export',
                icon: Icons.arrow_forward,
                onPressed: () => provider.nextStep(),
                height: 50,
              ),
            ),
          if (provider.currentStep == 4 && !provider.isGenerating && provider.project.status != ProjectStatus.completed)
            Expanded(
              child: GlowButton(
                label: 'Generate All Videos',
                icon: Icons.auto_awesome,
                isLoading: provider.isGenerating,
                onPressed: () => provider.generateAllVideos(),
                height: 50,
              ),
            ),
          if (provider.currentStep == 4 && provider.project.status == ProjectStatus.completed)
            Expanded(
              child: GlowButton(
                label: 'Export All',
                icon: Icons.download_done,
                color: AppTheme.neonGreen,
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: const Row(
                        children: [
                          Icon(Icons.check_circle, color: AppTheme.neonGreen),
                          SizedBox(width: 12),
                          Text('Export started!'),
                        ],
                      ),
                      backgroundColor: AppTheme.bgCard,
                      behavior: SnackBarBehavior.floating,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                  );
                },
                height: 50,
              ),
            ),
        ],
      ),
    );
  }
}
