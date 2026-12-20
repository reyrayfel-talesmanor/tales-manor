import 'package:flutter/material.dart';

import '../core/theme.dart';
import '../state/app_state.dart';

class SettingsScreen extends StatelessWidget {
  final AppState state;
  const SettingsScreen({super.key, required this.state});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: state,
      builder: (context, _) => _buildContent(context),
    );
  }

  Widget _buildContent(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
        children: [
          Text('Pengaturan', style: ManorTheme.display(size: 26)),
          const SizedBox(height: 4),
          Text('Sesuaikan pengalaman membaca Anda', style: ManorTheme.body(size: 13, color: ManorColors.muted)),
          const SizedBox(height: 22),

          _SectionLabel('TAMPILAN BACA'),
          _SettingCard(
            child: Column(
              children: [
                Row(
                  children: [
                    const Icon(Icons.format_size, color: ManorColors.goldSoft, size: 20),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text('Ukuran Teks', style: ManorTheme.body(size: 15, color: ManorColors.ivory)),
                    ),
                    Text(
                      '${state.fontSize.round()} pt',
                      style: ManorTheme.body(size: 13, color: ManorColors.goldSoft),
                    ),
                  ],
                ),
                Slider(
                  value: state.fontSize,
                  min: 14,
                  max: 28,
                  divisions: 14,
                  activeColor: ManorColors.gold,
                  inactiveColor: ManorColors.line,
                  onChanged: (v) => state.setFontSize(v),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: Text(
                    'Contoh teks: Malam turun perlahan di atas Manor, dan lampu-lampu lorong mulai berbisik.',
                    style: ManorTheme.body(size: state.fontSize, color: ManorColors.softWhite, height: 1.6),
                  ),
                ),
                const SizedBox(height: 8),
              ],
            ),
          ),
          const SizedBox(height: 12),
          _SettingCard(
            child: Row(
              children: [
                const Icon(Icons.dark_mode_outlined, color: ManorColors.goldSoft, size: 20),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Mode Baca Gelap', style: ManorTheme.body(size: 15, color: ManorColors.ivory)),
                      const SizedBox(height: 2),
                      Text(
                        state.darkReading ? 'Latar hitam pekat' : 'Latar kertas sepia',
                        style: ManorTheme.body(size: 12, color: ManorColors.muted),
                      ),
                    ],
                  ),
                ),
                Switch(
                  value: state.darkReading,
                  activeColor: ManorColors.gold,
                  onChanged: (v) => state.setDarkReading(v),
                ),
              ],
            ),
          ),

          const SizedBox(height: 22),
          _SectionLabel('IKLAN'),
          _SettingCard(
            child: Row(
              children: [
                const Icon(Icons.ads_click, color: ManorColors.goldSoft, size: 20),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Tampilkan Iklan', style: ManorTheme.body(size: 15, color: ManorColors.ivory)),
                      const SizedBox(height: 2),
                      Text(
                        'Banner & interstitial dengan frekuensi wajar',
                        style: ManorTheme.body(size: 12, color: ManorColors.muted),
                      ),
                    ],
                  ),
                ),
                Switch(
                  value: state.adsEnabled,
                  activeColor: ManorColors.gold,
                  onChanged: (v) => state.setAdsEnabled(v),
                ),
              ],
            ),
          ),

          const SizedBox(height: 22),
          _SectionLabel('TENTANG'),
          _SettingCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.auto_stories_outlined, color: ManorColors.gold, size: 22),
                    const SizedBox(width: 10),
                    Text('TALES MANOR', style: ManorTheme.display(size: 20)),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  'Perpustakaan cerita gothic gelap. ${state.stories.length} cerita orisinal, '
                  '${state.stories.fold<int>(0, (s, e) => s + e.chapters.length)} bab, 6 genre. '
                  'Seluruh konten tersimpan di perangkat — dapat dibaca tanpa internet.',
                  style: ManorTheme.body(size: 13.5, color: ManorColors.softWhite, height: 1.55),
                ),
                const SizedBox(height: 10),
                Text('Versi 1.1.0', style: ManorTheme.body(size: 12, color: ManorColors.muted)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  final String text;
  const _SectionLabel(this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8, left: 4),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 10.5,
          letterSpacing: 1.8,
          color: ManorColors.gold,
          fontFamily: 'EBGaramond',
        ),
      ),
    );
  }
}

class _SettingCard extends StatelessWidget {
  final Widget child;
  const _SettingCard({required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: ManorColors.charcoal,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: ManorColors.line),
      ),
      child: child,
    );
  }
}
