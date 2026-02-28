import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/project_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/common_widgets.dart';

class SynopsisScreen extends StatefulWidget {
  const SynopsisScreen({super.key});

  @override
  State<SynopsisScreen> createState() => _SynopsisScreenState();
}

class _SynopsisScreenState extends State<SynopsisScreen> {
  late TextEditingController _synopsisController;
  bool _isEditing = false;

  @override
  void initState() {
    super.initState();
    final provider = context.read<ProjectProvider>();
    _synopsisController = TextEditingController(text: provider.project.synopsis);
  }

  @override
  void dispose() {
    _synopsisController.dispose();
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
              // ─── Header ───
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppTheme.neonPurple.withValues(alpha: 0.2),
                    ),
                    child: const Icon(Icons.auto_awesome, color: AppTheme.neonPurple, size: 24),
                  ),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Generated Synopsis',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 20,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Text(
                          'Review, edit, or regenerate',
                          style: TextStyle(color: AppTheme.textMuted, fontSize: 13),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              // ─── Synopsis Content ───
              GlassCard(
                borderColor: AppTheme.neonPurple,
                isSelected: true,
                padding: const EdgeInsets.all(4),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Toolbar
                    Padding(
                      padding: const EdgeInsets.fromLTRB(12, 8, 8, 0),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            _isEditing ? 'EDITING MODE' : 'PREVIEW MODE',
                            style: TextStyle(
                              color: _isEditing ? AppTheme.warningColor : AppTheme.neonGreen,
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 1,
                            ),
                          ),
                          Row(
                            children: [
                              IconButton(
                                icon: Icon(
                                  _isEditing ? Icons.visibility : Icons.edit,
                                  color: AppTheme.textSecondary,
                                  size: 20,
                                ),
                                onPressed: () {
                                  setState(() {
                                    _isEditing = !_isEditing;
                                    if (!_isEditing) {
                                      provider.updateSynopsis(_synopsisController.text);
                                    }
                                  });
                                },
                              ),
                              IconButton(
                                icon: const Icon(Icons.refresh, color: AppTheme.textSecondary, size: 20),
                                onPressed: provider.isGenerating
                                    ? null
                                    : () async {
                                        await provider.generateSynopsis();
                                        _synopsisController.text = provider.project.synopsis;
                                      },
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const Divider(color: AppTheme.borderColor, height: 1),

                    // Content
                    if (_isEditing)
                      TextField(
                        controller: _synopsisController,
                        maxLines: null,
                        minLines: 12,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                          height: 1.7,
                        ),
                        decoration: const InputDecoration(
                          border: InputBorder.none,
                          contentPadding: EdgeInsets.all(16),
                        ),
                      )
                    else
                      Padding(
                        padding: const EdgeInsets.all(16),
                        child: _buildFormattedSynopsis(provider.project.synopsis),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // ─── Info Cards ───
              Row(
                children: [
                  Expanded(
                    child: _buildInfoCard(
                      icon: Icons.timer,
                      label: 'Duration',
                      value: '60s',
                      color: AppTheme.neonBlue,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _buildInfoCard(
                      icon: Icons.grid_view,
                      label: 'Sequences',
                      value: '12',
                      color: AppTheme.neonPurple,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _buildInfoCard(
                      icon: Icons.aspect_ratio,
                      label: 'Format',
                      value: '9:16',
                      color: AppTheme.neonPink,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              if (provider.isGenerating) ...[
                Center(
                  child: Column(
                    children: [
                      const CircularProgressIndicator(color: AppTheme.neonPurple),
                      const SizedBox(height: 12),
                      Text(
                        provider.generatingMessage,
                        style: const TextStyle(color: AppTheme.neonPurple, fontSize: 14),
                      ),
                    ],
                  ),
                ),
              ] else ...[
                // ─── Action Buttons ───
                GlowButton(
                  label: 'Confirm & Generate Sequences',
                  icon: Icons.check_circle,
                  onPressed: () async {
                    if (_isEditing) {
                      provider.updateSynopsis(_synopsisController.text);
                    }
                    await provider.generateSequences();
                    if (context.mounted) provider.nextStep();
                  },
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: TextButton.icon(
                    icon: const Icon(Icons.arrow_back, size: 18),
                    label: const Text('Back to Storyline'),
                    onPressed: () => provider.previousStep(),
                    style: TextButton.styleFrom(
                      foregroundColor: AppTheme.textSecondary,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                  ),
                ),
              ],
            ],
          ),
        );
      },
    );
  }

  Widget _buildFormattedSynopsis(String synopsis) {
    final lines = synopsis.split('\n');
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: lines.map((line) {
        if (line.startsWith('[') && line.endsWith(']')) {
          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(8),
                gradient: AppTheme.primaryGradient,
              ),
              child: Text(
                line.replaceAll('[', '').replaceAll(']', ''),
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                  fontSize: 13,
                  letterSpacing: 0.5,
                ),
              ),
            ),
          );
        }
        if (line.startsWith('---')) {
          return const Padding(
            padding: EdgeInsets.symmetric(vertical: 8),
            child: Divider(color: AppTheme.borderColor),
          );
        }
        if (line.isEmpty) return const SizedBox(height: 8);
        return Padding(
          padding: const EdgeInsets.only(bottom: 4),
          child: Text(
            line,
            style: TextStyle(
              color: line.startsWith('Format:') || line.startsWith('Aspect') || line.startsWith('Visual') || line.startsWith('Original')
                  ? AppTheme.textMuted
                  : AppTheme.textPrimary,
              fontSize: 14,
              height: 1.7,
              fontWeight: line.startsWith('Format:') || line.startsWith('Aspect') || line.startsWith('Visual')
                  ? FontWeight.w500
                  : FontWeight.w400,
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildInfoCard({
    required IconData icon,
    required String label,
    required String value,
    required Color color,
  }) {
    return GlassCard(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 10),
      child: Column(
        children: [
          Icon(icon, color: color, size: 22),
          const SizedBox(height: 6),
          Text(
            value,
            style: TextStyle(
              color: color,
              fontSize: 18,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: const TextStyle(color: AppTheme.textMuted, fontSize: 11),
          ),
        ],
      ),
    );
  }
}
