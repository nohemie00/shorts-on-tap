import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/app_models.dart';
import '../services/project_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/common_widgets.dart';

class SequenceScreen extends StatefulWidget {
  const SequenceScreen({super.key});

  @override
  State<SequenceScreen> createState() => _SequenceScreenState();
}

class _SequenceScreenState extends State<SequenceScreen> {
  int? _expandedIndex;
  final ScrollController _scrollController = ScrollController();

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<ProjectProvider>(
      builder: (context, provider, _) {
        final sequences = provider.project.sequences;
        return Column(
          children: [
            // ─── Timeline Header ───
            Container(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '12 Sequences',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 20,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          Text(
                            '5 seconds each = 60s total',
                            style: TextStyle(color: AppTheme.textMuted, fontSize: 13),
                          ),
                        ],
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(20),
                          color: AppTheme.neonPurple.withValues(alpha: 0.2),
                          border: Border.all(color: AppTheme.neonPurple.withValues(alpha: 0.5)),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.aspect_ratio, color: AppTheme.neonPurple, size: 16),
                            const SizedBox(width: 6),
                            const Text(
                              '9:16',
                              style: TextStyle(
                                color: AppTheme.neonPurple,
                                fontWeight: FontWeight.w700,
                                fontSize: 14,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  // ─── Mini Timeline ───
                  SizedBox(
                    height: 48,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: 12,
                      separatorBuilder: (_, __) => const SizedBox(width: 4),
                      itemBuilder: (context, i) {
                        final seq = sequences[i];
                        final isExpanded = _expandedIndex == i;
                        return GestureDetector(
                          onTap: () => setState(() {
                            _expandedIndex = isExpanded ? null : i;
                          }),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 300),
                            width: isExpanded ? 52 : 40,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(8),
                              color: seq.isGenerated
                                  ? AppTheme.neonGreen.withValues(alpha: 0.3)
                                  : isExpanded
                                      ? AppTheme.neonPurple.withValues(alpha: 0.3)
                                      : AppTheme.bgCard,
                              border: Border.all(
                                color: seq.isGenerated
                                    ? AppTheme.neonGreen
                                    : isExpanded
                                        ? AppTheme.neonPurple
                                        : AppTheme.borderColor,
                                width: isExpanded ? 2 : 1,
                              ),
                            ),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  '${i + 1}',
                                  style: TextStyle(
                                    color: seq.isGenerated
                                        ? AppTheme.neonGreen
                                        : isExpanded
                                            ? AppTheme.neonPurple
                                            : AppTheme.textMuted,
                                    fontWeight: FontWeight.w700,
                                    fontSize: 13,
                                  ),
                                ),
                                Text(
                                  '5s',
                                  style: TextStyle(
                                    color: AppTheme.textMuted.withValues(alpha: 0.6),
                                    fontSize: 9,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),

            // ─── Sequence List ───
            Expanded(
              child: ListView.builder(
                controller: _scrollController,
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 100),
                itemCount: sequences.length,
                itemBuilder: (context, index) {
                  return _buildSequenceCard(provider, sequences[index], index);
                },
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildSequenceCard(ProjectProvider provider, Sequence sequence, int index) {
    final isExpanded = _expandedIndex == index;
    final genreColor = provider.project.genre?.color ?? AppTheme.neonPurple;

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: GlassCard(
        isSelected: isExpanded,
        borderColor: sequence.isGenerated ? AppTheme.neonGreen : genreColor,
        padding: EdgeInsets.zero,
        onTap: () => setState(() {
          _expandedIndex = isExpanded ? null : index;
        }),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ─── Card Header ───
            Container(
              padding: const EdgeInsets.fromLTRB(16, 12, 12, 12),
              child: Row(
                children: [
                  // Sequence Number
                  Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: sequence.isGenerated
                          ? const LinearGradient(colors: [AppTheme.neonGreen, Color(0xFF059669)])
                          : AppTheme.primaryGradient,
                    ),
                    child: Center(
                      child: sequence.isGenerated
                          ? const Icon(Icons.check, color: Colors.white, size: 18)
                          : Text(
                              '${sequence.index}',
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w800,
                                fontSize: 14,
                              ),
                            ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Sequence ${sequence.index}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                            fontSize: 15,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          sequence.mood.isNotEmpty ? sequence.mood : '5 seconds | ${sequence.sceneDescription.split('|').first.trim()}',
                          style: const TextStyle(color: AppTheme.textMuted, fontSize: 12),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                  // Duration Badge
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      color: AppTheme.bgCard,
                      border: Border.all(color: AppTheme.borderColor),
                    ),
                    child: const Text(
                      '5s',
                      style: TextStyle(
                        color: AppTheme.neonBlue,
                        fontWeight: FontWeight.w700,
                        fontSize: 12,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Icon(
                    isExpanded ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down,
                    color: AppTheme.textMuted,
                    size: 22,
                  ),
                ],
              ),
            ),

            // ─── Expanded Content ───
            if (isExpanded) ...[
              const Divider(color: AppTheme.borderColor, height: 1),
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Scene Description
                    _buildFieldLabel('Scene Description'),
                    const SizedBox(height: 6),
                    _buildEditableField(
                      text: sequence.sceneDescription,
                      onChanged: (val) {
                        provider.updateSequence(
                          index,
                          sequence.copyWith(sceneDescription: val),
                        );
                      },
                    ),
                    const SizedBox(height: 14),

                    // Visual Prompt
                    _buildFieldLabel('Visual Prompt'),
                    const SizedBox(height: 6),
                    _buildEditableField(
                      text: sequence.visualPrompt,
                      onChanged: (val) {
                        provider.updateSequence(
                          index,
                          sequence.copyWith(visualPrompt: val),
                        );
                      },
                    ),
                    const SizedBox(height: 14),

                    // Dialogue
                    _buildFieldLabel('Dialogue / Narration'),
                    const SizedBox(height: 6),
                    _buildEditableField(
                      text: sequence.dialogue,
                      hintText: 'No dialogue for this sequence',
                      onChanged: (val) {
                        provider.updateSequence(
                          index,
                          sequence.copyWith(dialogue: val),
                        );
                      },
                    ),
                    const SizedBox(height: 14),

                    // Mood
                    _buildFieldLabel('Mood'),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: ['Calm', 'Tense', 'Explosive', 'Mysterious', 'Joyful', 'Melancholic'].map((mood) {
                        final isSelected = sequence.mood == mood;
                        return GestureDetector(
                          onTap: () {
                            provider.updateSequence(
                              index,
                              sequence.copyWith(mood: mood),
                            );
                          },
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(20),
                              color: isSelected
                                  ? genreColor.withValues(alpha: 0.2)
                                  : AppTheme.bgCard,
                              border: Border.all(
                                color: isSelected ? genreColor : AppTheme.borderColor,
                              ),
                            ),
                            child: Text(
                              mood,
                              style: TextStyle(
                                color: isSelected ? genreColor : AppTheme.textMuted,
                                fontSize: 12,
                                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildFieldLabel(String label) {
    return Text(
      label.toUpperCase(),
      style: const TextStyle(
        color: AppTheme.textMuted,
        fontSize: 11,
        fontWeight: FontWeight.w700,
        letterSpacing: 1,
      ),
    );
  }

  Widget _buildEditableField({
    required String text,
    String? hintText,
    required ValueChanged<String> onChanged,
  }) {
    return Container(
      padding: const EdgeInsets.all(2),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10),
        color: AppTheme.bgPrimary,
        border: Border.all(color: AppTheme.borderColor),
      ),
      child: TextField(
        controller: TextEditingController(text: text),
        onChanged: onChanged,
        maxLines: null,
        minLines: 2,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 13,
          height: 1.5,
        ),
        decoration: InputDecoration(
          border: InputBorder.none,
          contentPadding: const EdgeInsets.all(12),
          hintText: hintText ?? '',
          hintStyle: const TextStyle(color: AppTheme.textMuted, fontSize: 13),
        ),
      ),
    );
  }
}
