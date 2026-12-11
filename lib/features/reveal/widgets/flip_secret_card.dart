import 'dart:async';
import 'dart:math' as math;

import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../shared/widgets/neon_badge.dart';

/// 3D flipping secret card activated by pressing and holding.
class FlipSecretCard extends StatefulWidget {
  const FlipSecretCard({
    super.key,
    required this.palette,
    required this.playerName,
    required this.categoryLabel,
    required this.isImposter,
    required this.secretWord,
    required this.isRevealing,
    required this.hasRevealedOnce,
    required this.onRevealStart,
    required this.onRevealEnd,
  });

  final AppPalette palette;
  final String playerName;
  final String categoryLabel;
  final bool isImposter;
  final String? secretWord;
  final bool isRevealing;
  final bool hasRevealedOnce;
  final VoidCallback onRevealStart;
  final VoidCallback onRevealEnd;

  @override
  State<FlipSecretCard> createState() => _FlipSecretCardState();
}

class _FlipSecretCardState extends State<FlipSecretCard>
    with TickerProviderStateMixin {
  late final AnimationController _flipController;
  late final AnimationController _holdChargeController;
  Timer? _holdTimer;
  bool _holding = false;

  @override
  void initState() {
    super.initState();
    _flipController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 380),
    );
    _holdChargeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 240),
    );
  }

  @override
  void didUpdateWidget(covariant FlipSecretCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isRevealing && !oldWidget.isRevealing) {
      _flipController.forward();
    } else if (!widget.isRevealing && oldWidget.isRevealing) {
      _flipController.reverse();
    }
    if (widget.playerName != oldWidget.playerName) {
      _cancelHold();
      _flipController.reset();
    }
  }

  void _startHold() {
    if (_holding) {
      return;
    }
    _holding = true;
    _holdChargeController.forward(from: 0);
    _holdTimer?.cancel();
    _holdTimer = Timer(const Duration(milliseconds: 240), () {
      if (_holding && mounted) {
        widget.onRevealStart();
      }
    });
  }

  void _cancelHold() {
    if (!_holding && !widget.isRevealing) {
      return;
    }
    _holding = false;
    _holdTimer?.cancel();
    _holdChargeController.reverse();
    if (widget.isRevealing) {
      widget.onRevealEnd();
    }
  }

  @override
  void dispose() {
    _holdTimer?.cancel();
    _flipController.dispose();
    _holdChargeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Listener(
      behavior: HitTestBehavior.opaque,
      onPointerDown: (_) => _startHold(),
      onPointerUp: (_) => _cancelHold(),
      onPointerCancel: (_) => _cancelHold(),
      child: AnimatedBuilder(
        animation: Listenable.merge(<Listenable>[
          _flipController,
          _holdChargeController,
        ]),
        builder: (BuildContext context, Widget? _) {
          final double t = Curves.easeInOutBack
              .transform(_flipController.value)
              .clamp(0, 1);
          final double angle = t * math.pi;
          final bool showBack = angle > math.pi / 2;

          return Transform(
            alignment: Alignment.center,
            transform: Matrix4.identity()
              ..setEntry(3, 2, 0.0012)
              ..rotateY(angle),
            child: showBack
                ? Transform(
                    alignment: Alignment.center,
                    transform: Matrix4.identity()..rotateY(math.pi),
                    child: _CardBack(
                      palette: widget.palette,
                      categoryLabel: widget.categoryLabel,
                      isImposter: widget.isImposter,
                      secretWord: widget.secretWord,
                    ),
                  )
                : _CardFront(
                    palette: widget.palette,
                    playerName: widget.playerName,
                    hasRevealedOnce: widget.hasRevealedOnce,
                    holdProgress: _holdChargeController.value,
                  ),
          );
        },
      ),
    );
  }
}

class _CardFront extends StatelessWidget {
  const _CardFront({
    required this.palette,
    required this.playerName,
    required this.hasRevealedOnce,
    required this.holdProgress,
  });

  final AppPalette palette;
  final String playerName;
  final bool hasRevealedOnce;
  final double holdProgress;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: 340,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(30),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: <Color>[palette.surfaceElevated, palette.surface],
        ),
        border: Border.all(
          color: Color.lerp(
            palette.glassBorder,
            palette.secondary,
            holdProgress,
          )!,
          width: 1.6,
        ),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: palette.primary.withValues(alpha: 0.22 + 0.3 * holdProgress),
            blurRadius: 28 + 14 * holdProgress,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[
          Stack(
            alignment: Alignment.center,
            children: <Widget>[
              SizedBox(
                width: 96,
                height: 96,
                child: CircularProgressIndicator(
                  value: holdProgress > 0 ? holdProgress : 0,
                  strokeWidth: 4,
                  backgroundColor: palette.glassBorder,
                  valueColor: AlwaysStoppedAnimation<Color>(palette.secondary),
                ),
              ),
              Container(
                width: 78,
                height: 78,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: palette.primaryGradient,
                ),
                child: Icon(
                  LucideIcons.fingerprintPattern,
                  size: 38,
                  color: palette.textPrimary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          Text(
            'HOLD TO REVEAL',
            style: Theme.of(
              context,
            ).textTheme.headlineMedium?.copyWith(letterSpacing: 1.8),
          ),
          const SizedBox(height: 8),
          Text(
            hasRevealedOnce
                ? 'Word hidden safely. Hold again to double-check or pass.'
                : 'Make sure nobody else can see your screen, $playerName.',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
        ],
      ),
    );
  }
}

class _CardBack extends StatelessWidget {
  const _CardBack({
    required this.palette,
    required this.categoryLabel,
    required this.isImposter,
    required this.secretWord,
  });

  final AppPalette palette;
  final String categoryLabel;
  final bool isImposter;
  final String? secretWord;

  @override
  Widget build(BuildContext context) {
    final Color accent = isImposter ? palette.imposterRed : palette.crewGreen;

    return Container(
      width: double.infinity,
      height: 340,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(30),
        gradient: isImposter
            ? LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: <Color>[
                  palette.imposterRed.withValues(alpha: 0.3),
                  palette.surface,
                ],
              )
            : LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: <Color>[
                  palette.secondary.withValues(alpha: 0.25),
                  palette.surface,
                ],
              ),
        border: Border.all(color: accent, width: 2),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: accent.withValues(alpha: 0.38),
            blurRadius: 34,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[
          NeonBadge(
            label: categoryLabel.toUpperCase(),
            color: palette.secondary,
            icon: LucideIcons.tag,
          ),
          const SizedBox(height: 22),
          Icon(
            isImposter ? LucideIcons.venetianMask : LucideIcons.shieldCheck,
            size: 46,
            color: accent,
          ),
          const SizedBox(height: 16),
          Text(
            isImposter ? 'YOU ARE THE IMPOSTER' : 'SECRET WORD',
            textAlign: TextAlign.center,
            style: Theme.of(
              context,
            ).textTheme.labelLarge?.copyWith(color: accent, letterSpacing: 2),
          ),
          const SizedBox(height: 10),
          if (isImposter)
            Text(
              'You do not know the word.\nListen carefully & blend in!',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleLarge,
            )
          else
            Text(
              secretWord ?? '',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.displayMedium?.copyWith(
                color: palette.textPrimary,
                fontSize: 30,
              ),
            ),
          const SizedBox(height: 18),
          Text(
            'Release finger to hide',
            style: Theme.of(
              context,
            ).textTheme.bodyMedium?.copyWith(fontSize: 12),
          ),
        ],
      ),
    );
  }
}
