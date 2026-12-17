import 'dart:ui' show Size;

import 'package:flutter_test/flutter_test.dart';
import 'package:kira/utils/screen_layout.dart';

void main() {
  group('ScreenLayout.useNavigationRail', () {
    test('宽度达到 600 即启用，不再要求宽大于高', () {
      expect(ScreenLayout.useNavigationRail(const Size(599, 900)), isFalse);
      expect(ScreenLayout.useNavigationRail(const Size(600, 900)), isTrue);
      expect(ScreenLayout.useNavigationRail(const Size(768, 1024)), isTrue);
    });
  });

  group('ScreenLayout.cardExtent', () {
    test('宽内容区使用 150 的封面上限', () {
      expect(ScreenLayout.cardExtent(639), 130);
      expect(ScreenLayout.cardExtent(640), 150);
      expect(ScreenLayout.cardExtent(1024), 150);
    });
  });

  group('ScreenLayout.horizontalPadding', () {
    test('窄屏保留基础内边距', () {
      expect(ScreenLayout.horizontalPadding(390), 16);
      expect(ScreenLayout.horizontalPadding(768), 16);
      expect(ScreenLayout.horizontalPadding(390, basePadding: 12), 12);
    });

    test('超宽窗口按最大内容宽度居中', () {
      // 1400 - 1200 的余量两侧平分，再加 16 基础内边距。
      expect(ScreenLayout.horizontalPadding(1400), 116);
      expect(ScreenLayout.horizontalPadding(1000, maxWidth: 840), 96);
      expect(
        ScreenLayout.horizontalPadding(1000, maxWidth: 900, basePadding: 12),
        62,
      );
    });
  });
}
