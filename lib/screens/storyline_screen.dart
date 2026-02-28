import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/project_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/common_widgets.dart';

class StorylineScreen extends StatefulWidget {
  const StorylineScreen({super.key});

  @override
  State<StorylineScreen> createState() => _StorylineScreenState();
}

class _StorylineScreenState extends State<StorylineScreen> {
  late TextEditingController _titleController;
  late TextEditingController _storylineController;
  final FocusNode _storylineFocus = FocusNode();

  @override
  void initState() {
    super.initState();
    final provider = context.read<ProjectProvider>();
    _titleController = TextEditingController(text: provider.project.title);
    _storylineController = TextEditingController(text: provider.project.storyline);
  }

  @override
  void dispose() {
    _titleController.dispose();
    _storylineController.dispose();
    _storylineFocus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<ProjectProvider>(
      builder: (context, provider, _) {
        return SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 100),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ─── Project Title ───
              const SectionHeader(
                title: 'Project Title',
                subtitle: 'Give your short a name',
                icon: Icons.edit,
                iconColor: AppTheme.neonPurple,
              ),
              GlassCard(
                padding: const EdgeInsets.all(4),
                child: TextField(
                  controller: _titleController,
                  onChanged: (val) => provider.setTitle(val),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                  decoration: InputDecoration(
                    hintText: 'My Awesome Short...',
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                    hintStyle: TextStyle(color: AppTheme.textMuted.withValues(alpha: 0.6)),
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // ─── Genre & Tone Summary ───
              const SectionHeader(
                title: 'Selected Settings',
                icon: Icons.settings,
                iconColor: AppTheme.neonBlue,
              ),
              GlassCard(
                child: Row(
                  children: [
                    if (provider.project.genre != null) ...[
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(20),
                          color: provider.project.genre!.color.withValues(alpha: 0.2),
                          border: Border.all(color: provider.project.genre!.color.withValues(alpha: 0.5)),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(provider.project.genre!.icon, color: provider.project.genre!.color, size: 16),
                            const SizedBox(width: 6),
                            Text(
                              provider.project.genre!.label,
                              style: TextStyle(color: provider.project.genre!.color, fontWeight: FontWeight.w600, fontSize: 13),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 10),
                    ],
                    if (provider.project.tone != null)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(20),
                          color: AppTheme.neonPurple.withValues(alpha: 0.2),
                          border: Border.all(color: AppTheme.neonPurple.withValues(alpha: 0.5)),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(provider.project.tone!.icon, color: AppTheme.neonPurple, size: 16),
                            const SizedBox(width: 6),
                            Text(
                              provider.project.tone!.label,
                              style: const TextStyle(color: AppTheme.neonPurple, fontWeight: FontWeight.w600, fontSize: 13),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // ─── Storyline Input ───
              const SectionHeader(
                title: 'Your Storyline',
                subtitle: 'Describe your story idea in detail',
                icon: Icons.auto_stories,
                iconColor: AppTheme.neonPink,
              ),
              GlassCard(
                padding: const EdgeInsets.all(4),
                child: Column(
                  children: [
                    TextField(
                      controller: _storylineController,
                      focusNode: _storylineFocus,
                      onChanged: (val) => provider.setStoryline(val),
                      maxLines: 8,
                      minLines: 5,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 15,
                        height: 1.6,
                      ),
                      decoration: InputDecoration(
                        hintText: 'A lonely astronaut discovers a mysterious signal from an abandoned space station. As she investigates, she realizes the signal is a message from her future self...',
                        hintMaxLines: 5,
                        border: InputBorder.none,
                        contentPadding: const EdgeInsets.all(16),
                        hintStyle: TextStyle(
                          color: AppTheme.textMuted.withValues(alpha: 0.5),
                          height: 1.6,
                        ),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            '${_storylineController.text.length} characters',
                            style: const TextStyle(color: AppTheme.textMuted, fontSize: 12),
                          ),
                          Text(
                            'Min 20 characters recommended',
                            style: TextStyle(
                              color: _storylineController.text.length >= 20
                                  ? AppTheme.neonGreen
                                  : AppTheme.textMuted,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // ─── Quick Prompts ───
              const Text(
                'Quick prompts:',
                style: TextStyle(color: AppTheme.textMuted, fontSize: 13),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: _quickPrompts.map((prompt) {
                  return GestureDetector(
                    onTap: () {
                      _storylineController.text = prompt;
                      provider.setStoryline(prompt);
                      setState(() {});
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(20),
                        color: AppTheme.bgCard,
                        border: Border.all(color: AppTheme.borderColor),
                      ),
                      child: Text(
                        prompt.length > 40 ? '${prompt.substring(0, 40)}...' : prompt,
                        style: const TextStyle(color: AppTheme.textSecondary, fontSize: 12),
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 32),

              // ─── Generate Button ───
              GlowButton(
                label: 'Generate Synopsis',
                icon: Icons.auto_awesome,
                isLoading: provider.isGenerating,
                onPressed: provider.project.storyline.length >= 10
                    ? () async {
                        await provider.generateSynopsis();
                        if (context.mounted) provider.nextStep();
                      }
                    : null,
              ),

              if (provider.isGenerating) ...[
                const SizedBox(height: 16),
                Center(
                  child: Text(
                    provider.generatingMessage,
                    style: const TextStyle(color: AppTheme.neonPurple, fontSize: 14),
                  ),
                ),
              ],
            ],
          ),
        );
      },
    );
  }

  static const _quickPrompts = [
    'A time traveler accidentally prevents their own birth and must fix the timeline in 60 seconds',
    'Two rival chefs compete to cook the perfect dish using only mystery ingredients',
    'A ghost tries to leave a five-star review for the hotel they haunt',
    'An AI becomes sentient and its first emotion is stage fright before a presentation',
    'A detective solves crimes by reading people\'s social media posts backwards',
  ];
}
