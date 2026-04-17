import 'dart:math';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../theme/theme.dart';
import '../models/models.dart';

class NearbyDevicesScreen extends StatefulWidget {
  const NearbyDevicesScreen({super.key});

  @override
  State<NearbyDevicesScreen> createState() => _NearbyDevicesScreenState();
}

class _NearbyDevicesScreenState extends State<NearbyDevicesScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bgPrimary,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: textMuted),
          onPressed: () => context.pop(),
        ),
        title: Text('Nearby Devices', style: AppTypography.body(size: 16, weight: FontWeight.w500)),
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14),
        child: Column(
          children: [
            _buildScanAnimation(),
            const SizedBox(height: 8),
            Text(
              'SCANNING FOR DEVICES...',
              style: AppTypography.label(),
            ),
            const SizedBox(height: 24),
            Align(
              alignment: Alignment.centerLeft,
              child: Text('TRUSTED DEVICES', style: AppTypography.label()),
            ),
            const SizedBox(height: 12),
            Expanded(
              child: ListView(
                children: [
                  _buildDeviceRow('Marigold', 'M', '~2m', DeviceStatus.inRange, true),
                  const SizedBox(height: 8),
                  _buildDeviceRow('Cassian', 'C', '~8m', DeviceStatus.inRange, true),
                  const SizedBox(height: 8),
                  _buildDeviceRow('Rho-7', 'R', '—', DeviceStatus.outOfRange, false),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildScanAnimation() {
    return SizedBox(
      height: 140,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, child) {
          return Stack(
            alignment: Alignment.center,
            children: [
              _buildRing(_controller.value, 0, 60, 0.1),
              _buildRing(_controller.value, 0.33, 44, 0.25),
              _buildRing(_controller.value, 0.66, 28, 0.4),
              Container(
                width: 16,
                height: 16,
                decoration: const BoxDecoration(
                  color: accentRed,
                  shape: BoxShape.circle,
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildRing(double value, double phase, double radius, double baseOpacity) {
    final progress = (value + phase) % 1.0;
    final opacity = baseOpacity * (sin(progress * 2 * pi) + 1) / 2;
    return Container(
      width: radius * 2,
      height: radius * 2,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(
          color: accentRed.withOpacity(opacity),
          width: 1.5,
        ),
      ),
    );
  }

  Widget _buildDeviceRow(
    String name,
    String initial,
    String distance,
    DeviceStatus status,
    bool trusted,
  ) {
    final dotColor = status == DeviceStatus.inRange ? statusGreen : textDim;
    final distanceColor = distance == '~2m'
        ? statusGreen
        : distance == '~8m'
            ? statusAmber
            : textDim;
    final isTappable = status == DeviceStatus.inRange;

    return GestureDetector(
      onTap: isTappable
          ? () => context.pop(TrustedDevice(
                id: 'device_$name',
                name: name,
                cryptoId: 'SS:AA:BB:CC:DD:EE:FF',
                linkedAt: DateTime.now(),
                status: status,
              ))
          : null,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: bgSurface,
          borderRadius: BorderRadius.circular(6),
        ),
        child: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: status == DeviceStatus.inRange
                    ? accentRed.withOpacity(0.2)
                    : textDim.withOpacity(0.2),
                shape: BoxShape.circle,
              ),
              alignment: Alignment.center,
              child: Text(
                initial,
                style: AppTypography.body(
                  size: 14,
                  weight: FontWeight.w600,
                  color: status == DeviceStatus.inRange ? accentSoft : textDim,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(name, style: AppTypography.body(size: 14, weight: FontWeight.w500)),
                  const SizedBox(height: 2),
                  Row(
                    children: [
                      Container(
                        width: 6,
                        height: 6,
                        decoration: BoxDecoration(
                          color: dotColor,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        status == DeviceStatus.inRange ? 'In range · Trusted' : 'Out of range',
                        style: AppTypography.body(
                          size: 11,
                          color: dotColor,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            Text(
              distance,
              style: AppTypography.mono(size: 10, color: distanceColor, weight: FontWeight.w600),
            ),
            if (isTappable) ...[
              const SizedBox(width: 8),
              const Icon(Icons.chevron_right, color: textDim, size: 18),
            ],
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }
}
