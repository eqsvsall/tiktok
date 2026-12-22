import 'dart:io';
import 'package:dio/dio.dart';
import 'package:flutter_file_dialog/flutter_file_dialog.dart';
import 'package:gal/gal.dart';
import 'package:path_provider/path_provider.dart';

/// Public tikwm.com API -- no backend of our own, the app talks to it directly.
const kTikwm = 'https://www.tikwm.com/api/';
const kTikwmReferer = 'https://www.tikwm.com/';
const kUA = 'Mozilla/5.0 (Linux; Android 13) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/124.0 Mobile Safari/537.36';

const kExt = {'mp4': 'mp4', 'mp4wm': 'mp4', 'mp3': 'mp3', 'img': 'jpg'};

class Slide {
  final int index;
  final String url;
  Slide(this.index, this.url);
}

class TikInfo {
  final String username, views, likes, comments, shares, type;
  final String? duration;
  final List<String> nowm, wm, mp3;
  final List<Slide> slides;
  final String src;
  TikInfo({
    required this.username, required this.views, required this.likes, required this.comments,
    required this.shares, required this.type, required this.duration, required this.nowm,
    required this.wm, required this.mp3, required this.slides, required this.src,
  });

  /// Parses one tikwm `data` object. Field names below are tikwm's own (play/wmplay/
  /// hdplay/music/images/author/...), kept entirely inside this file -- the rest of
  /// the app only ever sees the [TikInfo] shape above.
  factory TikInfo.fromJson(Map<String, dynamic> d, String src) {
    String s(dynamic v) => v == null ? '' : v.toString();
    final author = (d['author'] as Map?) ?? {};
    final images = ((d['images'] as List?) ?? []).map((e) => e.toString()).where((e) => e.isNotEmpty).toList();
    final isPhoto = images.isNotEmpty;
    final nowm = [d['hdplay'], d['play']].map(s).where((e) => e.isNotEmpty).toSet().toList();
    final wm = [d['wmplay']].map(s).where((e) => e.isNotEmpty).toList();
    final mp3 = [d['music']].map(s).where((e) => e.isNotEmpty).toList();
    final durSec = int.tryParse('${d['duration'] ?? ''}');
    return TikInfo(
      username: s(author['unique_id']).isNotEmpty ? '@${author['unique_id']}' : s(author['nickname']),
      views: s(d['play_count'] ?? 0), likes: s(d['digg_count'] ?? 0),
      comments: s(d['comment_count'] ?? 0), shares: s(d['share_count'] ?? 0),
      type: isPhoto ? 'photo' : 'video',
      duration: isPhoto ? null : (durSec != null && durSec > 0 ? '${durSec}s' : null),
      nowm: isPhoto ? [] : nowm, wm: isPhoto ? [] : wm, mp3: mp3,
      slides: images.asMap().entries.map((e) => Slide(e.key, e.value)).toList(),
      src: src,
    );
  }
}

final _dio = Dio(BaseOptions(
  connectTimeout: const Duration(seconds: 25),
  receiveTimeout: const Duration(seconds: 90),
  headers: {'User-Agent': kUA},
));

class Api {
  static Future<TikInfo> info(String link) async {
    try {
      final r = await _dio.post(
        kTikwm,
        data: FormData.fromMap({'url': link, 'hd': 1}),
        options: Options(headers: {'Referer': kTikwmReferer}),
      );
      final body = r.data;
      final j = body is Map ? body : null;
      if (j == null || j['code'] != 0 || j['data'] == null) {
        throw Exception((j?['msg'] ?? 'Link tidak valid atau video privat').toString());
      }
      return TikInfo.fromJson(Map<String, dynamic>.from(j['data'] as Map), link);
    } on DioException catch (e) {
      final d = e.response?.data;
      if (d is Map && d['msg'] != null) throw Exception('${d['msg']}');
      throw Exception(e.response != null ? 'Server tikwm error (${e.response!.statusCode})' : 'Tidak ada koneksi');
    }
  }

  /// Downloads straight from tikwm's own CDN (there's no proxy of ours any more).
  /// [withReferer] (bound to Settings' "download via server" toggle) flips whether
  /// the tikwm referer header is sent first or tried as the fallback -- some of
  /// tikwm's edge nodes want it, some reject it, so both orders are tried.
  static Future<File> fetchFile(List<String> urls,
      {required String name, required bool proxyFirst, void Function(double p)? onProgress}) async {
    final tmp = await getTemporaryDirectory();
    final path = '${tmp.path}/$name';
    final withReferer = Options(headers: {'User-Agent': kUA, 'Referer': kTikwmReferer});
    final plain = Options(headers: {'User-Agent': kUA});
    for (final u in urls) {
      for (final opt in proxyFirst ? [withReferer, plain] : [plain, withReferer]) {
        try {
          await _dio.download(u, path, onReceiveProgress: (r, total) => onProgress?.call(total > 0 ? r / total : -1), options: opt);
          final f = File(path);
          final len = await f.length();
          if (len > 3000) return f;
          final head = await f.openRead(0, 1).first;
          if (len > 0 && head.isNotEmpty && head.first != 0x7B && head.first != 0x3C) return f;
        } catch (_) {}
      }
    }
    throw Exception('Gagal mengunduh');
  }

  /// Video/foto -> galeri. mp3 -> dialog "simpan sebagai". Return false kalau dibatalkan.
  static Future<bool> saveToDevice(String kind, File f, String name) async {
    if (kind == 'mp3') {
      final r = await FlutterFileDialog.saveFile(params: SaveFileDialogParams(sourceFilePath: f.path, fileName: name));
      return r != null;
    }
    if (!await Gal.hasAccess()) {
      if (!await Gal.requestAccess()) throw Exception('Izin galeri ditolak');
    }
    if (kind == 'img') {
      await Gal.putImage(f.path);
    } else {
      await Gal.putVideo(f.path);
    }
    return true;
  }
}
