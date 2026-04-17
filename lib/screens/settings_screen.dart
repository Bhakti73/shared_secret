import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../theme/theme.dart';
import '../services/services.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _biometric = true;
  bool _zeroKnowledge = true;
  bool _autoLock = true;
  bool _backupShards = false;
  int _maxRange = 10;
  String _deviceName = 'Nightshade';
  String _deviceId = '';

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final id = await SecureStorageService.getOrCreateDeviceId();
    setState(() => _deviceId = id);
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
        title: Row(
          children: [
            Container(
              width: 6,
              height: 6,
              decoration: const BoxDecoration(
                color: accentRed,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 8),
            Text('Settings', style: AppTypography.body(size: 16, weight: FontWeight.w500)),
          ],
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 14),
        children: [
          _buildDeviceCard(),
          const SizedBox(height: 24),
          _buildSection('SECURITY'),
          _buildSwitchTile(
            icon: Icons.fingerprint,
            title: 'Biometric unlock',
            subtitle: 'Face ID / fingerprint',
            value: _biometric,
            onChanged: (v) => setState(() => _biometric = v),
          ),
          _buildSwitchTile(
            icon: Icons.visibility_off_outlined,
            title: 'Zero-knowledge mode',
            subtitle: 'Never store key to disk',
            value: _zeroKnowledge,
            onChanged: (v) => setState(() => _zeroKnowledge = v),
          ),
          _buildSwitchTile(
            icon: Icons.lock_clock_outlined,
            title: 'Auto-lock after view',
            subtitle: 'Destroy session key',
            value: _autoLock,
            onChanged: (v) => setState(() => _autoLock = v),
          ),
          const SizedBox(height: 24),
          _buildSection('PROXIMITY'),
          _buildInfoTile(
            icon: Icons.bluetooth,
            title: 'Detection method',
            subtitle: 'Bluetooth LE + Wi-Fi',
          ),
          _buildRangeTile(),
          _buildNavTile(
            icon: Icons.people_outline,
            title: 'Trusted devices',
            subtitle: '2 devices linked',
            onTap: () => context.push('/settings/trusted'),
          ),
          const SizedBox(height: 24),
          _buildSection('DATA'),
          _buildSwitchTile(
            icon: Icons.backup_outlined,
            title: 'Backup shards',
            subtitle: 'Encrypted metadata only',
            value: _backupShards,
            onChanged: (v) => setState(() => _backupShards = v),
          ),
          _buildNavTile(
            icon: Icons.article_outlined,
            title: 'Export audit log',
            subtitle: 'View all access events',
            onTap: () {},
          ),
          const SizedBox(height: 24),
          _buildDangerZone(),
          const SizedBox(height: 24),
          _buildSection('ABOUT'),
          _buildInfoTile(
            icon: Icons.info_outline,
            title: 'Version',
            subtitle: 'SharedSecret v1.0.0-beta',
          ),
          const SizedBox(height: 32),
        ],
      ),
    );
  }

  Widget _buildDeviceCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: bgSurface,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('THIS DEVICE', style: AppTypography.label()),
          const SizedBox(height: 12),
          Text(
            _deviceName,
            style: AppTypography.body(size: 16, weight: FontWeight.w600),
          ),
          const SizedBox(height: 8),
          Text(
            _deviceId,
            style: AppTypography.mono(size: 9, color: textDim),
          ),
        ],
      ),
    );
  }

  Widget _buildSection(String label) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Text(label, style: AppTypography.label()),
    );
  }

  Widget _buildSwitchTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: bgSurface,
        borderRadius: BorderRadius.circular(6),
      ),
      child: ListTile(
        leading: Icon(icon, color: textMuted, size: 20),
        title: Text(title, style: AppTypography.body(size: 14, weight: FontWeight.w500)),
        subtitle: Text(subtitle, style: AppTypography.body(size: 11, color: textDim)),
        trailing: Switch(
          value: value,
          onChanged: onChanged,
        ),
      ),
    );
  }

  Widget _buildInfoTile({
    required IconData icon,
    required String title,
    required String subtitle,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: bgSurface,
        borderRadius: BorderRadius.circular(6),
      ),
      child: ListTile(
        leading: Icon(icon, color: textMuted, size: 20),
        title: Text(title, style: AppTypography.body(size: 14, weight: FontWeight.w500)),
        subtitle: Text(subtitle, style: AppTypography.body(size: 11, color: textDim)),
        trailing: const Icon(Icons.chevron_right, color: textDim),
      ),
    );
  }

  Widget _buildNavTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: bgSurface,
        borderRadius: BorderRadius.circular(6),
      ),
      child: ListTile(
        onTap: onTap,
        leading: Icon(icon, color: textMuted, size: 20),
        title: Text(title, style: AppTypography.body(size: 14, weight: FontWeight.w500)),
        subtitle: Text(subtitle, style: AppTypography.body(size: 11, color: textDim)),
        trailing: const Icon(Icons.chevron_right, color: textDim),
      ),
    );
  }

  Widget _buildRangeTile() {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: bgSurface,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.circle_outlined, color: textMuted, size: 20),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Max range', style: AppTypography.body(size: 14, weight: FontWeight.w500)),
                    Text('Currently $_maxRange metres', style: AppTypography.body(size: 11, color: textDim)),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Slider(
            value: _maxRange.toDouble(),
            min: 2,
            max: 10,
            divisions: 8,
            activeColor: accentRed,
            inactiveColor: bgSurface2,
            onChanged: (v) => setState(() => _maxRange = v.round()),
          ),
        ],
      ),
    );
  }

  Widget _buildDangerZone() {
    return GestureDetector(
      onTap: _showDestroyConfirmation,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: bgDanger,
          borderRadius: BorderRadius.circular(6),
          border: Border.all(color: borderDanger),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.delete_forever, color: accentRed, size: 20),
                const SizedBox(width: 16),
                Text(
                  'Destroy all shards',
                  style: AppTypography.body(size: 14, weight: FontWeight.w600, color: accentRed),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              'Permanently wipe all local shard data',
              style: AppTypography.body(size: 11, color: accentRed.withOpacity(0.7)),
            ),
          ],
        ),
      ),
    );
  }

  void _showDestroyConfirmation() {
    showModalBottomSheet(
      context: context,
      backgroundColor: bgSurface,
      builder: (context) => Container(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Destroy All Shards?',
              style: AppTypography.body(size: 18, weight: FontWeight.w600),
            ),
            const SizedBox(height: 12),
            Text(
              'This will permanently delete all your local shard data. Every file you have split will become permanently inaccessible — even if your partner still has Shard B. There is no recovery.',
              style: AppTypography.body(size: 13, color: textDim),
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Cancel'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.pop(context);
                      _showFinalConfirmation();
                    },
                    style: ElevatedButton.styleFrom(backgroundColor: accentRed),
                    child: const Text('Continue'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _showFinalConfirmation() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: bgSurface,
        title: Text(
          'This cannot be undone.',
          style: AppTypography.body(size: 16, weight: FontWeight.w600),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Type DESTROY to confirm:',
              style: AppTypography.body(size: 13, color: textDim),
            ),
            const SizedBox(height: 12),
            TextField(
              style: AppTypography.body(size: 14),
              decoration: const InputDecoration(
                hintText: 'DESTROY',
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel', style: AppTypography.body(size: 14, color: textDim)),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _executeDestroy();
            },
            child: Text(
              'Confirm',
              style: AppTypography.body(size: 14, color: accentRed, weight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }

  void _executeDestroy() async {
    await DatabaseService.logAuditEvent(
      eventType: 'destroy_all',
      success: true,
      details: 'User initiated destroy all shards',
    );
    await DatabaseService.deleteAllFiles();
    await SecureStorageService.deleteAllShardAKeys();
    if (mounted) {
      context.go('/');
    }
  }
}
