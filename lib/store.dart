import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'theme.dart';

const kMaxHistory = 40;

class HistItem {
  final String id, kind, user, src;
  final String? duration, path;
  final int ts, size;
  HistItem({required this.id, required this.kind, required this.user, required this.src,
      this.duration, this.path, required this.ts, required this.size});

  Map<String, dynamic> toJson() => {
        'id': id, 'kind': kind, 'user': user, 'src': src, 'duration': duration,
        'path': path, 'ts': ts, 'size': size,
      };
  factory HistItem.fromJson(Map<String, dynamic> j) => HistItem(
        id: j['id'], kind: j['kind'], user: j['user'] ?? '', src: j['src'] ?? '',
        duration: j['duration'], path: j['path'], ts: j['ts'] ?? 0, size: j['size'] ?? 0,
      );
}

class AppStore extends ChangeNotifier {
  List<HistItem> items = [];
  bool autosave = true;
  bool proxyFirst = false;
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
    s.proxyFirst = s._p.getBool('proxyFirst') ?? false;
    // white on first launch, as asked -- only loads true after the user flips it once
    s.isDark = s._p.getBool('isDark') ?? false;
    gIsDark.value = s.isDark;
    final raw = s._p.getString('hist');
    if (raw != null) {
      try {
        s.items = (jsonDecode(raw) as List).map((e) => HistItem.fromJson(Map<String, dynamic>.from(e))).toList();
      } catch (_) {}
    }
    return s;
  }

  Future<void> _save() async {
    await _p.setString('hist', jsonEncode(items.map((e) => e.toJson()).toList()));
    notifyListeners();
  }

  Future<void> setAutosave(bool v) async { autosave = v; await _p.setBool('autosave', v); notifyListeners(); }
  Future<void> setProxyFirst(bool v) async { proxyFirst = v; await _p.setBool('proxyFirst', v); notifyListeners(); }
  Future<void> setDark(bool v) async { isDark = v; gIsDark.value = v; await _p.setBool('isDark', v); notifyListeners(); }

  Future<void> _rm(HistItem it) async {
    if (it.path != null) { try { await File(it.path!).delete(); } catch (_) {} }
  }

  Future<void> add(HistItem it, File file) async {
    final ext = file.path.split('.').last;
    final dest = '${dir.path}/${it.id}.$ext';
    await file.copy(dest);
    final item = HistItem(id: it.id, kind: it.kind, user: it.user, src: it.src,
        duration: it.duration, path: dest, ts: it.ts, size: it.size);
    var l = [...items];
    if (item.kind != 'img') {
      for (final o in l.where((x) => x.src == item.src && x.kind == item.kind)) { await _rm(o); }
      l.removeWhere((x) => x.src == item.src && x.kind == item.kind);
    }
    l.insert(0, item);
    while (l.length > kMaxHistory) { await _rm(l.removeLast()); }
    items = l;
    await _save();
  }

  Future<void> remove(HistItem it) async { await _rm(it); items = items.where((x) => x.id != it.id).toList(); await _save(); }
  Future<void> clear() async { for (final o in items) { await _rm(o); } items = []; await _save(); }
}
