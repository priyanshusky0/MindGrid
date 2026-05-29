import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../core/theme/app_theme.dart';
import '../../domain/engine/puzzle_state.dart';

/// Renders the puzzle as an animated grid of tiles.
///
/// Each tile is positioned absolutely (via [Positioned]) inside a [Stack]
/// using its tile *value* as a stable key. This is the trick that gives us
/// smooth slide animations for free: the same widget identity moves to a
/// new position when the state updates, and the wrapping [AnimatedPositioned]
/// interpolates between layouts.
class PuzzleBoard extends StatelessWidget {
  const PuzzleBoard({
    super.key,
    required this.state,
    required this.onTileTap,
    this.hintTileIndex,
    this.disabled = false,
  });

  final PuzzleState state;
  final void Function(int tileIndex) onTileTap;
  final int? hintTileIndex;
  final bool disabled;

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: 1,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final n = state.size;
          final boardSize = constraints.biggest.shortestSide;
          const gap = 6.0;
          final tileSize = (boardSize - gap * (n + 1)) / n;
          final isDark = Theme.of(context).brightness == Brightness.dark;

          return Container(
            decoration: BoxDecoration(
              color: isDark
                  ? Colors.black.withValues(alpha: 0.28)
                  : Colors.white.withValues(alpha: 0.45),
              borderRadius: BorderRadius.circular(26),
              border: Border.all(
                color: isDark
                    ? Colors.white.withValues(alpha: 0.06)
                    : Colors.white.withValues(alpha: 0.6),
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: isDark ? 0.35 : 0.07),
                  blurRadius: 28,
                  offset: const Offset(0, 16),
                ),
              ],
            ),
            padding: const EdgeInsets.all(gap),
            child: Stack(
              children: [
                for (var i = 0; i < state.tiles.length; i++)
                  if (state.tiles[i] != 0)
                    AnimatedPositioned(
                      key: ValueKey('tile-${state.tiles[i]}'),
                      duration: const Duration(milliseconds: 220),
                      curve: Curves.easeOutCubic,
                      left: (i % n) * (tileSize + gap),
                      top: (i ~/ n) * (tileSize + gap),
                      width: tileSize,
                      height: tileSize,
                      child: _TileWidget(
                        value: state.tiles[i],
                        boardSize: n,
                        size: tileSize,
                        isHinted: hintTileIndex == i,
                        onTap: disabled ? null : () => onTileTap(i),
                      ),
                    ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _TileWidget extends StatelessWidget {
  const _TileWidget({
    required this.value,
    required this.boardSize,
    required this.size,
    required this.isHinted,
    required this.onTap,
  });

  final int value;
  final int boardSize;
  final double size;
  final bool isHinted;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final palette = AppColors.tilePalette;
    final base = palette[(value - 1) % palette.length];
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final inGoalPosition = _inGoalPosition(value, boardSize);

    final gradient = LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [
        Color.lerp(base, Colors.white, 0.24)!,
        base,
        Color.lerp(base, Colors.black, isDark ? 0.34 : 0.18)!,
      ],
      stops: const [0.0, 0.45, 1.0],
    );

    return AnimatedScale(
      duration: const Duration(milliseconds: 200),
      curve: Curves.easeOutBack,
      scale: isHinted ? 1.05 : 1.0,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: onTap,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            decoration: BoxDecoration(
              gradient: gradient,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: isHinted
                    ? Colors.white
                    : (inGoalPosition
                        ? Colors.white.withValues(alpha: 0.4)
                        : Colors.white.withValues(alpha: 0.18)),
                width: isHinted ? 2.4 : 1.0,
              ),
              boxShadow: [
                // Coloured drop shadow keyed to the tile's own hue for depth.
                BoxShadow(
                  color: base.withValues(alpha: isHinted ? 0.30 : 0.28),
                  blurRadius: 12,
                  offset: const Offset(0, 7),
                ),
                // Jade halo on the AI-suggested tile.
                if (isHinted)
                  BoxShadow(
                    color: AppColors.jade.withValues(alpha: 0.75),
                    blurRadius: 26,
                    spreadRadius: 1,
                  ),
              ],
            ),
            alignment: Alignment.center,
            child: Text(
              '$value',
              style: GoogleFonts.outfit(
                fontSize: size * 0.38,
                fontWeight: FontWeight.w700,
                color: Colors.white,
                letterSpacing: -0.5,
                shadows: const [
                  Shadow(
                    color: Color(0x4D000000),
                    offset: Offset(0, 2),
                    blurRadius: 4,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  // Tile `k` belongs at flat index `k-1` — i.e. row (k-1) ~/ n, col (k-1) % n.
  bool _inGoalPosition(int value, int n) {
    // We don't actually know the tile's *current* position from inside the
    // widget — that's intentionally not threaded through, because the
    // animation transform changes that constantly. The outer board could
    // pass an `inGoalPosition` flag if we wanted strict colouring, but the
    // hinted border is the visually important cue, so we return false here
    // and let the hint flag drive the highlight.
    return false;
  }
}
