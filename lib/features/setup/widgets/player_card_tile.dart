import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';

/// Animated editable player card displayed in the Game Setup roster.
class PlayerCardTile extends StatefulWidget {
  const PlayerCardTile({
    super.key,
    required this.index,
    required this.name,
    required this.palette,
    required this.onChanged,
  });

  final int index;
  final String name;
  final AppPalette palette;
  final ValueChanged<String> onChanged;

  @override
  State<PlayerCardTile> createState() => _PlayerCardTileState();
}

class _PlayerCardTileState extends State<PlayerCardTile> {
  late final TextEditingController _controller;
  late final FocusNode _focusNode;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.name);
    _focusNode = FocusNode()..addListener(_handleFocusChange);
  }

  void _handleFocusChange() {
    if (mounted) {
      setState(() {});
    }
  }

  @override
  void didUpdateWidget(covariant PlayerCardTile oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.name != _controller.text) {
      _controller.value = TextEditingValue(
        text: widget.name,
        selection: TextSelection.collapsed(offset: widget.name.length),
      );
    }
  }

  @override
  void dispose() {
    _focusNode.removeListener(_handleFocusChange);
    _focusNode.dispose();
    _controller.dispose();
    super.dispose();
  }

  Color _avatarColor(AppPalette palette, int index) {
    final List<Color> accents = <Color>[
      palette.primary,
      palette.secondary,
      palette.accentPink,
      palette.crewGreen,
      palette.warningAmber,
    ];
    return accents[index % accents.length];
  }

  void _focusAndSelectAll() {
    _focusNode.requestFocus();
    _controller.selection = TextSelection(
      baseOffset: 0,
      extentOffset: _controller.text.length,
    );
  }

  void _clearName() {
    _controller.clear();
    widget.onChanged('');
    _focusNode.requestFocus();
  }

  @override
  Widget build(BuildContext context) {
    final Color accent = _avatarColor(widget.palette, widget.index);
    final bool isFocused = _focusNode.hasFocus;
    final bool showClear = isFocused && _controller.text.isNotEmpty;

    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0.92, end: 1.0),
      duration: Duration(milliseconds: 220 + (widget.index * 25).clamp(0, 200)),
      curve: Curves.easeOutCubic,
      builder: (BuildContext context, double scale, Widget? child) {
        return Transform.scale(scale: scale, child: child);
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: widget.palette.surfaceElevated.withValues(alpha: 0.65),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: isFocused ? accent : accent.withValues(alpha: 0.35),
            width: isFocused ? 1.5 : 1,
          ),
        ),
        child: Row(
          children: <Widget>[
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: accent.withValues(alpha: 0.2),
                border: Border.all(color: accent, width: 1.4),
              ),
              child: Center(
                child: Text(
                  '${widget.index + 1}',
                  style: Theme.of(
                    context,
                  ).textTheme.labelLarge?.copyWith(color: accent, fontSize: 13),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: TextField(
                controller: _controller,
                focusNode: _focusNode,
                onChanged: widget.onChanged,
                textInputAction: TextInputAction.next,
                maxLength: 18,
                style: Theme.of(context).textTheme.titleMedium,
                decoration: InputDecoration(
                  counterText: '',
                  isDense: true,
                  filled: false,
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(vertical: 6),
                  hintText: 'Player ${widget.index + 1}',
                ),
              ),
            ),
            IconButton(
              tooltip: showClear ? 'Clear name' : 'Edit name',
              onPressed: showClear ? _clearName : _focusAndSelectAll,
              icon: Icon(
                showClear ? LucideIcons.x : LucideIcons.pencil,
                size: 16,
                color: isFocused
                    ? widget.palette.textPrimary
                    : widget.palette.textSecondary,
              ),
              visualDensity: VisualDensity.compact,
            ),
          ],
        ),
      ),
    );
  }
}
