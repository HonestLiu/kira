import 'dart:ui' show Size;

/// 列表页的宽屏（平板 / 横屏 / 桌面窗口）布局约定。
///
/// 内容宽度钳制在 [maxContentWidth] 以内、两侧留白居中；
/// 可用宽度达到 [wideBreakpoint] 后卡片最大宽度放大到 [wideCardExtent]
/// （与首页 `_mangaHomeCardMaxExtent` 规则一致），避免大屏一排挤满小卡片。
class ScreenLayout {
  const ScreenLayout._();

  static const maxContentWidth = 1200.0;

  /// 达到该宽度后使用双列设置/书签布局与较大的封面卡片。
  ///
  /// 侧栏会占用约 72dp，因此阈值按「分支内容区」而不是整个窗口计算：
  /// iPad 竖屏扣除侧栏后仍能进入宽屏布局。
  static const wideBreakpoint = 640.0;

  /// 宽度达到该值后，主导航由底部导航切换为侧边 NavigationRail。
  static const navigationRailBreakpoint = 600.0;

  /// 表单、通知、缓存等阅读型页面的最大内容宽度。
  static const formMaxContentWidth = 840.0;

  static const compactCardExtent = 130.0;
  static const wideCardExtent = 150.0;

  static bool useNavigationRail(Size size) =>
      size.width >= navigationRailBreakpoint;

  static double contentWidth(double screenWidth) =>
      screenWidth.clamp(0.0, maxContentWidth);

  /// 内容区两侧水平留白（含 16 的基础内边距）。
  ///
  /// [maxWidth] 可用于表单等不需要铺到 1200 的页面；窗口足够宽时，
  /// 内容会居中并限制在该宽度内。
  static double horizontalPadding(
    double screenWidth, {
    double maxWidth = maxContentWidth,
    double basePadding = 16,
  }) {
    final cappedWidth = screenWidth.clamp(0.0, maxWidth);
    return (screenWidth - cappedWidth) / 2 + basePadding;
  }

  static double cardExtent(double screenWidth) =>
      contentWidth(screenWidth) >= wideBreakpoint
      ? wideCardExtent
      : compactCardExtent;

  /// 宽屏双列：把 [count] 个条目按 [weightOf] 估算的高度贪心装箱成两列，
  /// 返回两列的索引列表（各自保持原有先后顺序）。
  ///
  /// 按行配对会让同一行里矮的卡片下方留白，独立分列则只受两列总高差影响，
  /// 装箱时始终放入当前较矮的一列，可把总高差压到最小。
  static (List<int>, List<int>) splitTwoColumns(
    int count,
    int Function(int index) weightOf,
  ) {
    final left = <int>[];
    final right = <int>[];
    var leftWeight = 0;
    var rightWeight = 0;
    for (var index = 0; index < count; index++) {
      final weight = weightOf(index);
      if (leftWeight <= rightWeight) {
        left.add(index);
        leftWeight += weight;
      } else {
        right.add(index);
        rightWeight += weight;
      }
    }
    return (left, right);
  }
}
