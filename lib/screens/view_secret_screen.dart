import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../theme/theme.dart';
import '../bloc/view_secret_bloc.dart';

class ViewSecretScreen extends StatefulWidget {
  final String? fileId;

  const ViewSecretScreen({super.key, this.fileId});

  @override
  State<ViewSecretScreen> createState() => _ViewSecretScreenState();
}

class _ViewSecretScreenState extends State<ViewSecretScreen> with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.detached ||
        state == AppLifecycleState.inactive) {
      context.read<ViewSecretBloc>().add(WipeSessionData());
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    context.read<ViewSecretBloc>().add(WipeSessionData());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => ViewSecretBloc()..add(LoadViewSecret()),
      child: Scaffold(
        backgroundColor: bgPrimary,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back, color: textMuted),
            onPressed: () => context.pop(),
          ),
          title: Text('View Secret', style: AppTypography.body(size: 16, weight: FontWeight.w500)),
        ),
        body: BlocBuilder<ViewSecretBloc, ViewSecretState>(
          builder: (context, state) {
            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildHeroPanel(state),
                  const SizedBox(height: 24),
                  Text('UNLOCK STATUS', style: AppTypography.label()),
                  const SizedBox(height: 12),
                  _buildShardStatusRow('Your device (Shard A)', true, ShardStatus.verified),
                  const SizedBox(height: 8),
                  _buildShardStatusRow('Marigold (Shard B)', false, state.shardBStatus),
                  const SizedBox(height: 24),
                  if (state.canDecrypt) ...[
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: () {},
                        child: const Text('DECRYPT & VIEW'),
                      ),
                    ),
                  ],
                  const Spacer(),
                  ExpansionTile(
                    tilePadding: EdgeInsets.zero,
                    title: Text('HOW IT WORKS', style: AppTypography.label()),
                    children: [
                      Text(
                        'Both devices must be in physical proximity. The file is decrypted in memory only and never written to disk.',
                        style: AppTypography.body(size: 12, color: textDim),
                      ),
                    ],
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildHeroPanel(ViewSecretState state) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF0A0A0A),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        children: [
          _buildProximityRings(state),
          const SizedBox(height: 16),
          Text(
            state.canDecrypt ? 'Ready to decrypt' : 'Awaiting both parties',
            style: AppTypography.body(size: 14, weight: FontWeight.w500),
          ),
          const SizedBox(height: 8),
          Text(
            'Move closer to the device holding Shard B. The file decrypts automatically.',
            textAlign: TextAlign.center,
            style: AppTypography.body(size: 11, color: textDim),
          ),
          const SizedBox(height: 12),
          Text(
            'File: FAMILY_REUNION_2024.JPG',
            style: AppTypography.mono(size: 9, color: textDim),
          ),
        ],
      ),
    );
  }

  Widget _buildProximityRings(ViewSecretState state) {
    final color = state.canDecrypt ? statusGreen : statusAmber;
    return SizedBox(
      height: 100,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(
            width: 100,
            height: 100,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: color.withOpacity(0.1),
            ),
          ),
          Container(
            width: 70,
            height: 70,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: color.withOpacity(0.25),
            ),
          ),
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: color.withOpacity(0.4),
            ),
          ),
          Icon(
            Icons.visibility,
            color: color,
            size: 24,
          ),
        ],
      ),
    );
  }

  Widget _buildShardStatusRow(String label, bool isLocal, ShardStatus status) {
    Color bgColor;
    Color borderColor;
    Color textColor;
    Widget icon;

    switch (status) {
      case ShardStatus.verified:
        bgColor = const Color(0xFF081A0E);
        borderColor = statusGreen;
        textColor = statusGreen;
        icon = const Icon(Icons.check_circle, color: statusGreen, size: 20);
        break;
      case ShardStatus.waiting:
        bgColor = bgSurface;
        borderColor = const Color(0xFF2A2A2A);
        textColor = textMuted;
        icon = Container(
          width: 18,
          height: 18,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: textDim, style: BorderStyle.solid),
          ),
        );
        break;
      case ShardStatus.detected:
        bgColor = const Color(0xFF1A1408);
        borderColor = statusAmber;
        textColor = statusAmber;
        icon = SizedBox(
          width: 18,
          height: 18,
          child: CircularProgressIndicator(strokeWidth: 2, color: statusAmber),
        );
        break;
      case ShardStatus.failed:
        bgColor = const Color(0xFF1A0808);
        borderColor = accentRed;
        textColor = accentRed;
        icon = const Icon(Icons.cancel, color: accentRed, size: 20);
        break;
    }

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: borderColor),
      ),
      child: Row(
        children: [
          icon,
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: AppTypography.body(size: 13, weight: FontWeight.w500)),
                const SizedBox(height: 2),
                Text(
                  status == ShardStatus.verified
                      ? 'Ready · Shard verified'
                      : status == ShardStatus.waiting
                          ? 'Waiting for proximity...'
                          : status == ShardStatus.detected
                              ? 'Device found — verifying...'
                              : 'Handshake failed — retry',
                  style: AppTypography.body(size: 11, color: textColor),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
