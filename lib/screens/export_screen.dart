import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/app_models.dart';
import '../services/project_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/common_widgets.dart';

class ExportScreen extends StatefulWidget {
  const ExportScreen({super.key});

  @override
  State<ExportScreen> createState() => _ExportScreenState();
}

class _ExportScreenState extends State<ExportScreen> with TickerProviderStateMixin {
  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    )..repeat(reverse: true);
    _pulseAnimation = Tween<double>(begin: 0.6, end: 1.0).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<ProjectProvider>(
      builder: (context, provider, _) {
        final project = provider.project;
        final isCompleted = project.status == ProjectStatus.completed;
        final isGenerating = provider.isGenerating;

        return SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 100),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ─── Preview Card ───
              Center(
                child: Container(
                  width: 200,
                  height: 356,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    gradient: AppTheme.cardGradient,
                    border: Border.all(
                      color: isCompleted ? AppTheme.neonGreen : AppTheme.neonPurple,
                      width: 2,
                    ),
                    boxShadow: AppTheme.neonGlow(
                      isCompleted ? AppTheme.neonGreen : AppTheme.neonPurple,
                      blur: 25,
                    ),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(14),
                    child: Stack(
                      children: [
                        // Background pattern
                        Positioned.fill(
                          child: CustomPaint(
                            painter: _GridPainter(),
                          ),
                        ),

                        // Content
                        Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              if (isGenerating)
                                AnimatedBuilder(
                                  animation: _pulseAnimation,
                                  builder: (context, child) {
                                    return Opacity(
                                      opacity: _pulseAnimation.value,
                                      child: const Icon(
                                        Icons.movie_creation,
                                        color: AppTheme.neonPurple,
                                        size: 48,
                                      ),
                                    );
                                  },
                                )
                              else if (isCompleted)
                                const Icon(Icons.check_circle, color: AppTheme.neonGreen, size: 48)
                              else
                                const Icon(Icons.play_circle_outline, color: AppTheme.neonPurple, size: 48),
                              const SizedBox(height: 12),
                              Text(
                                isCompleted
                                    ? 'READY'
                                    : isGenerating
                                        ? 'RENDERING'
                                        : '9:16 PREVIEW',
                                style: TextStyle(
                                  color: isCompleted ? AppTheme.neonGreen : Colors.white,
                                  fontSize: 14,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 1,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '${project.generatedCount}/12 clips',
                                style: const TextStyle(color: AppTheme.textMuted, fontSize: 12),
                              ),
                            ],
                          ),
                        ),

                        // Top bar
                        Positioned(
                          top: 0,
                          left: 0,
                          right: 0,
                          child: Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: [
                                  AppTheme.bgPrimary.withValues(alpha: 0.9),
                                  Colors.transparent,
                                ],
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                              ),
                            ),
                            child: Text(
                              project.title,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ),

                        // Bottom subtitle preview
                        Positioned(
                          bottom: 0,
                          left: 0,
                          right: 0,
                          child: Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: [
                                  Colors.transparent,
                                  AppTheme.bgPrimary.withValues(alpha: 0.9),
                                ],
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                              ),
                            ),
                            child: Column(
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(4),
                                    color: Colors.black54,
                                  ),
                                  child: const Text(
                                    'Sample subtitle text here...',
                                    style: TextStyle(color: Colors.white, fontSize: 9),
                                    textAlign: TextAlign.center,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: project.subtitleLanguages
                                      .map((l) => Padding(
                                            padding: const EdgeInsets.symmetric(horizontal: 2),
                                            child: Text(l.flag, style: const TextStyle(fontSize: 10)),
                                          ))
                                      .toList(),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // ─── Progress ───
              if (isGenerating) ...[
                GlassCard(
                  borderColor: AppTheme.neonPurple,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Generating Videos',
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w700,
                              fontSize: 16,
                            ),
                          ),
                          Text(
                            '${project.generatedCount}/12',
                            style: const TextStyle(
                              color: AppTheme.neonPurple,
                              fontWeight: FontWeight.w700,
                              fontSize: 16,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: LinearProgressIndicator(
                          value: project.generatedCount / 12,
                          minHeight: 8,
                          backgroundColor: AppTheme.bgPrimary,
                          valueColor: const AlwaysStoppedAnimation(AppTheme.neonPurple),
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        provider.generatingMessage,
                        style: const TextStyle(color: AppTheme.textMuted, fontSize: 13),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // Individual clip progress
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: List.generate(12, (i) {
                    final seq = project.sequences[i];
                    return Container(
                      width: 70,
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(8),
                        color: seq.isGenerated
                            ? AppTheme.neonGreen.withValues(alpha: 0.15)
                            : AppTheme.bgCard,
                        border: Border.all(
                          color: seq.isGenerated
                              ? AppTheme.neonGreen
                              : AppTheme.borderColor,
                        ),
                      ),
                      child: Column(
                        children: [
                          Icon(
                            seq.isGenerated ? Icons.check_circle : Icons.hourglass_empty,
                            color: seq.isGenerated ? AppTheme.neonGreen : AppTheme.textMuted,
                            size: 16,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Clip ${i + 1}',
                            style: TextStyle(
                              color: seq.isGenerated ? AppTheme.neonGreen : AppTheme.textMuted,
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    );
                  }),
                ),
              ] else if (isCompleted) ...[
                // ─── Completed State ───
                GlassCard(
                  borderColor: AppTheme.neonGreen,
                  isSelected: true,
                  child: Column(
                    children: [
                      const Icon(Icons.celebration, color: AppTheme.neonGreen, size: 40),
                      const SizedBox(height: 12),
                      const Text(
                        'All 12 Clips Generated!',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 6),
                      const Text(
                        '60 seconds of content ready to export',
                        style: TextStyle(color: AppTheme.textMuted, fontSize: 14),
                      ),
                      const SizedBox(height: 16),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          _buildStatChip('12', 'Clips', AppTheme.neonPurple),
                          _buildStatChip('60s', 'Total', AppTheme.neonBlue),
                          _buildStatChip('9:16', 'Ratio', AppTheme.neonPink),
                          _buildStatChip(
                            '${project.subtitleLanguages.length}',
                            'Langs',
                            AppTheme.neonGreen,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // Export Options
                const SectionHeader(
                  title: 'Export Options',
                  icon: Icons.download,
                  iconColor: AppTheme.neonBlue,
                ),
                _buildExportOption(
                  icon: Icons.video_file,
                  title: 'Combined Video (MP4)',
                  subtitle: 'All 12 clips merged into one 60s video',
                  color: AppTheme.neonPurple,
                ),
                const SizedBox(height: 8),
                _buildExportOption(
                  icon: Icons.collections,
                  title: 'Individual Clips',
                  subtitle: '12 separate 5-second clips',
                  color: AppTheme.neonBlue,
                ),
                const SizedBox(height: 8),
                _buildExportOption(
                  icon: Icons.subtitles,
                  title: 'Subtitle Files (SRT)',
                  subtitle: 'Subtitles in ${project.subtitleLanguages.map((l) => l.code).join(", ")}',
                  color: AppTheme.neonGreen,
                ),
                const SizedBox(height: 24),

                GlowButton(
                  label: 'Export All',
                  icon: Icons.download_done,
                  color: AppTheme.neonGreen,
                  onPressed: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Row(
                          children: [
                            const Icon(Icons.check_circle, color: AppTheme.neonGreen),
                            const SizedBox(width: 12),
                            const Text('Export started! Files will be ready shortly.'),
                          ],
                        ),
                        backgroundColor: AppTheme.bgCard,
                        behavior: SnackBarBehavior.floating,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                    );
                  },
                ),
              ] else ...[
                // ─── Ready to Generate ───
                GlassCard(
                  child: Column(
                    children: [
                      const Icon(Icons.rocket_launch, color: AppTheme.neonPurple, size: 36),
                      const SizedBox(height: 12),
                      const Text(
                        'Ready to Generate',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 6),
                      const Text(
                        'Your 12 sequences are prepared. Start the AI video generation process.',
                        style: TextStyle(color: AppTheme.textMuted, fontSize: 13),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 16),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          _buildStatChip('12', 'Sequences', AppTheme.neonPurple),
                          _buildStatChip('5s', 'Each', AppTheme.neonBlue),
                          _buildStatChip('9:16', 'Format', AppTheme.neonPink),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),

                // Subtitle summary
                GlassCard(
                  padding: const EdgeInsets.all(14),
                  child: Row(
                    children: [
                      const Icon(Icons.subtitles, color: AppTheme.neonGreen, size: 22),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Subtitles',
                              style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600, fontSize: 14),
                            ),
                            Text(
                              project.subtitleLanguages.map((l) => '${l.flag} ${l.label}').join('  '),
                              style: const TextStyle(color: AppTheme.textMuted, fontSize: 12),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                GlowButton(
                  label: 'Generate All 12 Videos',
                  icon: Icons.auto_awesome,
                  isLoading: provider.isGenerating,
                  onPressed: () => provider.generateAllVideos(),
                ),
              ],

              const SizedBox(height: 16),
              if (!isGenerating)
                Center(
                  child: TextButton.icon(
                    icon: const Icon(Icons.restart_alt, size: 18),
                    label: const Text('New Project'),
                    onPressed: () {
                      showDialog(
                        context: context,
                        builder: (ctx) => AlertDialog(
                          backgroundColor: AppTheme.bgCard,
                          title: const Text('Start New Project?', style: TextStyle(color: Colors.white)),
                          content: const Text(
                            'This will reset all current progress.',
                            style: TextStyle(color: AppTheme.textSecondary),
                          ),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.pop(ctx),
                              child: const Text('Cancel'),
                            ),
                            ElevatedButton(
                              onPressed: () {
                                Navigator.pop(ctx);
                                provider.resetProject();
                              },
                              child: const Text('Reset'),
                            ),
                          ],
                        ),
                      );
                    },
                    style: TextButton.styleFrom(foregroundColor: AppTheme.textMuted),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildStatChip(String value, String label, Color color) {
    return Column(
      children: [
        Text(
          value,
          style: TextStyle(
            color: color,
            fontSize: 20,
            fontWeight: FontWeight.w800,
          ),
        ),
        Text(
          label,
          style: const TextStyle(color: AppTheme.textMuted, fontSize: 11),
        ),
      ],
    );
  }

  Widget _buildExportOption({
    required IconData icon,
    required String title,
    required String subtitle,
    required Color color,
  }) {
    return GlassCard(
      padding: const EdgeInsets.all(14),
      onTap: () {},
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: color.withValues(alpha: 0.15),
            ),
            child: Icon(icon, color: color, size: 22),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600, fontSize: 14)),
                Text(subtitle, style: const TextStyle(color: AppTheme.textMuted, fontSize: 12)),
              ],
            ),
          ),
          Icon(Icons.arrow_forward_ios, color: AppTheme.textMuted.withValues(alpha: 0.5), size: 16),
        ],
      ),
    );
  }
}

// ─── Grid Background Painter ───
class _GridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppTheme.borderColor.withValues(alpha: 0.3)
      ..strokeWidth = 0.5;

    const spacing = 20.0;
    for (double x = 0; x < size.width; x += spacing) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    }
    for (double y = 0; y < size.height; y += spacing) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
