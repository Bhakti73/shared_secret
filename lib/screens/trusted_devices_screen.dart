import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../theme/theme.dart';
import '../models/models.dart';
import '../services/services.dart';

class TrustedDevicesScreen extends StatefulWidget {
  const TrustedDevicesScreen({super.key});

  @override
  State<TrustedDevicesScreen> createState() => _TrustedDevicesScreenState();
}

class _TrustedDevicesScreenState extends State<TrustedDevicesScreen> {
  List<TrustedDevice> _devices = [];

  @override
  void initState() {
    super.initState();
    _loadDevices();
  }

  Future<void> _loadDevices() async {
    final devices = await DatabaseService.getTrustedDevices();
    setState(() => _devices = devices.isEmpty
        ? [
            TrustedDevice(
              id: '1',
              name: 'Marigold',
              cryptoId: 'SS:3F:A2:00:9C:E1:44:00:F7:3B:9A:01:DC:05:BE:BF',
              linkedAt: DateTime.now(),
            ),
            TrustedDevice(
              id: '2',
              name: 'Cassian',
              cryptoId: 'SS:4A:B1:CC:22:D8:F2:11:E5:4C:7D:02:EA:09:CF:A1',
              linkedAt: DateTime.now().subtract(const Duration(days: 30)),
            ),
          ]
        : devices);
  }

  Future<void> _removeDevice(TrustedDevice device) async {
    await DatabaseService.deleteTrustedDevice(device.id);
    await DatabaseService.logAuditEvent(
      eventType: 'device_removed',
      partnerDeviceId: device.id,
      success: true,
    );
    _loadDevices();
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
        title: Text('Trusted Devices', style: AppTypography.body(size: 16, weight: FontWeight.w500)),
      ),
      body: _devices.isEmpty
          ? _buildEmptyState()
          : ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 14),
              itemCount: _devices.length,
              itemBuilder: (context, index) => _buildDeviceRow(_devices[index]),
            ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.bluetooth_disabled_outlined, size: 48, color: textDim.withOpacity(0.5)),
          const SizedBox(height: 12),
          Text(
            'No trusted devices',
            style: AppTypography.body(size: 14, color: textMuted),
          ),
          const SizedBox(height: 4),
          Text(
            'Pair a device to start sharing secrets',
            style: AppTypography.body(size: 12, color: textDim),
          ),
        ],
      ),
    );
  }

  Widget _buildDeviceRow(TrustedDevice device) {
    final date = _formatDate(device.linkedAt);

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: bgSurface,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: accentRed.withOpacity(0.2),
              shape: BoxShape.circle,
            ),
            alignment: Alignment.center,
            child: Text(
              device.name[0].toUpperCase(),
              style: AppTypography.body(size: 16, weight: FontWeight.w600, color: accentSoft),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  device.name,
                  style: AppTypography.body(size: 14, weight: FontWeight.w500),
                ),
                const SizedBox(height: 2),
                Text(
                  device.shortCryptoId,
                  style: AppTypography.mono(size: 9, color: textDim),
                ),
                const SizedBox(height: 2),
                Text(
                  'Linked $date',
                  style: AppTypography.body(size: 11, color: textDim),
                ),
              ],
            ),
          ),
          TextButton(
            onPressed: () => _confirmRemove(device),
            style: TextButton.styleFrom(
              foregroundColor: accentRed,
              padding: const EdgeInsets.symmetric(horizontal: 12),
            ),
            child: const Text('Remove'),
          ),
        ],
      ),
    );
  }

  void _confirmRemove(TrustedDevice device) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: bgSurface,
        title: Text(
          'Remove ${device.name}?',
          style: AppTypography.body(size: 16, weight: FontWeight.w600),
        ),
        content: Text(
          'Removing this device will make all files shared with them permanently inaccessible. There is no recovery.',
          style: AppTypography.body(size: 13, color: textDim),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel', style: AppTypography.body(size: 14, color: textDim)),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _removeDevice(device);
            },
            child: Text(
              'Remove',
              style: AppTypography.body(size: 14, color: accentRed, weight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }

  String _formatDate(DateTime date) {
    final months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    return '${months[date.month - 1]} ${date.day}, ${date.year}';
  }
}
