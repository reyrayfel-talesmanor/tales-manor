import 'package:flutter/material.dart';

import '../core/theme.dart';
import '../state/app_state.dart';
import '../widgets/story_cover.dart';
import 'story_detail_screen.dart';

class SearchScreen extends StatefulWidget {
  final AppState state;
  const SearchScreen({super.key, required this.state});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final _controller = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.state,
      builder: (context, _) => _buildContent(context),
    );
  }

  Widget _buildContent(BuildContext context) {
    final results = widget.state.search(_query);
    return Scaffold(
      appBar: AppBar(title: Text(widget.state.strings.t('searchTitle'))),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
            child: TextField(
              controller: _controller,
              autofocus: true,
              style: ManorTheme.body(size: 15, color: ManorColors.ivory),
              onChanged: (v) => setState(() => _query = v),
              decoration: InputDecoration(
                hintText: widget.state.strings.t('searchHint'),
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _query.isEmpty
                    ? null
                    : IconButton(
                        icon: const Icon(Icons.close, size: 20),
                        onPressed: () {
                          _controller.clear();
                          setState(() => _query = '');
                        },
                      ),
              ),
            ),
          ),
          Expanded(
            child: results.isEmpty
                ? Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.search_off, size: 44, color: ManorColors.muted),
                        const SizedBox(height: 12),
                        Text(widget.state.strings.t('searchEmpty'), style: ManorTheme.body(color: ManorColors.muted)),
                      ],
                    ),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
                    itemCount: results.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 10),
                    itemBuilder: (context, i) {
                      final story = results[i];
                      return GestureDetector(
                        onTap: () => Navigator.of(context).push(
                          MaterialPageRoute(builder: (_) => StoryDetailScreen(state: widget.state, story: story)),
                        ),
                        child: Row(
                          children: [
                            StoryCover(story: story, width: 48, height: 66, radius: 8, showTitle: false),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(story.title, style: ManorTheme.display(size: 17)),
                                  const SizedBox(height: 2),
                                  Text(
                                    '${widget.state.strings.genre(story.genre)} · ${story.author}',
                                    style: ManorTheme.body(size: 12, color: ManorColors.muted),
                                  ),
                                ],
                              ),
                            ),
                            const Icon(Icons.chevron_right, color: ManorColors.muted),
                          ],
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
