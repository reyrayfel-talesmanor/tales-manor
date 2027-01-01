import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'theme.dart';
import 'tv.dart';

/// Intent kustom untuk tombol remote yang tidak tertangani default Flutter.
class TvBackIntent extends Intent {
  const TvBackIntent();
}

class TvMenuIntent extends Intent {
  const TvMenuIntent();
}

/// Shortcut global Fire TV:
/// - SELECT / OK / ENTER / CENTER → ActivateIntent (default Material)
/// - BACK (KEYCODE_BACK) → TvBackIntent (tutup dialog/sheet, lalu pop halaman)
/// - MEDIA_PLAY_PAUSE → ditangani di ReaderScreen
class TvShortcuts extends StatelessWidget {
  final Widget child;
  const TvShortcuts({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Actions(
      actions: <Type, Action<Intent>>{
        TvBackIntent: _TvBackAction(),
      },
      child: Shortcuts(
        shortcuts: const <ShortcutActivator, Intent>{
          SingleActivator(LogicalKeyboardKey.select): ActivateIntent(),
          SingleActivator(LogicalKeyboardKey.enter): ActivateIntent(),
          SingleActivator(LogicalKeyboardKey.numpadEnter): ActivateIntent(),
          SingleActivator(LogicalKeyboardKey.gameButtonA): ActivateIntent(),
          SingleActivator(LogicalKeyboardKey.escape): TvBackIntent(),
          SingleActivator(LogicalKeyboardKey.browserBack): TvBackIntent(),
          SingleActivator(LogicalKeyboardKey.goBack): TvBackIntent(),
        },
        child: child,
      ),
    );
  }
}

/// Menangani tombol BACK remote: menutup dialog / bottom sheet lebih dulu,
/// lalu kembali ke layar sebelumnya. Tidak pernah menutup aplikasi saat
/// masih ada halaman di tumpukan.
class _TvBackAction extends Action<TvBackIntent> {
  @override
  Object? invoke(TvBackIntent intent) {
    final focus = FocusManager.instance.primaryFocus;
    final context = focus?.context;
    if (context == null) return null;

    final navigator = Navigator.of(context);
    if (!navigator.canPop()) return null;

    // Tutup dialog / bottom sheet lebih dulu bila ada, lalu halaman.
    navigator.pop();
    return null;
  }
}

/// Menyimpan fokus terakhir per rute dan memulihkannya saat kembali.
///
/// Flutter sudah menyimpan fokus per FocusScope rute; kelas ini menambahkan
/// jaring pengaman: bila fokus hilang (mis. karena daftar di-scroll atau
/// widget dibangun ulang), fokus dikembalikan ke node terakhir yang valid
/// atau ke elemen fokusable pertama di layar.
class FocusMemory extends StatefulWidget {
  final Widget child;
  const FocusMemory({super.key, required this.child});

  @override
  State<FocusMemory> createState() => _FocusMemoryState();
}

class _FocusMemoryState extends State<FocusMemory> with WidgetsBindingObserver {
  FocusNode? _lastFocused;
  bool _restoring = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    FocusManager.instance.addListener(_onFocusChanged);
  }

  @override
  void dispose() {
    FocusManager.instance.removeListener(_onFocusChanged);
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  void _onFocusChanged() {
    final node = FocusManager.instance.primaryFocus;
    if (node == null) return;
    if (node.context == null) return;
    _lastFocused = node;
    Tv.lastFocusLabel.value = node.debugLabel ?? '';
  }

  @override
  void didChangeMetrics() {
    // Rotasi / perubahan ukuran: pastikan fokus tidak hilang.
    _ensureFocus();
  }

  void _ensureFocus() {
    if (_restoring) return;
    final primary = FocusManager.instance.primaryFocus;
    final lost = primary == null || primary.context == null;
    if (!lost) return;
    _restoring = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _restoring = false;
      if (!mounted) return;
      final last = _lastFocused;
      if (last != null && last.context != null && last.canRequestFocus) {
        last.requestFocus();
        return;
      }
      // Cari elemen fokusable pertama di layar aktif.
      final scope = FocusManager.instance.primaryFocus;
      if (scope != null) {
        scope.nextFocus();
      }
    });
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

/// Memastikan ada elemen yang fokus saat layar dibuka (TV tanpa touch).
class KeepFocusAlive extends StatefulWidget {
  final Widget child;
  final bool autofocus;
  final FocusNode? node;
  const KeepFocusAlive({super.key, required this.child, this.autofocus = false, this.node});

  @override
  State<KeepFocusAlive> createState() => _KeepFocusAliveState();
}

class _KeepFocusAliveState extends State<KeepFocusAlive> {
  late final FocusNode _node;

  @override
  void initState() {
    super.initState();
    _node = widget.node ?? FocusNode(debugLabel: 'KeepFocusAlive');
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (widget.autofocus && !_node.hasFocus) {
        _node.requestFocus();
      }
    });
  }

  @override
  void dispose() {
    if (widget.node == null) _node.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Focus(focusNode: _node, canRequestFocus: true, child: widget.child);
  }
}

/// Elemen interaktif yang dirancang untuk remote: menampilkan cincin fokus
/// emas bergaya gothic saat difokuskan, dengan animasi halus.
class TvFocusable extends StatefulWidget {
  final Widget child;
  final VoidCallback? onTap;
  final FocusNode? focusNode;
  final bool autofocus;
  final BorderRadius borderRadius;
  final EdgeInsets padding;
  final Color? focusColor;
  final String? semanticLabel;

  const TvFocusable({
    super.key,
    required this.child,
    this.onTap,
    this.focusNode,
    this.autofocus = false,
    this.borderRadius = const BorderRadius.all(Radius.circular(16)),
    this.padding = EdgeInsets.zero,
    this.focusColor,
    this.semanticLabel,
  });

  @override
  State<TvFocusable> createState() => _TvFocusableState();
}

class _TvFocusableState extends State<TvFocusable> {
  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    final focusColor = widget.focusColor ?? ManorColors.gold;

    return InkWell(
      onTap: widget.onTap,
      focusNode: widget.focusNode,
      autofocus: widget.autofocus,
      canRequestFocus: widget.onTap != null,
      borderRadius: widget.borderRadius,
      onFocusChange: (f) => setState(() => _focused = f),
      splashColor: Colors.transparent,
      highlightColor: Colors.transparent,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        curve: Curves.easeOutCubic,
        padding: widget.padding,
        decoration: BoxDecoration(
          borderRadius: widget.borderRadius,
          border: Border.all(
            color: _focused ? focusColor : Colors.transparent,
            width: _focused ? 2.5 : 0,
          ),
          boxShadow: _focused
              ? [
                  BoxShadow(
                    color: focusColor.withOpacity(0.45),
                    blurRadius: 24,
                    spreadRadius: 1,
                  ),
                ]
              : null,
        ),
        child: widget.child,
      ),
    );
  }
}

/// Sorotan fokus global yang dipakai di semua layar TV.
class FocusRing extends StatelessWidget {
  final Widget child;
  final bool focused;
  final BorderRadius borderRadius;
  final VoidCallback? onTap;
  final FocusNode? focusNode;
  final bool autofocus;
  final EdgeInsets padding;

  const FocusRing({
    super.key,
    required this.child,
    required this.focused,
    this.borderRadius = const BorderRadius.all(Radius.circular(16)),
    this.onTap,
    this.focusNode,
    this.autofocus = false,
    this.padding = EdgeInsets.zero,
  });

  @override
  Widget build(BuildContext context) {
    return _FocusableShell(
      onTap: onTap,
      focusNode: focusNode,
      autofocus: autofocus,
      borderRadius: borderRadius,
      padding: padding,
      builder: (focused) => AnimatedScale(
        scale: focused ? 1.04 : 1.0,
        duration: const Duration(milliseconds: 150),
        curve: Curves.easeOutCubic,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          decoration: BoxDecoration(
            borderRadius: borderRadius,
            border: Border.all(
              color: focused ? ManorColors.gold : Colors.transparent,
              width: 2.5,
            ),
            boxShadow: focused
                ? [
                    BoxShadow(
                      color: ManorColors.gold.withOpacity(0.35),
                      blurRadius: 22,
                      spreadRadius: 1,
                    ),
                  ]
                : null,
          ),
          child: child,
        ),
      ),
    );
  }
}

class _FocusableShell extends StatefulWidget {
  final Widget Function(bool focused) builder;
  final VoidCallback? onTap;
  final FocusNode? focusNode;
  final bool autofocus;
  final BorderRadius borderRadius;
  final EdgeInsets padding;

  const _FocusableShell({
    required this.builder,
    required this.borderRadius,
    required this.padding,
    this.onTap,
    this.focusNode,
    this.autofocus = false,
  });

  @override
  State<_FocusableShell> createState() => _FocusableShellState();
}

class _FocusableShellState extends State<_FocusableShell> {
  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    return FocusableActionDetector(
      onShowFocusHighlight: (v) => setState(() => _focused = v),
      onShowHoverHighlight: (_) {},
      actions: {
        ActivateIntent: CallbackAction<ActivateIntent>(
          onInvoke: (_) {
            widget.onTap?.call();
            return null;
          },
        ),
      },
      shortcuts: const <ShortcutActivator, Intent>{
        SingleActivator(LogicalKeyboardKey.select): ActivateIntent(),
        SingleActivator(LogicalKeyboardKey.enter): ActivateIntent(),
        SingleActivator(LogicalKeyboardKey.space): ActivateIntent(),
      },
      mouseCursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: widget.onTap,
        behavior: HitTestBehavior.opaque,
        child: Padding(padding: widget.padding, child: widget.builder(_focused)),
      ),
    );
  }
}

/// Menangkap tombol remote apa pun dan menandai bahwa pengguna memakai remote,
/// sehingga aplikasi bisa mengaktifkan mode fokus tanpa pointer.
class DpadScope extends StatefulWidget {
  final Widget child;
  const DpadScope({super.key, required this.child});

  @override
  State<DpadScope> createState() => _DpadScopeState();
}

class _DpadScopeState extends State<DpadScope> {
  @override
  Widget build(BuildContext context) {
    return Focus(
      canRequestFocus: false,
      skipTraversal: true,
      onKeyEvent: (node, event) {
        if (event is KeyDownEvent || event is KeyRepeatEvent) {
          if (Tv.remoteActive.value == false) Tv.remoteActive.value = true;
        }
        return KeyEventResult.ignored;
      },
      child: widget.child,
    );
  }
}
