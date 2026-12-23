import 'dart:convert';
import 'dart:io';
import 'package:dio/dio.dart';
import 'package:flutter_file_dialog/flutter_file_dialog.dart';
import 'package:gal/gal.dart';
import 'package:path_provider/path_provider.dart';

const kHost = 'https://www.tikwm.com';
const kUA = 'Mozilla/5.0 (Linux; Android 15) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/124.0 Mobile Safari/537.36';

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

  factory TikInfo.fromTikwm(Map<String, dynamic> d, String src, bool hd) {
    List<String> urls(List<dynamic> v) => [
          for (final e in v)
            if (e != null && '$e'.isNotEmpty) '$e'.startsWith('/') ? '$kHost$e' : '$e'
        ];
    String n(dynamic v) {
      final x = num.tryParse('$v') ?? 0;
      if (x >= 1000000) return '${(x / 1000000).toStringAsFixed(1)}M';
      return x >= 1000 ? '${(x / 1000).toStringAsFixed(1)}K' : '$x';
    }

    final img = urls((d['images'] as List?) ?? []);
    final photo = img.isNotEmpty;
    final sec = int.tryParse('${d['duration']}') ?? 0;
    return TikInfo(
      username: '${(d['author'] as Map?)?['unique_id'] ?? ''}',
      views: n(d['play_count']), likes: n(d['digg_count']),
      comments: n(d['comment_count']), shares: n(d['share_count']),
      type: photo ? 'photo' : 'video',
      duration: photo || sec == 0 ? null : '${sec ~/ 60}:${(sec % 60).toString().padLeft(2, '0')}',
      nowm: photo ? [] : urls(hd ? [d['hdplay'], d['play']] : [d['play'], d['hdplay']]),
      wm: photo ? [] : urls([d['wmplay']]),
      mp3: urls([d['music']]),
      slides: [for (var i = 0; i < img.length; i++) Slide(i + 1, img[i])],
      src: src,
    );
  }
}

final _dio = Dio(BaseOptions(
  connectTimeout: Duration(seconds: 25),
  receiveTimeout: Duration(seconds: 90),
  headers: {'User-Agent': kUA},
));

class Api {
  static Future<TikInfo> info(String link, {bool hd = true}) async {
    try {
      final r = await _dio.post('$kHost/api/',
          data: {'url': link, 'hd': '1'}, options: Options(contentType: Headers.formUrlEncodedContentType));
      final j = r.data is String ? jsonDecode(r.data) : r.data;
      if (j is! Map || j['code'] != 0 || j['data'] is! Map) {
        throw Exception((j is Map ? j['msg'] : null) ?? 'Respons tidak valid');
      }
      return TikInfo.fromTikwm(Map<String, dynamic>.from(j['data']), link, hd);
    } on DioException catch (e) {
      throw Exception(e.response != null ? 'Server error (${e.response!.statusCode})' : 'Tidak ada koneksi');
    }
  }

  static Future<File> fetchFile(List<String> urls, {required String name, void Function(double p)? onProgress}) async {
    final tmp = await getTemporaryDirectory();
    final path = '${tmp.path}/$name';
    for (final u in urls) {
      try {
        await _dio.download(u, path, onReceiveProgress: (r, total) => onProgress?.call(total > 0 ? r / total : -1));
        final f = File(path);
        if (await f.length() > 3000) return f;
      } catch (_) {}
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
