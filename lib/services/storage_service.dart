import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:sqflite_sqlcipher/sqflite.dart';
import 'package:path/path.dart';
import '../models/models.dart';

class SecureStorageService {
  static const FlutterSecureStorage _secureStorage = FlutterSecureStorage(
    aOptions: AndroidOptions(encryptedSharedPreferences: true),
    iOptions: IOSOptions(accessibility: KeychainAccessibility.first_unlock_this_device),
  );

  static Future<void> writeShardA(String fileId, String value) async {
    await _secureStorage.write(key: 'shard_a_$fileId', value: value);
  }

  static Future<String?> readShardA(String fileId) async {
    return await _secureStorage.read(key: 'shard_a_$fileId');
  }

  static Future<void> deleteShardA(String fileId) async {
    await _secureStorage.delete(key: 'shard_a_$fileId');
  }

  static Future<void> deleteAllShardAKeys() async {
    final all = await _secureStorage.readAll();
    for (final key in all.keys.where((k) => k.startsWith('shard_a_'))) {
      await _secureStorage.delete(key: key);
    }
  }

  static Future<void> writeDeviceId(String deviceId) async {
    await _secureStorage.write(key: 'device_id', value: deviceId);
  }

  static Future<String?> readDeviceId() async {
    return await _secureStorage.read(key: 'device_id');
  }

  static Future<String> getOrCreateDeviceId() async {
    var id = await readDeviceId();
    if (id == null) {
      id = 'SS:${List.generate(15, (_) => _randomHexByte()).join(':')}';
      await writeDeviceId(id);
    }
    return id;
  }

  static String _randomHexByte() {
    final code = DateTime.now().millisecondsSinceEpoch % 256;
    return code.toRadixString(16).padLeft(2, '0').toUpperCase();
  }
}

class DatabaseService {
  static Database? _database;
  static const String _dbPassword = 'SharedSecret_Secure_DB_Key_v1';

  static Future<Database> get database async {
    _database ??= await _initDatabase();
    return _database!;
  }

  static Future<Database> _initDatabase() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'shared_secret.db');

    return await openDatabase(
      path,
      password: _dbPassword,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE files (
            id TEXT PRIMARY KEY,
            filename TEXT NOT NULL,
            mime_type TEXT NOT NULL,
            size_bytes INTEGER NOT NULL,
            created_at INTEGER NOT NULL,
            status TEXT NOT NULL,
            ciphertext BLOB NOT NULL,
            iv BLOB NOT NULL,
            mac BLOB NOT NULL,
            partner_device_id TEXT,
            partner_device_name TEXT,
            shard_a_label TEXT,
            shard_b_label TEXT
          )
        ''');

        await db.execute('''
          CREATE TABLE trusted_devices (
            id TEXT PRIMARY KEY,
            name TEXT NOT NULL,
            crypto_id TEXT NOT NULL,
            linked_at INTEGER NOT NULL
          )
        ''');

        await db.execute('''
          CREATE TABLE audit_log (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            timestamp INTEGER NOT NULL,
            event_type TEXT NOT NULL,
            file_id TEXT,
            partner_device_id TEXT,
            success INTEGER NOT NULL,
            details TEXT
          )
        ''');
      },
    );
  }

  static Future<void> insertFile(SecretFile file, Uint8List ciphertext, Uint8List iv, Uint8List mac) async {
    final db = await database;
    await db.insert('files', {
      'id': file.id,
      'filename': file.filename,
      'mime_type': file.type.toString(),
      'size_bytes': file.sizeBytes,
      'created_at': file.createdAt.millisecondsSinceEpoch,
      'status': file.status.toString().split('.').last,
      'ciphertext': ciphertext,
      'iv': iv,
      'mac': mac,
      'partner_device_id': file.partnerDeviceId,
      'partner_device_name': file.partnerDeviceName,
      'shard_a_label': file.shardALabel,
      'shard_b_label': file.shardBLabel,
    });
  }

  static Future<List<SecretFile>> getFiles({FileStatus? status}) async {
    final db = await database;
    final where = status != null ? 'status = ?' : null;
    final whereArgs = status != null ? [status.toString().split('.').last] : null;
    
    final maps = await db.query('files', where: where, whereArgs: whereArgs);
    
    return maps.map((map) => SecretFile(
      id: map['id'] as String,
      filename: map['filename'] as String,
      type: _parseFileType(map['mime_type'] as String),
      status: _parseFileStatus(map['status'] as String),
      sizeBytes: map['size_bytes'] as int,
      createdAt: DateTime.fromMillisecondsSinceEpoch(map['created_at'] as int),
      partnerDeviceId: map['partner_device_id'] as String?,
      partnerDeviceName: map['partner_device_name'] as String?,
      shardALabel: map['shard_a_label'] as String?,
      shardBLabel: map['shard_b_label'] as String?,
    )).toList();
  }

  static Future<SecretFile?> getFile(String fileId) async {
    final db = await database;
    final maps = await db.query('files', where: 'id = ?', whereArgs: [fileId]);
    
    if (maps.isEmpty) return null;
    
    final map = maps.first;
    return SecretFile(
      id: map['id'] as String,
      filename: map['filename'] as String,
      type: _parseFileType(map['mime_type'] as String),
      status: _parseFileStatus(map['status'] as String),
      sizeBytes: map['size_bytes'] as int,
      createdAt: DateTime.fromMillisecondsSinceEpoch(map['created_at'] as int),
      partnerDeviceId: map['partner_device_id'] as String?,
      partnerDeviceName: map['partner_device_name'] as String?,
      shardALabel: map['shard_a_label'] as String?,
      shardBLabel: map['shard_b_label'] as String?,
    );
  }

  static Future<Map<String, dynamic>?> getFileData(String fileId) async {
    final db = await database;
    final maps = await db.query('files', where: 'id = ?', whereArgs: [fileId]);
    if (maps.isEmpty) return null;
    return maps.first;
  }

  static Future<void> deleteFile(String fileId) async {
    final db = await database;
    await db.delete('files', where: 'id = ?', whereArgs: [fileId]);
  }

  static Future<void> deleteAllFiles() async {
    final db = await database;
    await db.delete('files');
  }

  static Future<void> updateFileStatus(String fileId, FileStatus status) async {
    final db = await database;
    await db.update('files', {'status': status.toString().split('.').last}, where: 'id = ?', whereArgs: [fileId]);
  }

  static Future<void> insertTrustedDevice(TrustedDevice device) async {
    final db = await database;
    await db.insert('trusted_devices', {
      'id': device.id,
      'name': device.name,
      'crypto_id': device.cryptoId,
      'linked_at': device.linkedAt.millisecondsSinceEpoch,
    });
  }

  static Future<List<TrustedDevice>> getTrustedDevices() async {
    final db = await database;
    final maps = await db.query('trusted_devices');
    
    return maps.map((map) => TrustedDevice(
      id: map['id'] as String,
      name: map['name'] as String,
      cryptoId: map['crypto_id'] as String,
      linkedAt: DateTime.fromMillisecondsSinceEpoch(map['linked_at'] as int),
    )).toList();
  }

  static Future<void> deleteTrustedDevice(String deviceId) async {
    final db = await database;
    await db.delete('trusted_devices', where: 'id = ?', whereArgs: [deviceId]);
  }

  static Future<void> logAuditEvent({
    required String eventType,
    String? fileId,
    String? partnerDeviceId,
    required bool success,
    String? details,
  }) async {
    final db = await database;
    await db.insert('audit_log', {
      'timestamp': DateTime.now().millisecondsSinceEpoch,
      'event_type': eventType,
      'file_id': fileId,
      'partner_device_id': partnerDeviceId,
      'success': success ? 1 : 0,
      'details': details,
    });
  }

  static Future<List<Map<String, dynamic>>> getAuditLog() async {
    final db = await database;
    return await db.query('audit_log', orderBy: 'timestamp DESC');
  }

  static Future<void> clearAuditLog() async {
    final db = await database;
    await db.delete('audit_log');
  }

  static FileType _parseFileType(String str) {
    switch (str) {
      case 'FileType.image': return FileType.image;
      case 'FileType.document': return FileType.document;
      case 'FileType.video': return FileType.video;
      case 'FileType.audio': return FileType.audio;
      case 'FileType.encrypted': return FileType.encrypted;
      default: return FileType.unknown;
    }
  }

  static FileStatus _parseFileStatus(String str) {
    switch (str) {
      case 'sharded': return FileStatus.sharded;
      case 'linked': return FileStatus.linked;
      case 'local': return FileStatus.local;
      default: return FileStatus.local;
    }
  }
}
