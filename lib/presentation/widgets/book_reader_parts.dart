import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../data/seed/edu_books_data.dart';
import '../../theme/nusantara_theme.dart';
import 'game_ui_widgets.dart';

/// Tactile red ribbon close button for the top-right corner of [BookReaderDialog].
class BookCloseButton extends StatelessWidget {
  final VoidCallback onTap;
  const BookCloseButton({super.key, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: 'Tutup Kitab',
      child: Semantics(
        button: true,
        label: 'Tutup Kitab',
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(10),
          child: SizedBox(
            width: 44,
            height: 44,
            child: Center(
              child: Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      NusantaraColors.ribbonRedLight,
                      NusantaraColors.ribbonRed,
                    ],
                  ),
                  borderRadius: BorderRadius.circular(9),
                  border: Border.all(
                    color: NusantaraColors.inkOutline,
                    width: 1.8,
                  ),
                  boxShadow: const [
                    BoxShadow(
                      color: NusantaraColors.ribbonRedDark,
                      offset: Offset(0, 2),
                    ),
                  ],
                ),
                child: const Icon(
                  LucideIcons.x,
                  size: 18,
                  color: NusantaraColors.textOnDark,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Shared parchment page container used by both wide spread and compact views.
class BookParchmentContainer extends StatelessWidget {
  final Widget child;
  const BookParchmentContainer({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            NusantaraColors.parchmentLight,
            NusantaraColors.parchmentBg,
            NusantaraColors.parchmentEdge,
          ],
        ),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: NusantaraColors.inkOutline, width: 2),
      ),
      child: child,
    );
  }
}

/// Chapter heading, paragraphs, and key takeaway bullets on a book page.
class BookTextLeaf extends StatelessWidget {
  final EduBookPage page;
  const BookTextLeaf({super.key, required this.page});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          page.title,
          style: const TextStyle(
            fontFamily: NusantaraTheme.displayFontFamily,
            fontSize: 17,
            fontWeight: FontWeight.w700,
            color: NusantaraColors.woodBorderDark,
          ),
        ),
        const SizedBox(height: 6),
        Container(
          height: 2,
          width: 56,
          decoration: BoxDecoration(
            color: NusantaraColors.ribbonRed,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(height: 8),
        for (final para in page.paragraphs) ...[
          Text(
            para,
            style: const TextStyle(
              color: NusantaraColors.textOnParchment,
              fontSize: 13,
              height: 1.48,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
        ],
        if (page.keyPoints.isNotEmpty) ...[
          const Text(
            'Poin Penting:',
            style: TextStyle(
              color: NusantaraColors.woodBorderDark,
              fontSize: 12,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 4),
          for (final point in page.keyPoints)
            Padding(
              padding: const EdgeInsets.only(bottom: 3),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Padding(
                    padding: EdgeInsets.only(top: 3),
                    child: Icon(
                      LucideIcons.sparkles,
                      size: 12,
                      color: NusantaraColors.ribbonRed,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      point,
                      style: const TextStyle(
                        color: NusantaraColors.textOnParchment,
                        fontSize: 12,
                        height: 1.38,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ],
    );
  }
}

/// Bottom page-number selector plus Previous and Next/Finish navigation buttons.
class BookNavigationFooter extends StatelessWidget {
  final int currentPage;
  final int pagesCount;
  final bool compact;
  final ValueChanged<int> onSelectPage;
  final VoidCallback onPrevious;
  final VoidCallback onNextOrFinish;

  const BookNavigationFooter({
    super.key,
    required this.currentPage,
    required this.pagesCount,
    required this.compact,
    required this.onSelectPage,
    required this.onPrevious,
    required this.onNextOrFinish,
  });

  @override
  Widget build(BuildContext context) {
    final isFirst = currentPage == 0;
    final isLast = currentPage == pagesCount - 1;

    final pageIndicator = Row(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(pagesCount, (i) {
        final active = i == currentPage;
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 3),
          child: InkWell(
            onTap: () => onSelectPage(i),
            borderRadius: BorderRadius.circular(8),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 160),
              width: active ? 28 : 24,
              height: 28,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: active
                    ? NusantaraColors.goldBright
                    : NusantaraColors.obsidianSurface,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: active
                      ? NusantaraColors.inkOutline
                      : NusantaraColors.woodInnerBevel,
                  width: 1.6,
                ),
              ),
              child: Text(
                '${i + 1}',
                style: TextStyle(
                  color: active
                      ? NusantaraColors.inkOutline
                      : NusantaraColors.textOnDark,
                  fontSize: 11.5,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
          ),
        );
      }),
    );

    final prevButton = TactileWoodButton(
      label: 'Sebelumnya',
      icon: LucideIcons.chevronLeft,
      tone: TactileButtonTone.wood,
      minHeight: 44,
      expanded: true,
      onPressed: isFirst ? null : onPrevious,
    );

    final nextButton = TactileWoodButton(
      label: isLast ? 'Selesai Baca' : 'Berikutnya',
      icon: isLast ? LucideIcons.check : LucideIcons.chevronRight,
      tone: isLast ? TactileButtonTone.emerald : TactileButtonTone.gold,
      minHeight: 44,
      expanded: true,
      onPressed: onNextOrFinish,
    );

    if (compact) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          pageIndicator,
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(child: prevButton),
              const SizedBox(width: 8),
              Expanded(child: nextButton),
            ],
          ),
        ],
      );
    }

    return Row(
      children: [
        SizedBox(width: 155, child: prevButton),
        Expanded(child: Center(child: pageIndicator)),
        SizedBox(width: 155, child: nextButton),
      ],
    );
  }
}

/// Red ribbon badge showing the current chapter label.
class BookChapterPill extends StatelessWidget {
  final String label;
  const BookChapterPill({super.key, required this.label});

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
          color: NusantaraColors.ribbonRed,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: NusantaraColors.inkOutline, width: 1.5),
        ),
        child: Text(
          label,
          style: const TextStyle(
            color: Color(0xFFFFF8E7),
            fontSize: 11,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
    );
  }
}

/// Highlighted trivia box displayed alongside the chapter illustration.
class BookFunFactBox extends StatelessWidget {
  final String fact;
  const BookFunFactBox({super.key, required this.fact});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(9),
      decoration: BoxDecoration(
        color: NusantaraColors.parchmentMuted,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: NusantaraColors.woodBase,
          width: 1.4,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(
                LucideIcons.lightbulb,
                size: 13,
                color: NusantaraColors.woodBorderDark,
              ),
              SizedBox(width: 5),
              Text(
                'Tahukah Kamu?',
                style: TextStyle(
                  color: NusantaraColors.woodBorderDark,
                  fontSize: 11.5,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            fact,
            style: const TextStyle(
              color: NusantaraColors.textOnParchment,
              fontSize: 11.5,
              height: 1.38,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
