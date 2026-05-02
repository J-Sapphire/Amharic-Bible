import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../providers/database_provider.dart';
import '../../data/constants/book_map.dart';

// We use a StateProvider to hold the current search query
final searchQueryProvider = StateProvider<String>((ref) => '');

class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key});

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  final _controller = TextEditingController();

  @override
  void initState() {
    super.initState();
    _controller.text = ref.read(searchQueryProvider);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final query = ref.watch(searchQueryProvider);
    final searchResults = ref.watch(searchProvider(query));

    return Scaffold(
      appBar: AppBar(
        title: TextField(
          controller: _controller,
          autofocus: true,
          decoration: const InputDecoration(
            hintText: 'ፈልግ...', // 'Search...'
            border: InputBorder.none,
          ),
          style: const TextStyle(fontSize: 18),
          textInputAction: TextInputAction.search,
          onSubmitted: (value) {
            ref.read(searchQueryProvider.notifier).state = value;
          },
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.clear),
            onPressed: () {
              _controller.clear();
              ref.read(searchQueryProvider.notifier).state = '';
            },
          )
        ],
      ),
      body: query.isEmpty
          ? const Center(child: Text('እባክዎ መፈለጊያ ቃል ያስገቡ።')) // 'Please enter a search term'
          : searchResults.when(
              data: (verses) {
                if (verses.isEmpty) {
                  return const Center(child: Text('ምንም ውጤት አልተገኘም።')); // 'No results found'
                }
                return ListView.builder(
                  itemCount: verses.length,
                  itemBuilder: (context, index) {
                    final verse = verses[index];
                    final bookName = amharicBookMap[verse.bookId] ?? 'Unknown';
                    
                    // Simple regex to strip HTML tags for display
                    final cleanText = verse.verseText.replaceAll(RegExp(r"<[^>]*>"), "");

                    return Card(
                      margin: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 6.0),
                      elevation: 2,
                      child: ListTile(
                        title: Text(
                          cleanText,
                          style: const TextStyle(
                            fontFamily: 'Abyssinica SIL',
                            fontSize: 18,
                          ),
                          maxLines: 3,
                          overflow: TextOverflow.ellipsis,
                        ),
                        subtitle: Padding(
                          padding: const EdgeInsets.only(top: 8.0),
                          child: Text(
                            '$bookName ${verse.chapter}:${verse.verse}',
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              color: Colors.blueGrey,
                            ),
                          ),
                        ),
                        onTap: () {
                          // Navigate to the reader
                          context.push('/reader/${verse.bookId}/${verse.chapter}');
                        },
                      ),
                    );
                  },
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, s) => Center(child: Text('ስህተት ተከስቷል: $e')), // Error occurred
            ),
    );
  }
}
