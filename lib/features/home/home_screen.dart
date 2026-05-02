import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../data/constants/book_map.dart';
import '../../providers/last_read_provider.dart';
import '../../providers/database_provider.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return DefaultTabController(
      length: 2, // Old Testament & New Testament
      child: Scaffold(
        appBar: AppBar(
          centerTitle: true,
          title: const Text('መጽሐፍ ቅዱስ'),
          actions: [
            IconButton(
              icon: const Icon(Icons.search),
              onPressed: () => context.push('/search'),
            ),
          ],
          bottom: const TabBar(
            tabs: [
              Tab(text: 'ብሉይ ኪዳን'), // Old Testament
              Tab(text: 'አዲስ ኪዳን'), // New Testament
            ],
          ),
        ),
        body: Column(
          children: [
            _ContinueReadingCard(), // Our new "jump back in" card
            const Expanded(
              child: TabBarView(
                children: [
                  // OT Book List
                  _BookList(isOldTestament: true),
                  // NT Book List
                  _BookList(isOldTestament: false),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ContinueReadingCard extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lastReadState = ref.watch(lastReadProvider);
    final bookMap = ref.watch(bookMapProvider);

    return lastReadState.when(
      data: (lastRead) {
        if (lastRead.bookId == null || lastRead.chapterId == null) {
          return const SizedBox.shrink(); // Hide if nothing is saved
        }
        final bookName = bookMap[lastRead.bookId] ?? 'Unknown Book';

        return Card(
          margin: const EdgeInsets.all(12.0),
          elevation: 4.0,
          child: ListTile(
            leading: const Icon(Icons.bookmark_border),
            title: const Text('Continue Reading'),
            subtitle: Text('$bookName ${lastRead.chapterId}'),
            trailing: const Icon(Icons.arrow_forward_ios),
            onTap: () {
              context.push('/reader/${lastRead.bookId}/${lastRead.chapterId}');
            },
          ),
        );
      },
      loading: () => const SizedBox.shrink(), // Don't show anything while loading
      error: (e, s) => const SizedBox.shrink(), // Hide on error
    );
  }
}

class _BookList extends ConsumerWidget {
  final bool isOldTestament;
  const _BookList({required this.isOldTestament});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bookMap = ref.watch(bookMapProvider);

    final filteredBooks = bookMap.entries.where((entry) {
      final bookId = entry.key;
      return isOldTestament ? (bookId >= 1 && bookId <= 39) : (bookId >= 40 && bookId <= 66);
    }).toList();

    return ListView.builder(
      itemCount: filteredBooks.length,
      itemBuilder: (context, index) {
        final bookEntry = filteredBooks[index];
        return _BookCard(bookId: bookEntry.key, bookName: bookEntry.value);
      },
    );
  }
}

class _BookCard extends ConsumerWidget {
  final int bookId;
  final String bookName;
  const _BookCard({required this.bookId, required this.bookName});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 6.0),
      child: ListTile(
        title: Text(bookName),
        trailing: const Icon(Icons.arrow_forward_ios),
        onTap: () {
          showModalBottomSheet(
            context: context,
            isScrollControlled: true,
            builder: (BuildContext context) {
              return _ChapterSelectionGrid(bookId: bookId, bookName: bookName);
            },
          );
        },
      ),
    );
  }
}

class _ChapterSelectionGrid extends ConsumerWidget {
  final int bookId;
  final String bookName;

  const _ChapterSelectionGrid({
    required this.bookId,
    required this.bookName,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final chapterCountAsync = ref.watch(chapterCountProvider(bookId));

    return Container(
      padding: const EdgeInsets.all(16.0),
      height: MediaQuery.of(context).size.height * 0.6,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '$bookName - ምዕራፍ ምረጥ',
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              fontFamily: 'Noto Sans Ethiopic',
            ),
          ),
          const SizedBox(height: 16),
          Expanded(
            child: chapterCountAsync.when(
              data: (count) {
                if (count == 0) {
                  return const Center(child: Text('ምንም ምዕራፍ አልተገኘም'));
                }
                return GridView.builder(
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 5,
                    crossAxisSpacing: 10,
                    mainAxisSpacing: 10,
                  ),
                  itemCount: count,
                  itemBuilder: (context, index) {
                    final chapterNumber = index + 1;
                    return OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8.0),
                        ),
                        padding: EdgeInsets.zero,
                      ),
                      onPressed: () {
                        Navigator.pop(context);
                        context.push('/reader/$bookId/$chapterNumber');
                      },
                      child: Text(
                        '$chapterNumber',
                        style: const TextStyle(fontSize: 16),
                      ),
                    );
                  },
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, s) => Center(child: Text('Error: $e')),
            ),
          ),
        ],
      ),
    );
  }
}
