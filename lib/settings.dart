import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'store.dart';
import 'theme.dart';
import 'widgets.dart';

class SettingsPage extends StatelessWidget {
  final AppStore store;
  const SettingsPage(this.store, {super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final top = MediaQuery.of(context).padding.top;
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        return ListView(
          physics: const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics()),
          padding: EdgeInsets.fromLTRB(20, top + 16, 20, 120),
          children: [
            Text('Setelan', style: Theme.of(context).textTheme.displayLarge?.copyWith(fontSize: 28)),
            const SizedBox(height: 8),
            Text('Personalisasi aplikasi', style: Theme.of(context).textTheme.bodyMedium),
            const SizedBox(height: 24),

            // Appearance
            GlassCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Tampilan', style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 16),
                  _row(
                    context,
                    icon: store.isDark ? Icons.dark_mode_rounded : Icons.light_mode_rounded,
                    title: 'Mode gelap',
                    subtitle: store.isDark ? 'Tema gelap aktif' : 'Tema terang aktif',
                    trailing: GlassToggle(store.isDark, (v) => store.setDark(v)),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),

            // Downloads
            GlassCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Unduhan', style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 16),
                  _row(
                    context,
                    icon: Icons.save_alt_rounded,
                    title: 'Simpan ke riwayat',
                    subtitle: 'Otomatis simpan file setelah unduh',
                    trailing: GlassToggle(store.autosave, (v) => store.setAutosave(v)),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),

            // About
            GlassCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Tentang', style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 12),
                  Text(
                    'TiktokDL adalah tools gratis untuk menyimpan video TikTok tanpa watermark, mengambil audio sebagai MP3, dan menyimpan foto dari post slideshow.',
                    style: TextStyle(color: c.muted, fontSize: 14, height: 1.45),
                  ),
                  const SizedBox(height: 14),
                  for (final t in [
                    'MP4 tanpa watermark (HD)',
                    'MP3 audio dari video',
                    'Foto slideshow satu per satu',
                    'Riwayat lokal tanpa akun',
                  ])
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Row(
                        children: [
                          Icon(Icons.check_circle_rounded, size: 18, color: c.success),
                          const SizedBox(width: 10),
                          Expanded(child: Text(t, style: TextStyle(color: c.ink, fontSize: 14))),
                        ],
                      ),
                    ),
                  const SizedBox(height: 8),
                  Divider(color: c.border),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Text('Versi', style: TextStyle(color: c.muted, fontSize: 14)),
                      const Spacer(),
                      Text('3.0.0', style: TextStyle(fontWeight: FontWeight.w600, color: c.ink, fontSize: 14)),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),

            GlassCard(
              onTap: () => launchUrl(Uri.parse('https://www.tiktok.com'), mode: LaunchMode.externalApplication),
              child: Row(
                children: [
                  Icon(Icons.public_rounded, color: c.primary),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Buka TikTok', style: TextStyle(fontWeight: FontWeight.w600, color: c.ink)),
                        Text('tiktok.com', style: TextStyle(color: c.muted, fontSize: 13)),
                      ],
                    ),
                  ),
                  Icon(Icons.chevron_right_rounded, color: c.muted),
                ],
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _row(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String subtitle,
    required Widget trailing,
  }) {
    final c = context.c;
    return Row(
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: c.primarySoft,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: c.primary, size: 20),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: TextStyle(fontWeight: FontWeight.w600, color: c.ink, fontSize: 15)),
              Text(subtitle, style: TextStyle(color: c.muted, fontSize: 12)),
            ],
          ),
        ),
        trailing,
      ],
    );
  }
}
