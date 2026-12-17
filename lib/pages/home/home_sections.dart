part of '../home_page.dart';

// ── Section & Card ──

/// 排行榜封面网格：按可用宽度计算列数，高度随行数增长。
///
/// 列数不能 clamp 到 items.length：否则条目少于预计列数时，实际列宽会
/// 变大，而高度若仍按原列数计算，就会出现封面拉伸后被裁切。
class _MangaPreviewGrid extends StatelessWidget {
  final List<Comic> items;
  final void Function(Comic, String) onTap;

  const _MangaPreviewGrid({required this.items, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final cardExtent = _mangaHomeCardMaxExtent(width);
        final columns = math.max(
          1,
          (width / (cardExtent + _mangaHomeCardSpacing)).ceil(),
        );
        final rows = (items.length / columns).ceil();
        final cardWidth =
            (width - _mangaHomeCardSpacing * (columns - 1)) / columns;
        final cardHeight = cardWidth / _mangaHomeCardAspectRatio;
        return SizedBox(
          height: rows * cardHeight + (rows - 1) * _mangaHomeCardSpacing,
          child: GridView.builder(
            primary: false,
            physics: const NeverScrollableScrollPhysics(),
            padding: EdgeInsets.zero,
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: columns,
              mainAxisExtent: cardHeight,
              mainAxisSpacing: _mangaHomeCardSpacing,
              crossAxisSpacing: _mangaHomeCardSpacing,
            ),
            itemCount: items.length,
            itemBuilder: (_, i) {
              final comic = items[i];
              final heroTagBase = ComicHeroTags.base(
                scope: 'home-ranking',
                pathWord: comic.pathWord,
                index: i,
              );
              return ComicCard(
                comic: comic,
                heroTagBase: heroTagBase,
                onTap: () => onTap(comic, heroTagBase),
              );
            },
          ),
        );
      },
    );
  }
}

/// 宽屏热门推荐：少量条目也能铺满一行的横向信息卡。
class _MangaRecommendationGrid extends StatelessWidget {
  final List<Comic> items;
  final void Function(Comic, String) onTap;

  const _MangaRecommendationGrid({required this.items, required this.onTap});

  static const _maxCardWidth = 320.0;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final columns = math.min(
          3,
          math.max(1, (width / (_maxCardWidth + _mangaHomeCardSpacing)).ceil()),
        );
        final rows = (items.length / columns).ceil();
        final textScale = MediaQuery.textScalerOf(context).scale(1);
        // 标题最多两行；大字号下依次隐藏简介/作者并增加卡片高度，避免溢出。
        final cardHeight = 156.0 + 60 * math.max(0.0, textScale - 1);
        return SizedBox(
          height: rows * cardHeight + (rows - 1) * _mangaHomeCardSpacing,
          child: GridView.builder(
            primary: false,
            physics: const NeverScrollableScrollPhysics(),
            padding: EdgeInsets.zero,
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: columns,
              mainAxisExtent: cardHeight,
              mainAxisSpacing: _mangaHomeCardSpacing,
              crossAxisSpacing: _mangaHomeCardSpacing,
            ),
            itemCount: items.length,
            itemBuilder: (_, i) {
              final comic = items[i];
              final heroTagBase = ComicHeroTags.base(
                scope: 'home-recommend',
                pathWord: comic.pathWord,
                index: i,
              );
              return _MangaRecommendationCard(
                key: ValueKey('home-recommendation-card-$i'),
                comic: comic,
                heroTagBase: heroTagBase,
                onTap: () => onTap(comic, heroTagBase),
              );
            },
          ),
        );
      },
    );
  }
}

class _MangaRecommendationCard extends StatelessWidget {
  final Comic comic;
  final String heroTagBase;
  final VoidCallback onTap;

  const _MangaRecommendationCard({
    super.key,
    required this.comic,
    required this.heroTagBase,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final textScale = MediaQuery.textScalerOf(context).scale(1);
    final authors = comic.authors.map((a) => a.name).where((n) => n.isNotEmpty);
    final showAuthors = textScale <= 1.3 && authors.isNotEmpty;
    final brief = comic.brief?.trim() ?? '';
    final showBrief = textScale <= 1.1 && brief.isNotEmpty;

    final cover = CoverBrightnessFilter(
      child: CoverImage(url: comic.cover, width: 96, height: double.infinity),
    );

    return GestureDetector(
      onTap: onTap,
      child: ComicCardSurface(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(
              width: 96,
              child: AppHero(
                tag: ComicHeroTags.cover(heroTagBase),
                createRectTween: ComicHeroTags.createRectTween,
                placeholderBuilder: (_, _, child) =>
                    SizedBox(width: 96, child: child),
                child: cover,
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(12, 12, 12, 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      comic.name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: tt.titleSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    if (showAuthors) ...[
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        authors.join(' / '),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: tt.bodySmall?.copyWith(
                          color: cs.onSurfaceVariant,
                        ),
                      ),
                    ],
                    if (showBrief) ...[
                      const SizedBox(height: AppSpacing.sm),
                      Expanded(
                        child: Text(
                          brief,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: tt.bodySmall?.copyWith(
                            color: cs.onSurfaceVariant,
                          ),
                        ),
                      ),
                    ] else
                      const Spacer(),
                    Row(
                      children: [
                        Icon(
                          Icons.local_fire_department,
                          size: AppIconSize.sm,
                          color: cs.primary,
                        ),
                        const SizedBox(width: 2),
                        Flexible(
                          child: Text(
                            ComicCard.formatPopular(comic.popular, l10n),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: tt.labelSmall?.copyWith(
                              color: cs.onSurfaceVariant,
                            ),
                          ),
                        ),
                        if (comic.datetimeUpdated != null) ...[
                          const SizedBox(width: AppSpacing.xs),
                          Flexible(
                            child: Text(
                              TimeFormat.relativeOf(
                                comic.datetimeUpdated!,
                                l10n,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: tt.labelSmall?.copyWith(
                                color: cs.onSurfaceVariant,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MangaSection extends StatelessWidget {
  final String title;
  final IconData icon;
  final double hp;
  final Widget child;
  final VoidCallback? onMore;

  const _MangaSection({
    required this.title,
    required this.icon,
    required this.hp,
    required this.child,
    this.onMore,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    return SliverToBoxAdapter(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(hp, 0, hp, 6),
            child: Row(
              children: [
                Icon(icon, size: 20, color: cs.primary),
                const SizedBox(width: 6),
                Text(
                  title,
                  style: tt.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                ),
                const Spacer(),
                if (onMore != null)
                  TextButton(
                    onPressed: onMore,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          l10n.moreButton,
                          style: TextStyle(color: cs.primary),
                        ),
                        Icon(Icons.chevron_right, size: 18, color: cs.primary),
                      ],
                    ),
                  ),
              ],
            ),
          ),
          child,
        ],
      ),
    );
  }
}
