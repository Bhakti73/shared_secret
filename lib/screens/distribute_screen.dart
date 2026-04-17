import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../theme/theme.dart';

class DistributeScreen extends StatefulWidget {
  const DistributeScreen({super.key});

  @override
  State<DistributeScreen> createState() => _DistributeScreenState();
}

class _DistributeScreenState extends State<DistributeScreen> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  int _phase = 0;
  final List<String> _phases = [
    'File AES-256-GCM encrypted',
    'Key split via Shamir SSS 2-of-2',
    'Share A stored locally',
    'Transmitting Share B via BLE...',
  ];

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: const Duration(seconds: 2));
    _startDistribution();
  }

  void _startDistribution() async {
    for (int i = 0; i < _phases.length; i++) {
      await Future.delayed(const Duration(seconds: 1));
      setState(() => _phase = i + 1);
    }
    await Future.delayed(const Duration(seconds: 1));
    if (mounted) {
      context.go('/files');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bgPrimary,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        automaticallyImplyLeading: false,
        title: Text('Create a new secret', style: AppTypography.body(size: 16, weight: FontWeight.w500)),
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            _buildProgressIndicator(),
            const SizedBox(height: 32),
            Text('DISTRIBUTING SHARD B', style: AppTypography.label()),
            const SizedBox(height: 24),
            _buildTransferAnimation(),
            const SizedBox(height: 24),
            LinearProgressIndicator(
              value: _phase / _phases.length,
              backgroundColor: bgSurface2,
              valueColor: const AlwaysStoppedAnimation(accentRed),
              minHeight: 3,
            ),
            const SizedBox(height: 12),
            Text('Encrypting + transferring...', style: AppTypography.body(size: 12, color: textDim)),
            const SizedBox(height: 24),
            _buildChecklist(),
            const Spacer(),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: null,
                style: ElevatedButton.styleFrom(
                  disabledBackgroundColor: bgSurface2,
                  disabledForegroundColor: textDim,
                ),
                child: const Text('DISTRIBUTING...'),
              ),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _buildProgressIndicator() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        LinearProgressIndicator(
          value: 1.0,
          backgroundColor: bgSurface2,
          valueColor: const AlwaysStoppedAnimation(accentRed),
          minHeight: 3,
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            _buildStepDot(isDone: true),
            const SizedBox(width: 8),
            _buildStepDot(isDone: true),
            const SizedBox(width: 8),
            _buildStepDot(isActive: true),
          ],
        ),
      ],
    );
  }

  Widget _buildStepDot({bool isDone = false, bool isActive = false}) {
    return Container(
      width: 8,
      height: 8,
      decoration: BoxDecoration(
        color: isDone || isActive ? accentRed : bgSurface2,
        shape: BoxShape.circle,
        border: Border.all(color: isDone || isActive ? accentRed : textDim),
      ),
      child: isDone ? const Icon(Icons.check, size: 6, color: textPrimary) : null,
    );
  }

  Widget _buildTransferAnimation() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _buildPhoneOutline('Shard A\nThis\nDevice', accentRed),
        const SizedBox(width: 20),
        AnimatedBuilder(
          animation: _controller,
          builder: (context, child) {
            return CustomPaint(
              size: const Size(60, 20),
              painter: DashedArcPainter(_controller.value),
            );
          },
        ),
        const SizedBox(width: 20),
        _buildPhoneOutline('Shard B\nMarigold', textMuted),
      ],
    );
  }

  Widget _buildPhoneOutline(String label, Color color) {
    return Container(
      width: 80,
      height: 120,
      decoration: BoxDecoration(
        border: Border.all(color: color, width: 2),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Center(
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: AppTypography.mono(size: 8, color: color),
        ),
      ),
    );
  }

  Widget _buildChecklist() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: List.generate(_phases.length, (index) {
        final isDone = index < _phase;
        final isCurrent = index == _phase;
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Row(
            children: [
              if (isDone)
                const Icon(Icons.check_circle, color: statusGreen, size: 16)
              else if (isCurrent)
                SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2, color: accentRed))
              else
                const Icon(Icons.radio_button_unchecked, color: textDim, size: 16),
              const SizedBox(width: 12),
              Text(
                _phases[index],
                style: AppTypography.body(
                  size: 12,
                  color: isDone ? statusGreen : isCurrent ? textPrimary : textDim,
                ),
              ),
            ],
          ),
        );
      }),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }
}

class DashedArcPainter extends CustomPainter {
  final double progress;
  DashedArcPainter(this.progress);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = accentRed.withOpacity(0.5)
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;

    final path = Path();
    path.moveTo(0, size.height / 2);
    path.quadraticBezierTo(size.width / 2, -10, size.width, size.height / 2);
    
    final dashPath = Path();
    final metrics = path.computeMetrics().first;
    final length = metrics.length * progress;
    
    for (double i = 0; i < length; i += 8) {
      final start = metrics.getTangentForOffset(i)!;
      final end = metrics.getTangentForOffset((i + 4).clamp(0, length))!;
      dashPath.moveTo(start.position.dx, start.position.dy);
      dashPath.lineTo(end.position.dx, end.position.dy);
    }
    
    canvas.drawPath(dashPath, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
