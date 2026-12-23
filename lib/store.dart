import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

const kMaxHistory = 40;

class HistItem {
  final String id, kind, user, src;
  final String? duration, path;
  final int ts, size;
  HistItem({
    required this.id,
    required this.kind,
    required this.user,
    required this.src,
    this.duration,
    this.path,
    required this.ts,
    required this.size,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'kind': kind,
        'user': user,
        'src': src,
        'duration': duration,
        'path': path,
        'ts': ts,
        'size': size,
      };

  factory HistItem.fromJson(Map<String, dynamic> j) => HistItem(
        id: j['id'],
        kind: j['kind'],
        user: j['user'] ?? '',
        src: j['src'] ?? '',
        duration: j['duration'],
        path: j['path'],
        ts: j['ts'] ?? 0,
        size: j['size'] ?? 0,
      );
}

class AppStore extends ChangeNotifier {
  List<HistItem> items = [];
  bool autosave = true;
  bool isDark = false;
  late SharedPreferences _p;
  late Directory dir;

  static Future<AppStore> load() async {
    final s = AppStore();
    s._p = await SharedPreferences.getInstance();
    final docs = await getApplicationDocumentsDirectory();
    s.dir = Directory('${docs.path}/history');
    await s.dir.create(recursive: true);
    s.autosave = s._p.getBool('autosave') ?? true;
    s.isDark = s._p.getBool('isDark') ?? false;
    final raw = s._p.getString('hist');
    if (raw != null) {
      try {
        s.items = (jsonDecode(raw) as List)
            .map((e) => HistItem.fromJson(Map<String, dynamic>.from(e)))
            .toList();
      } catch (_) {}
    }
    return s;
  }

  Future<void> _saveHist() async {
    await _p.setString('hist', jsonEncode(items.map((e) => e.toJson()).toList()));
    notifyListeners();
  }

  Future<void> setAutosave(bool v) async {
    autosave = v;
    await _p.setBool('autosave', v);
    notifyListeners();
  }

  Future<void> setDark(bool v) async {
    isDark = v;
    await _p.setBool('isDark', v);
    notifyListeners();
  }

  Future<void> _rm(HistItem it) async {
    if (it.path != null) {
      try {
        await File(it.path!).delete();
      } catch (_) {}
    }
  }

  Future<void> add(HistItem it, File file) async {
    final ext = file.path.split('.').last;
    final dest = '${dir.path}/${it.id}.$ext';
    await file.copy(dest);
    final item = HistItem(
      id: it.id,
      kind: it.kind,
      user: it.user,
      src: it.src,
      duration: it.duration,
      path: dest,
      ts: it.ts,
      size: it.size,
    );
    items.removeWhere((e) => e.id == item.id && e.kind == item.kind);
    items.insert(0, item);
    while (items.length > kMaxHistory) {
      final old = items.removeLast();
      await _rm(old);
    }
    await _saveHist();
  }

  Future<void> remove(HistItem it) async {
    items.removeWhere((e) => e.id == it.id && e.kind == it.kind && e.ts == it.ts);
    await _rm(it);
    await _saveHist();
  }

  Future<void> clear() async {
    for (final it in List.of(items)) {
      await _rm(it);
    }
    items.clear();
    await _saveHist();
  }
}
