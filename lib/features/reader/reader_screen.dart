import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../providers/database_provider.dart';
import '../../providers/last_read_provider.dart';
import '../../data/constants/book_map.dart';

class ReaderScreen extends ConsumerStatefulWidget {
  final int bookId;
  final int chapterId;

  const ReaderScreen({
    super.key,
    required this.bookId,
    required this.chapterId,
  });

  @override
  ConsumerState<ReaderScreen> createState() => _ReaderScreenState();
}

class _ReaderScreenState extends ConsumerState<ReaderScreen> with SingleTickerProviderStateMixin {
  late final ScrollController _scrollController = ScrollController();
  late final AnimationController _animationController = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 300),
  )..forward();

  late final Animation<Offset> _offsetAnimation = Tween<Offset>(
    begin: const Offset(0, 2),
    end: Offset.zero,
  ).animate(CurvedAnimation(
    parent: _animationController,
    curve: Curves.easeOut,
  ));

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(lastReadProvider.notifier).saveLastRead(widget.bookId, widget.chapterId);
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _animationController.dispose();
    super.dispose();
  }

  void _navigateToPreviousBook() async {
    final prevBookId = widget.bookId - 1;
    // Fetch the max chapters of the previous book to know which chapter to land on
    final prevBookMaxChapters = await ref.read(chapterCountProvider(prevBookId).future);
    if (!mounted) return;
    context.pushReplacement('/reader/$prevBookId/$prevBookMaxChapters');
  }

  void _navigateToNextBook() {
    final nextBookId = widget.bookId + 1;
    context.pushReplacement('/reader/$nextBookId/1');
  }

  void _goPrev() {
    if (widget.chapterId > 1) {
      context.pushReplacement('/reader/${widget.bookId}/${widget.chapterId - 1}');
    } else {
      _navigateToPreviousBook();
    }
  }

  void _goNext(int maxChapters) {
    if (widget.chapterId < maxChapters) {
      context.pushReplacement('/reader/${widget.bookId}/${widget.chapterId + 1}');
    } else {
      _navigateToNextBook();
    }
  }

  List<TextSpan> _buildVerseSpans(String text) {
    final spans = <TextSpan>[];
    final RegExp exp = RegExp(r'(\(.*?\))');
    final matches = exp.allMatches(text);
    
    int lastMatchEnd = 0;
    
    for (final match in matches) {
      if (match.start > lastMatchEnd) {
        spans.add(TextSpan(
          text: text.substring(lastMatchEnd, match.start),
        ));
      }
      
      spans.add(TextSpan(
        text: match.group(0),
        style: const TextStyle(fontStyle: FontStyle.italic),
      ));
      
      lastMatchEnd = match.end;
    }
    
    if (lastMatchEnd < text.length) {
      spans.add(TextSpan(
        text: text.substring(lastMatchEnd),
      ));
    }
    
    return spans;
  }

  @override
  Widget build(BuildContext context) {
    final chapterAsync = ref.watch(chapterProvider((bookId: widget.bookId, chapterId: widget.chapterId)));
    
    // Watch current book's chapter count for the "Next" button logic
    final currentBookMaxChaptersAsync = ref.watch(chapterCountProvider(widget.bookId));

    // Determine disabled states
    final isFirstBookAndChapter = widget.bookId == 1 && widget.chapterId == 1;
    final isLastBookAndChapter = widget.bookId == 66 && widget.chapterId == 22; // Revelation has 22 chapters

    return Scaffold(
      appBar: AppBar(
        title: Text('${amharicBookMap[widget.bookId] ?? 'Book ${widget.bookId}'} ${widget.chapterId}'), 
        actions: const [], // Removed Next/Previous buttons as requested
      ),
      body: Stack(
        children: [
          chapterAsync.when(
            data: (verses) {
              if (verses.isEmpty) {
                return const Center(child: Text('No verses found.'));
              }
              return NotificationListener<UserScrollNotification>(
                onNotification: (notification) {
                  if (notification.direction == ScrollDirection.forward) {
                    _animationController.forward();
                  } else if (notification.direction == ScrollDirection.reverse) {
                    _animationController.reverse();
                  }
                  return true;
                },
                child: ListView.builder(
                  controller: _scrollController,
                  itemCount: verses.length,
                  padding: const EdgeInsets.only(left: 16.0, right: 16.0, top: 16.0, bottom: 80.0),
            itemBuilder: (context, index) {
              final verse = verses[index];
              return Padding(
                padding: const EdgeInsets.only(bottom: 12.0),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${verse.verse}',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Colors.blueGrey,
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text.rich(
                        TextSpan(
                          children: _buildVerseSpans(verse.verseText.replaceAll(RegExp(r"<[^>]*>"), "")),
                        ),
                        style: const TextStyle(
                          fontFamily: 'Abyssinica SIL',
                          fontSize: 20,
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stack) => Center(child: Text('Error: $error')),
      ),
      
      // Floating Navigation Buttons
      Positioned(
        left: 16,
        right: 16,
        bottom: 16,
        child: SlideTransition(
          position: _offsetAnimation,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              FloatingActionButton(
                heroTag: 'prevChapterBtn',
                onPressed: isFirstBookAndChapter ? null : _goPrev,
                mini: true,
                backgroundColor: Colors.white70,
                elevation: 2,
                child: const Icon(Icons.arrow_back_ios_new, color: Colors.black87),
              ),
              currentBookMaxChaptersAsync.when(
                data: (maxChapters) => FloatingActionButton(
                  heroTag: 'nextChapterBtn',
                  onPressed: isLastBookAndChapter ? null : () => _goNext(maxChapters),
                  mini: true,
                  backgroundColor: Colors.white70,
                  elevation: 2,
                  child: const Icon(Icons.arrow_forward_ios, color: Colors.black87),
                ),
                loading: () => const FloatingActionButton(
                  heroTag: 'nextChapterBtnLoading',
                  onPressed: null,
                  mini: true,
                  backgroundColor: Colors.white70,
                  elevation: 0,
                  child: SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2)),
                ),
                error: (_, __) => const FloatingActionButton(
                  heroTag: 'nextChapterBtnError',
                  onPressed: null,
                  mini: true,
                  backgroundColor: Colors.white70,
                  elevation: 0,
                  child: Icon(Icons.error, color: Colors.black87),
                ),
              ),
            ],
          ),
        ),
      ),
      ],
    ),
    );
  }
}
