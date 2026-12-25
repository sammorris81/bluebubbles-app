import 'dart:math';

/// Sizing rules for the pinned chat grid that don't depend on Flutter, so they can be unit tested.
class PinnedChatsLayout {
  /// Horizontal padding of the grid's pages (8 each side).
  static const double pageHPadding = 16.0;

  /// Horizontal overhead per tile: margins (4+4) + padding (8+8) + extra gap.
  static const double tileHOverhead = 30.0;

  /// The largest a pin's avatar gets.
  static const double maxAvatar = 120.0;

  /// The smallest a pin's avatar gets before the grid drops a column (web).
  static const double minAvatar = 64.0;

  /// A pin's avatar size for [colCount] columns across [maxWidth].
  static double avatarSize(double maxWidth, int colCount) =>
      min((maxWidth - pageHPadding - colCount * tileHOverhead) / colCount, maxAvatar);

  /// How many pins fit in a row across [maxWidth], from 1 up to [maxColumns], keeping each avatar at least
  /// [minAvatar] wide. Like iMessage, a narrower list wraps its pins onto more rows rather than shrinking them.
  static int fitColumns(double maxWidth, int maxColumns) {
    final int fit = ((maxWidth - pageHPadding) / (minAvatar + tileHOverhead)).floor();
    return fit.clamp(1, max(1, maxColumns));
  }

  /// The left inset that centers row [row] of a page holding [count] pins in rows of [colCount], each pin
  /// [tileWidth] wide, across [pageWidth]. A part-filled last row is centered on its own.
  static double rowInset({
    required int row,
    required int count,
    required int colCount,
    required double tileWidth,
    required double pageWidth,
  }) {
    final int inRow = min(colCount, count - row * colCount);
    if (inRow <= 0) return 0;
    return max(0, (pageWidth - inRow * tileWidth) / 2);
  }
}
