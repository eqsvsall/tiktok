import 'dart:io';
import 'package:dio/dio.dart';
import 'package:flutter_file_dialog/flutter_file_dialog.dart';
import 'package:gal/gal.dart';
import 'package:path_provider/path_provider.dart';

const kUA =
    'Mozilla/5.0 (Linux; Android 15) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/130.0.6723.86 Mobile Safari/537.36';

const kExt = {'mp4': 'mp4', 'mp4wm': 'mp4', 'mp3': 'mp3', 'img': 'jpg'};

class Slide {
  final int index;
  final String url;
  Slide(this.index, this.url);
}

class TikInfo {
  final String username, views, likes, comments, shares, type, title;
  final String? duration, cover, avatar;
  final List<String> nowm, wm, mp3;
  final List<Slide> slides;
  final String src;

  TikInfo({
    required this.username,
    required this.views,
    required this.likes,
    required this.comments,
    required this.shares,
    required this.type,
    required this.title,
    required this.duration,
    required this.cover,
    required this.avatar,
    required this.nowm,
    required this.wm,
    required this.mp3,
    required this.slides,
    required this.src,
  });

  factory TikInfo.fromTikwm(Map<String, dynamic> d, String src) {
    final author = (d['author'] as Map?) ?? {};
    final images = (d['images'] as List?) ?? [];
    final isSlide = images.isNotEmpty;

    final nowm = <String>[];
    final wm = <String>[];
    final mp3 = <String>[];

    final hd = d['hdplay']?.toString();
    final play = d['play']?.toString();
    final wmplay = d['wmplay']?.toString();
    final music = d['music']?.toString() ??
        (d['music_info'] is Map ? (d['music_info'] as Map)['play']?.toString() : null);

    if (hd != null && hd.isNotEmpty) nowm.add(hd);
    if (play != null && play.isNotEmpty && play != hd) nowm.add(play);
    if (nowm.isEmpty && play != null && play.isNotEmpty) nowm.add(play);
    if (wmplay != null && wmplay.isNotEmpty) wm.add(wmplay);
    if (music != null && music.isNotEmpty) mp3.add(music);

    final slides = <Slide>[];
    for (var i = 0; i < images.length; i++) {
      final u = images[i]?.toString();
      if (u != null && u.isNotEmpty) slides.add(Slide(i + 1, u));
    }

    String fmt(dynamic n) {
      final v = int.tryParse('$n') ?? 0;
      if (v >= 1000000) return '${(v / 1000000).toStringAsFixed(1)}M';
      if (v >= 1000) return '${(v / 1000).toStringAsFixed(1)}K';
      return '$v';
    }

    final dur = d['duration'];
    String? durationStr;
    if (dur != null) {
      final sec = int.tryParse('$dur') ?? 0;
      if (sec > 0) {
        final m = sec ~/ 60;
        final s = sec % 60;
        durationStr = m > 0 ? '$m:${s.toString().padLeft(2, '0')}' : '0:${s.toString().padLeft(2, '0')}';
      }
    }

    return TikInfo(
      username: (author['unique_id'] ?? author['nickname'] ?? '').toString(),
      views: fmt(d['play_count']),
      likes: fmt(d['digg_count']),
      comments: fmt(d['comment_count']),
      shares: fmt(d['share_count']),
      type: isSlide ? 'slideshow' : 'video',
      title: (d['title'] ?? '').toString(),
      duration: durationStr,
      cover: d['cover']?.toString(),
      avatar: author['avatar']?.toString(),
      nowm: nowm,
      wm: wm,
      mp3: mp3,
      slides: slides,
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
      final form = {'url': link, 'hd': '1'};
      final r = await _dio.post(
        'https://www.tikwm.com/api/',
        data: form,
        options: Options(
          contentType: Headers.formUrlEncodedContentType,
          headers: {
            'User-Agent': kUA,
            'Accept': 'application/json',
          },
        ),
      );
      final j = r.data;
      if (j is! Map) throw Exception('Respons tidak valid');
      final code = j['code'];
      if (code != 0 && code != '0') {
        throw Exception((j['msg'] ?? 'Gagal mengambil data').toString());
      }
      final data = j['data'];
      if (data is! Map) throw Exception('Data kosong');
      return TikInfo.fromTikwm(Map<String, dynamic>.from(data), link);
    } on DioException catch (e) {
      final d = e.response?.data;
      if (d is Map && d['msg'] != null) throw Exception('${d['msg']}');
      throw Exception(e.response != null
          ? 'Server error (${e.response!.statusCode})'
          : 'Tidak ada koneksi');
    }
  }

  static Future<File> fetchFile(
    List<String> urls, {
    required String name,
    void Function(double p)? onProgress,
  }) async {
    final tmp = await getTemporaryDirectory();
    final path = '${tmp.path}/$name';
    Object? lastErr;
    for (final u in urls) {
      try {
        await _dio.download(
          u,
          path,
          onReceiveProgress: (r, total) => onProgress?.call(total > 0 ? r / total : -1),
          options: Options(headers: {
            'User-Agent': kUA,
            'Referer': 'https://www.tiktok.com/',
          }),
        );
        final f = File(path);
        final len = await f.length();
        if (len > 3000) return f;
        final head = await f.openRead(0, 1).first;
        if (len > 0 && head.isNotEmpty && head.first != 0x7B && head.first != 0x3C) {
          return f;
        }
      } catch (e) {
        lastErr = e;
      }
    }
    throw Exception(
        lastErr?.toString().replaceFirst('Exception: ', '') ?? 'Gagal mengunduh');
  }

  static Future<bool> saveToDevice(String kind, File f, String name) async {
    if (kind == 'mp3') {
      final r = await FlutterFileDialog.saveFile(
        params: SaveFileDialogParams(sourceFilePath: f.path, fileName: name),
      );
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
