import 'package:bluebubbles/app/layouts/conversation_list/widgets/pinned_chats_layout.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('fitColumns', () {
    test('keeps the setting when the list is wide', () {
      expect(PinnedChatsLayout.fitColumns(400, 3), 3);
      expect(PinnedChatsLayout.fitColumns(1000, 3), 3);
    });

    test('drops to 2 then 1 column as the list narrows', () {
      // 3 columns need 16 + 3 * (64 + 30) = 298
      expect(PinnedChatsLayout.fitColumns(298, 3), 3);
      expect(PinnedChatsLayout.fitColumns(297, 3), 2);
      // 2 columns need 16 + 2 * 94 = 204
      expect(PinnedChatsLayout.fitColumns(204, 3), 2);
      expect(PinnedChatsLayout.fitColumns(203, 3), 1);
      expect(PinnedChatsLayout.fitColumns(50, 3), 1);
    });

    test('never shows less than one column', () {
      expect(PinnedChatsLayout.fitColumns(400, 0), 1);
    });
  });

  group('rowInset', () {
    test('centers a part-filled last row on its own', () {
      // 3 pins in rows of 2, tiles 100 wide on a 260 page: the full row starts at 30, the lone pin at 80
      expect(PinnedChatsLayout.rowInset(row: 0, count: 3, colCount: 2, tileWidth: 100, pageWidth: 260), 30);
      expect(PinnedChatsLayout.rowInset(row: 1, count: 3, colCount: 2, tileWidth: 100, pageWidth: 260), 80);
    });

    test('is never negative', () {
      expect(PinnedChatsLayout.rowInset(row: 0, count: 3, colCount: 3, tileWidth: 100, pageWidth: 250), 0);
    });
  });
}
