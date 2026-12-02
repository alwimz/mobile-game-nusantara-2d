import 'package:flutter/material.dart';

import '../../data/seed/edu_books_data.dart';
import '../../domain/models/game_models.dart';
import '../../services/audio_service.dart';
import '../../theme/nusantara_theme.dart';
import 'book_reader_parts.dart';
import 'game_ui_widgets.dart';

/// Multi-page interactive cultural book reader modal with spread and compact views.
class BookReaderDialog extends StatefulWidget {
  final PusakaItemDto book;
  final AudioService audio;

  const BookReaderDialog({
    super.key,
    required this.book,
    required this.audio,
  });

  @override
  State<BookReaderDialog> createState() => _BookReaderDialogState();
}

class _BookReaderDialogState extends State<BookReaderDialog> {
  late final EduBookContent _content;
  int _pageIndex = 0;

  @override
  void initState() {
    super.initState();
    _content = getEduBookContent(widget.book);
  }

  void _goToPage(int index) {
    final next = index.clamp(0, _content.pages.length - 1);
    if (next == _pageIndex) return;
    widget.audio.playSfx('sfx_click.wav', triggerHaptic: true);
    setState(() => _pageIndex = next);
  }

  void _closeDialog() {
    widget.audio.playSfx('sfx_click.wav');
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final pages = _content.pages;
    final page = pages[_pageIndex];
    final isLast = _pageIndex == pages.length - 1;
    final screenSize = MediaQuery.sizeOf(context);
    final isWide = screenSize.width >= 600;
    final bodyMaxHeight =
        (screenSize.height - (isWide ? 190 : 250)).clamp(150.0, 380.0);
    final wideArtworkHeight = bodyMaxHeight < 230 ? 86.0 : 110.0;

    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: EdgeInsets.symmetric(
        horizontal: isWide ? 24 : 12,
        vertical: isWide ? 10 : 16,
      ),
      child: NusantaraModalPanel(
        maxWidth: 760,
        headerTitle: widget.book.name,
        headerSubtitle:
            '${_content.regionLabel} • Lembar ${_pageIndex + 1} dari ${pages.length}',
        innerBg: NusantaraColors.obsidianPanel,
        padding: EdgeInsets.fromLTRB(
          isWide ? 16 : 12,
          24,
          isWide ? 16 : 12,
          12,
        ),
        trailingHeaderAction: BookCloseButton(onTap: _closeDialog),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ConstrainedBox(
              constraints: BoxConstraints(maxHeight: bodyMaxHeight),
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 220),
                transitionBuilder: (child, anim) => FadeTransition(
                  opacity: anim,
                  child: SlideTransition(
                    position: Tween<Offset>(
                      begin: const Offset(0.03, 0),
                      end: Offset.zero,
                    ).animate(anim),
                    child: child,
                  ),
                ),
                child: KeyedSubtree(
                  key: ValueKey('book_page_$_pageIndex'),
                  child: _BookPageView(
                    page: page,
                    wide: isWide,
                    wideArtworkHeight: wideArtworkHeight,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 10),
            BookNavigationFooter(
              currentPage: _pageIndex,
              pagesCount: pages.length,
              compact: !isWide,
              onSelectPage: _goToPage,
              onPrevious: () => _goToPage(_pageIndex - 1),
              onNextOrFinish:
                  isLast ? _closeDialog : () => _goToPage(_pageIndex + 1),
            ),
          ],
        ),
      ),
    );
  }
}

class _BookPageView extends StatelessWidget {
  final EduBookPage page;
  final bool wide;
  final double wideArtworkHeight;

  const _BookPageView({
    required this.page,
    required this.wide,
    this.wideArtworkHeight = 110,
  });

  Widget _buildIllustration(double height) => NusantaraArtworkFrame(
        height: height,
        borderRadius: 11,
        backgroundColor: NusantaraColors.parchmentMuted,
        padding: const EdgeInsets.all(8),
        child: Image.asset(
          page.illustrationAsset,
          fit: BoxFit.contain,
          filterQuality: FilterQuality.none,
        ),
      );

  @override
  Widget build(BuildContext context) {
    if (!wide) {
      return BookParchmentContainer(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              BookChapterPill(label: page.chapterBadge),
              const SizedBox(height: 8),
              _buildIllustration(104),
              const SizedBox(height: 10),
              BookTextLeaf(page: page),
              const SizedBox(height: 10),
              BookFunFactBox(fact: page.funFact),
            ],
          ),
        ),
      );
    }

    return BookParchmentContainer(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            flex: 5,
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(11),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  BookChapterPill(label: page.chapterBadge),
                  const SizedBox(height: 8),
                  _buildIllustration(wideArtworkHeight),
                  const SizedBox(height: 8),
                  BookFunFactBox(fact: page.funFact),
                ],
              ),
            ),
          ),
          Container(
            width: 3,
            margin: const EdgeInsets.symmetric(vertical: 10),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.centerLeft,
                end: Alignment.centerRight,
                colors: [
                  NusantaraColors.woodBorderDark.withValues(alpha: 0.45),
                  NusantaraColors.woodHighlight.withValues(alpha: 0.25),
                  NusantaraColors.woodBorderDark.withValues(alpha: 0.45),
                ],
              ),
            ),
          ),
          Expanded(
            flex: 7,
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(14),
              child: BookTextLeaf(page: page),
            ),
          ),
        ],
      ),
    );
  }
}
