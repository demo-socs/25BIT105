import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'connectivity_service.dart';

enum SyncStatus { idle, syncing, synced, offline }

class DatabaseService extends ChangeNotifier {
  DatabaseService._internal();
  static final DatabaseService instance = DatabaseService._internal();

  Map<String, dynamic> _store = {};
  bool _initialized = false;
  int _pendingChanges = 0;
  DateTime? _lastSyncedAt;
  SyncStatus _syncStatus = SyncStatus.idle;

  bool get isInitialized => _initialized;
  int get pendingChanges => _pendingChanges;
  DateTime? get lastSyncedAt => _lastSyncedAt;
  SyncStatus get syncStatus => _syncStatus;

  File _resolveDbFile() {
    final baseDir = Directory('${Directory.systemTemp.path}${Platform.pathSeparator}capora_db');
    if (!baseDir.existsSync()) {
      baseDir.createSync(recursive: true);
    }
    return File('${baseDir.path}${Platform.pathSeparator}capora_store.json');
  }

  Future<void> init() async {
    if (_initialized) return;
    try {
      final file = _resolveDbFile();
      if (await file.exists()) {
        final raw = await file.readAsString();
        if (raw.trim().isNotEmpty) {
          final decoded = jsonDecode(raw);
          if (decoded is Map<String, dynamic>) {
            _store = decoded;
          }
        }
      }
    } catch (_) {
      _store = {};
    }
    _initialized = true;
    notifyListeners();
  }

  List<Map<String, dynamic>> readTable(String table) {
    final raw = _store[table];
    if (raw is List) {
      return raw.whereType<Map<String, dynamic>>().toList();
    }
    return [];
  }

  Future<void> writeTable(
    String table,
    List<Map<String, dynamic>> rows, {
    bool queueSync = true,
  }) async {
    _store[table] = rows;
    if (queueSync) {
      _pendingChanges++;
    }
    try {
      final file = _resolveDbFile();
      await file.writeAsString(jsonEncode(_store), flush: true);
    } catch (_) {
      // Keep in-memory store updated even if storage is read-only.
    }
    notifyListeners();
  }

  Future<bool> synchronize() async {
    _syncStatus = SyncStatus.syncing;
    notifyListeners();

    final online = await ConnectivityService.instance.checkConnectivity();
    if (!online) {
      _syncStatus = SyncStatus.offline;
      notifyListeners();
      return false;
    }

    _pendingChanges = 0;
    _lastSyncedAt = DateTime.now();
    _store['_meta'] = {'lastSyncedAt': _lastSyncedAt!.toIso8601String()};
    try {
      final file = _resolveDbFile();
      await file.writeAsString(jsonEncode(_store), flush: true);
    } catch (_) {}

    _syncStatus = SyncStatus.synced;
    notifyListeners();
    return true;
  }

  Future<void> clearAll() async {
    _store.clear();
    _pendingChanges = 0;
    _syncStatus = SyncStatus.idle;
    try {
      final file = _resolveDbFile();
      if (await file.exists()) {
        await file.delete();
      }
    } catch (_) {}
    notifyListeners();
  }
}
