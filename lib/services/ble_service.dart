import 'dart:async';
import 'dart:typed_data';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import 'package:permission_handler/permission_handler.dart';
import '../models/models.dart';
import 'crypto_service.dart';

class BleService {
  static final BleService _instance = BleService._internal();
  factory BleService() => _instance;
  BleService._internal();

  static const String sharedSecretServiceUuid = "5f2b5c3a-0000-1000-8000-00805f9b34fb";
  static const String shardBCharacteristicUuid = "5f2b5c3a-0001-1000-8000-00805f9b34fb";
  static const String handshakeUuidChar = "5f2b5c3a-0002-1000-8000-00805f9b34fb";

  final StreamController<List<ScanResult>> _scanResultsController = StreamController<List<ScanResult>>.broadcast();
  Stream<List<ScanResult>> get scanResults => _scanResultsController.stream;

  final Map<String, TrustedDevice> _trustedDevices = {};
  int _rssiThreshold = -75;
  bool _isScanning = false;

  void setRssiThreshold(int threshold) => _rssiThreshold = threshold;

  Future<bool> requestPermissions() async {
    Map<Permission, PermissionStatus> statuses = await [
      Permission.bluetooth,
      Permission.bluetoothScan,
      Permission.bluetoothConnect,
      Permission.bluetoothAdvertise,
      Permission.location,
    ].request();
    return statuses.values.every((status) => status.isGranted);
  }

  Future<bool> isBluetoothEnabled() async {
    return await FlutterBluePlus.adapterState.first == BluetoothAdapterState.on;
  }

  Future<void> startScan({List<TrustedDevice>? trustedDevices}) async {
    if (_isScanning) return;
    
    final hasPermissions = await requestPermissions();
    if (!hasPermissions) throw Exception('Bluetooth permissions denied');

    final isEnabled = await isBluetoothEnabled();
    if (!isEnabled) throw Exception('Bluetooth is disabled');

    if (trustedDevices != null) {
      _trustedDevices.clear();
      for (final device in trustedDevices) {
        _trustedDevices[device.id] = device;
      }
    }

    _isScanning = true;
    
    FlutterBluePlus.scanResults.listen((results) {
      _scanResultsController.add(results);
    });

    await FlutterBluePlus.startScan(
      withServices: [Guid(sharedSecretServiceUuid)],
      continuousUpdates: true,
      androidScanMode: AndroidScanMode.lowLatency,
    );
  }

  Future<void> stopScan() async {
    _isScanning = false;
    await FlutterBluePlus.stopScan();
  }

  List<TrustedDevice> processScanResults(List<ScanResult> results) {
    final devices = <TrustedDevice>[];
    
    for (final result in results) {
      final deviceId = result.device.remoteId.str;
      if (!_trustedDevices.containsKey(deviceId)) continue;
      
      final rssi = result.rssi;
      final status = rssi >= _rssiThreshold ? DeviceStatus.inRange : DeviceStatus.outOfRange;
      
      devices.add(_trustedDevices[deviceId]!.copyWith(
        status: status,
        rssi: rssi,
        distanceLabel: TrustedDevice.getDistanceLabel(rssi),
      ));
    }
    
    devices.sort((a, b) {
      if (a.status == DeviceStatus.inRange && b.status != DeviceStatus.inRange) return -1;
      if (a.status != DeviceStatus.inRange && b.status == DeviceStatus.inRange) return 1;
      return (b.rssi ?? -100).compareTo(a.rssi ?? -100);
    });
    
    return devices;
  }

  bool verifyRotatingUuid(String? advertisedUuid, String deviceId) {
    if (advertisedUuid == null) return false;
    final expectedUuid = CryptoService.computeSessionUuid(deviceId);
    return advertisedUuid == expectedUuid;
  }

  Future<void> writeCharacteristic({
    required TrustedDevice device,
    required String serviceUuid,
    required String characteristicUuid,
    required Uint8List value,
  }) async {
    final bluetoothDevice = BluetoothDevice.fromId(device.id);
    final services = await bluetoothDevice.discoverServices();
    
    for (final service in services) {
      if (service.uuid.str != serviceUuid) continue;
      for (final char in service.characteristics) {
        if (char.uuid.str == characteristicUuid) {
          final chunks = _chunkData(value, 512);
          for (final chunk in chunks) {
            await char.write(chunk, withoutResponse: false);
          }
          return;
        }
      }
    }
    throw Exception('Characteristic not found');
  }

  Future<Uint8List> readCharacteristic({
    required TrustedDevice device,
    required String serviceUuid,
    required String characteristicUuid,
  }) async {
    final bluetoothDevice = BluetoothDevice.fromId(device.id);
    final services = await bluetoothDevice.discoverServices();
    
    for (final service in services) {
      if (service.uuid.str != serviceUuid) continue;
      for (final char in service.characteristics) {
        if (char.uuid.str == characteristicUuid) {
          final value = await char.read();
          return Uint8List.fromList(value);
        }
      }
    }
    throw Exception('Characteristic not found');
  }

  List<Uint8List> _chunkData(Uint8List data, int chunkSize) {
    final chunks = <Uint8List>[];
    for (int i = 0; i < data.length; i += chunkSize) {
      final end = (i + chunkSize < data.length) ? i + chunkSize : data.length;
      chunks.add(Uint8List.sublistView(data, i, end));
    }
    return chunks;
  }

  void dispose() {
    _scanResultsController.close();
  }
}
