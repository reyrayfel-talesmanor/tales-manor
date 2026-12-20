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
          Text(state.strings.t('settings'), style: ManorTheme.display(size: 26)),
          const SizedBox(height: 4),
          Text(state.strings.t('settingsSubtitle'), style: ManorTheme.body(size: 13, color: ManorColors.muted)),
          const SizedBox(height: 22),

          _SectionLabel(state.strings.t('languageSection').toUpperCase()),
          _SettingCard(
            child: Row(
              children: [
                const Icon(Icons.language, color: ManorColors.goldSoft, size: 20),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    state.strings.t('language'),
                    style: ManorTheme.body(size: 15, color: ManorColors.ivory),
                  ),
                ),
                DropdownButton<String>(
                  value: state.language,
                  dropdownColor: ManorColors.charcoal,
                  underline: const SizedBox(),
                  style: ManorTheme.body(size: 13, color: ManorColors.goldSoft),
                  items: const [
                    DropdownMenuItem(
                      value: 'id',
                      child: Text('Indonesia'),
                    ),
                    DropdownMenuItem(
                      value: 'en',
                      child: Text('English'),
                    ),
                    DropdownMenuItem(
                      value: 'zh_CN',
                      child: Text('简体中文'),
                    ),
                  ],
                  onChanged: (value) {
                    if (value != null) state.setLanguage(value);
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 22),

          _SectionLabel(state.strings.t('readingAppearance').toUpperCase()),
          _SettingCard(
            child: Column(
              children: [
                Row(
                  children: [
                    const Icon(Icons.format_size, color: ManorColors.goldSoft, size: 20),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(state.strings.t('textSize'), style: ManorTheme.body(size: 15, color: ManorColors.ivory)),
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
                    state.language == 'en' ? 'Sample text: Night slowly falls over the Manor, and the corridor lights begin to whisper.' : state.language == 'zh_CN' ? '示例文本：夜幕缓缓降临庄园，走廊里的灯光开始低语。' : 'Contoh teks: Malam turun perlahan di atas Manor, dan lampu-lampu lorong mulai berbisik.',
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
                      Text(state.strings.t('darkMode'), style: ManorTheme.body(size: 15, color: ManorColors.ivory)),
                      const SizedBox(height: 2),
                      Text(
                        state.darkReading ? state.strings.t('darkModeDescription') : state.strings.t('sepiaDescription'),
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
          _SectionLabel(state.strings.t('about').toUpperCase()),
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
                  state.language == 'en'
                      ? 'A dark gothic story library. ${state.stories.length} original stories, ${state.stories.fold<int>(0, (s, e) => s + e.chapters.length)} chapters, 6 genres. All content is stored on your device and can be read offline.'
                      : state.language == 'zh_CN'
                          ? '一座黑暗哥特风格的故事图书馆。收录 ${state.stories.length} 个原创故事，${state.stories.fold<int>(0, (s, e) => s + e.chapters.length)} 个章节，6 种类型。所有内容均保存在设备上，无需联网即可阅读。'
                          : 'Perpustakaan cerita gothic gelap. ${state.stories.length} cerita orisinal, ${state.stories.fold<int>(0, (s, e) => s + e.chapters.length)} bab, 6 genre. Seluruh konten tersimpan di perangkat — dapat dibaca tanpa internet.',
                  style: ManorTheme.body(size: 13.5, color: ManorColors.softWhite, height: 1.55),
                ),
                const SizedBox(height: 10),
                Text(
                  '${state.language == 'en' ? 'Version' : state.language == 'zh_CN' ? '版本' : 'Versi'} 1.1.0',
                  style: ManorTheme.body(size: 12, color: ManorColors.muted),
                ),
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
