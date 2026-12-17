part of '../novel_detail_page.dart';

extension _NovelDetailBodyPart on _NovelDetailPageState {
  /// 宽屏左右分栏：左侧轻小说信息 + 简介 + 操作按钮，右侧分卷目录。
  /// 横屏手机/窗口与 iPad 竖屏使用同一断点规则，见
  /// `comicDetailUsesTwoPane`；窄屏维持单列滚动。
  Widget _buildBody(NovelBook book) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final size = MediaQuery.sizeOf(context);
    final infoSlivers = _buildInfoSlivers(cs, tt, book);
    final volumeSlivers = _buildVolumeSlivers();

    if (!comicDetailUsesTwoPane(size)) {
      return RefreshIndicator(
        onRefresh: _refresh,
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [...infoSlivers, ...volumeSlivers],
        ),
      );
    }

    final leftWidth = comicDetailInfoPaneWidth(size);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(
          width: leftWidth,
          child: RefreshIndicator(
            onRefresh: _refresh,
            child: CustomScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              slivers: [
                ...infoSlivers,
                const SliverPadding(padding: EdgeInsets.only(bottom: 16)),
              ],
            ),
          ),
        ),
        VerticalDivider(
          width: 1,
          thickness: 1,
          color: cs.outlineVariant.withValues(alpha: 0.6),
        ),
        Expanded(
          child: RefreshIndicator(
            onRefresh: _refresh,
            child: CustomScrollView(slivers: volumeSlivers),
          ),
        ),
      ],
    );
  }
}
