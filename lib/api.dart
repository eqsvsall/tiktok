import 'dart:io';
import 'package:dio/dio.dart';
import 'package:flutter_file_dialog/flutter_file_dialog.dart';
import 'package:gal/gal.dart';
import 'package:path_provider/path_provider.dart';

/// Backend (project Vercel kamu). Ganti kalau domainnya beda.
const kBase = 'https://tiktokdown.vercel.app';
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

  factory TikInfo.fromJson(Map<String, dynamic> j, String src) {
    List<String> l(dynamic v) => ((v as List?) ?? []).map((e) => e.toString()).toList();
    final d = (j['downloads'] as Map?) ?? {};
    return TikInfo(
      username: (j['username'] ?? '').toString(),
      views: '${j['views'] ?? 0}', likes: '${j['likes'] ?? 0}',
      comments: '${j['comments'] ?? 0}', shares: '${j['shares'] ?? 0}',
      type: (j['type'] ?? 'video').toString(),
      duration: j['duration']?.toString(),
      nowm: l(d['nowm']), wm: l(d['wm']), mp3: l(j['mp3']),
      slides: ((j['slides'] as List?) ?? [])
          .map((e) => Slide(int.tryParse('${e['index']}') ?? 0, '${e['url']}'))
          .toList(),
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
      final r = await _dio.get('$kBase/api/tiktok', queryParameters: {'url': link});
      final d = r.data;
      if (d is! Map || d['error'] != null) {
        throw Exception((d is Map ? (d['details'] ?? d['error']) : null) ?? 'Respons tidak valid');
      }
      return TikInfo.fromJson(Map<String, dynamic>.from(d), link);
    } on DioException catch (e) {
      final d = e.response?.data;
      if (d is Map && (d['details'] ?? d['error']) != null) throw Exception('${d['details'] ?? d['error']}');
      throw Exception(e.response != null ? 'Server error (${e.response!.statusCode})' : 'Tidak ada koneksi');
    }
  }

  /// Unduh ke folder temporary. Coba langsung ke CDN dulu, lalu lewat proxy Vercel (atau sebaliknya).
  static Future<File> fetchFile(List<String> urls,
      {required String name, required bool proxyFirst, void Function(double p)? onProgress}) async {
    final tmp = await getTemporaryDirectory();
    final path = '${tmp.path}/$name';
    for (final u in urls) {
      final proxy = '$kBase/api/dl?url=${Uri.encodeComponent(u)}&name=${Uri.encodeComponent(name)}';
      final tries = proxyFirst ? [proxy, u] : [u, proxy];
      for (final target in tries) {
        try {
          await _dio.download(
            target, path,
            onReceiveProgress: (r, total) => onProgress?.call(total > 0 ? r / total : -1),
            options: Options(headers: target == u ? {'User-Agent': kUA, 'Referer': 'https://savett.cc/'} : null),
          );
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
