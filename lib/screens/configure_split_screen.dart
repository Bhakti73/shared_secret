import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../theme/theme.dart';
import '../models/models.dart';

class ConfigureSplitScreen extends StatefulWidget {
  const ConfigureSplitScreen({super.key});

  @override
  State<ConfigureSplitScreen> createState() => _ConfigureSplitScreenState();
}

class _ConfigureSplitScreenState extends State<ConfigureSplitScreen> {
  final _shardAController = TextEditingController(text: 'Shard A — This Device');
  final _shardBController = TextEditingController(text: 'Shard B — Partner');
  TrustedDevice? _selectedDevice;

  void _selectPartner() async {
    final result = await context.push<TrustedDevice>('/nearby');
    if (result != null) {
      setState(() => _selectedDevice = result);
    }
  }

  void _continue() {
    if (_selectedDevice != null) {
      context.push('/create/distribute');
    }
  }

  @override
  Widget build(BuildContext context) {
    final extra = GoRouterState.of(context).extra as Map<String, dynamic>?;
    final fileName = extra?['name'] as String? ?? 'Unknown file';
    final fileSize = extra?['size'] as int? ?? 0;

    return Scaffold(
      backgroundColor: bgPrimary,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: textMuted),
          onPressed: () => context.pop(),
        ),
        title: Text('Create a new secret', style: AppTypography.body(size: 16, weight: FontWeight.w500)),
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildProgressIndicator(),
            const SizedBox(height: 20),
            _buildFilePreview(fileName, fileSize),
            const SizedBox(height: 24),
            _buildShardLabels(),
            const SizedBox(height: 24),
            _buildPartnerDeviceSection(),
            const Spacer(),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _selectedDevice != null ? _continue : null,
                style: ElevatedButton.styleFrom(
                  backgroundColor: _selectedDevice != null ? accentRed : bgSurface2,
                  disabledBackgroundColor: bgSurface2,
                  disabledForegroundColor: textDim,
                ),
                child: const Text('CONTINUE →'),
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
          value: 0.66,
          backgroundColor: bgSurface2,
          valueColor: const AlwaysStoppedAnimation(accentRed),
          minHeight: 3,
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            _buildStepDot(isDone: true),
            const SizedBox(width: 8),
            _buildStepDot(isActive: true),
            const SizedBox(width: 8),
            _buildStepDot(),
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
      child: isDone
          ? const Icon(Icons.check, size: 6, color: textPrimary)
          : null,
    );
  }

  Widget _buildFilePreview(String name, int size) {
    return Container(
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
              color: badgeDocBg,
              borderRadius: BorderRadius.circular(4),
            ),
            alignment: Alignment.center,
            child: Text('DOC', style: AppTypography.mono(size: 8, color: badgeDocText, weight: FontWeight.w600)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(name, style: AppTypography.body(size: 13, weight: FontWeight.w500), overflow: TextOverflow.ellipsis),
                const SizedBox(height: 2),
                Text('${(size / 1024).toStringAsFixed(1)} KB', style: AppTypography.body(size: 11, color: textDim)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildShardLabels() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('SHARD LABELS', style: AppTypography.label()),
        const SizedBox(height: 8),
        TextField(
          controller: _shardAController,
          style: AppTypography.body(size: 14),
          decoration: const InputDecoration(
            hintText: 'Shard A — This Device',
          ),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: _shardBController,
          style: AppTypography.body(size: 14),
          decoration: const InputDecoration(
            hintText: 'Shard B — Partner',
          ),
        ),
      ],
    );
  }

  Widget _buildPartnerDeviceSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('PARTNER DEVICE', style: AppTypography.label()),
        const SizedBox(height: 8),
        GestureDetector(
          onTap: _selectPartner,
          child: Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: bgSurface,
              borderRadius: BorderRadius.circular(6),
              border: Border.all(color: _selectedDevice != null ? accentRed : borderColor),
            ),
            child: Row(
              children: [
                if (_selectedDevice != null) ...[
                  _buildAvatar(_selectedDevice!.name[0]),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(_selectedDevice!.name, style: AppTypography.body(size: 14, weight: FontWeight.w500)),
                        const SizedBox(height: 2),
                        Row(
                          children: [
                            Container(width: 6, height: 6, decoration: const BoxDecoration(color: statusGreen, shape: BoxShape.circle)),
                            const SizedBox(width: 4),
                            Text('In range · Trusted', style: AppTypography.body(size: 11, color: statusGreen)),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const Icon(Icons.chevron_right, color: textDim),
                ] else
                  Expanded(
                    child: Row(
                      children: [
                        Icon(Icons.bluetooth_searching, color: textDim.withOpacity(0.5)),
                        const SizedBox(width: 12),
                        Text('Select partner device...', style: AppTypography.body(size: 14, color: textDim)),
                        const Spacer(),
                        const Icon(Icons.chevron_right, color: textDim),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildAvatar(String initial) {
    return Container(
      width: 36,
      height: 36,
      decoration: BoxDecoration(
        color: accentRed.withOpacity(0.2),
        shape: BoxShape.circle,
      ),
      alignment: Alignment.center,
      child: Text(
        initial.toUpperCase(),
        style: AppTypography.body(size: 14, weight: FontWeight.w600, color: accentSoft),
      ),
    );
  }

  @override
  void dispose() {
    _shardAController.dispose();
    _shardBController.dispose();
    super.dispose();
  }
}
