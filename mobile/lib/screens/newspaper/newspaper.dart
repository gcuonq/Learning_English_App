import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../providers/newspaper_provider.dart';
import 'detailpaper.dart';
import 'package:intl/intl.dart';

final categoryFilterProvider = StateProvider<String>((ref) => 'all');
final searchQueryProvider = StateProvider<String>((ref) => '');

class Newspaper extends ConsumerWidget {
  const Newspaper({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final newsAsync = ref.watch(newsListProvider);
    final selectedCategory = ref.watch(categoryFilterProvider);
    final searchQuery = ref.watch(searchQueryProvider);

    return DefaultTabController(
      length: 5,
      initialIndex:
          selectedCategory == 'all'
              ? 0
              : selectedCategory == 'daily'
              ? 1
              : selectedCategory == 'sport'
              ? 2
              : selectedCategory == 'criminal'
              ? 3
              : 4,
      child: Scaffold(
        backgroundColor: Colors.white,
        body: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: TextField(
                  decoration: const InputDecoration(
                    hintText: 'Tìm kiếm bài báo...',
                    prefixIcon: Icon(Icons.search),
                    border: OutlineInputBorder(),
                  ),
                  onChanged: (value) {
                    ref.read(searchQueryProvider.notifier).state = value;
                  },
                ),
              ),
              TabBar(
                isScrollable: true,
                tabAlignment: TabAlignment.start, // Align tabs to the left
                padding: const EdgeInsets.symmetric(
                  horizontal: 8.0,
                ), // Optional: Add padding for better spacing
                onTap: (index) {
                  final category =
                      index == 0
                          ? 'all'
                          : index == 1
                          ? 'daily'
                          : index == 2
                          ? 'sport'
                          : index == 3
                          ? 'criminal'
                          : 'entertainment';
                  ref.read(categoryFilterProvider.notifier).state = category;
                },
                tabs: const [
                  Tab(text: 'Tất cả'),
                  Tab(text: 'Hàng ngày'),
                  Tab(text: 'Thể thao'),
                  Tab(text: 'Tội phạm'),
                  Tab(text: 'Giải trí'),
                ],
              ),
              Expanded(
                child: newsAsync.when(
                  loading:
                      () => const Center(child: CircularProgressIndicator()),
                  error: (error, _) => Center(child: Text('Lỗi: $error')),
                  data: (articles) {
                    if (articles.isEmpty) {
                      return const Center(child: Text('Không có bài báo nào.'));
                    }

                    final filteredArticles =
                        selectedCategory == 'all'
                            ? articles
                            : articles
                                .where(
                                  (article) =>
                                      article.category == selectedCategory,
                                )
                                .toList();

                    final searchedArticles =
                        searchQuery.isEmpty
                            ? filteredArticles
                            : filteredArticles
                                .where(
                                  (article) => article.title
                                      .toLowerCase()
                                      .contains(searchQuery.toLowerCase()),
                                )
                                .toList();

                    final sortedArticles = searchedArticles;

                    if (sortedArticles.isEmpty) {
                      return const Center(
                        child: Text('Không có bài báo phù hợp.'),
                      );
                    }

                    final firstArticle = sortedArticles.first;
                    final otherArticles = sortedArticles.skip(1).toList();

                    return SingleChildScrollView(
                      padding: const EdgeInsets.only(bottom: 16, top: 10),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          GestureDetector(
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder:
                                      (context) =>
                                          DetailPaper(article: firstArticle),
                                ),
                              );
                            },
                            child: Container(
                              margin: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  AspectRatio(
                                    aspectRatio: 16 / 9,
                                    child: Image.network(
                                      firstArticle.img,
                                      fit: BoxFit.cover,
                                      width: double.infinity,
                                      errorBuilder:
                                          (context, error, stackTrace) =>
                                              const Icon(
                                                Icons.broken_image,
                                                size: 50,
                                              ),
                                    ),
                                  ),
                                  Padding(
                                    padding: const EdgeInsets.all(8),
                                    child: Text(
                                      firstArticle.title,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 16,
                                      ),
                                    ),
                                  ),
                                  Padding(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                    ),
                                    child: Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Text('Tác giả: ${firstArticle.author}'),
                                        Text(
                                          DateFormat(
                                            'dd/MM/yyyy - HH:mm',
                                          ).format(firstArticle.createdAt),
                                          style: const TextStyle(
                                            color: Colors.grey,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                ],
                              ),
                            ),
                          ),
                          const Padding(
                            padding: EdgeInsets.only(left: 16, top: 16),
                            child: Text(
                              'Hôm nay có gì',
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          ...otherArticles.map((article) {
                            return GestureDetector(
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder:
                                        (context) =>
                                            DetailPaper(article: article),
                                  ),
                                );
                              },
                              child: Container(
                                margin: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 6,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  border: Border(
                                    bottom: BorderSide(
                                      color: Colors.black.withOpacity(0.2),
                                    ),
                                  ),
                                ),
                                child: Row(
                                  children: [
                                    Container(
                                      width: 120,
                                      height: 90,
                                      margin: const EdgeInsets.all(8),
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(8),
                                        image: DecorationImage(
                                          image: NetworkImage(article.img),
                                          fit: BoxFit.cover,
                                          onError:
                                              (exception, stackTrace) =>
                                                  const Icon(
                                                    Icons.broken_image,
                                                    size: 50,
                                                  ),
                                        ),
                                      ),
                                    ),
                                    Expanded(
                                      child: Padding(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 8.0,
                                        ),
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              article.title,
                                              style: const TextStyle(
                                                fontWeight: FontWeight.bold,
                                                fontSize: 14,
                                              ),
                                              maxLines: 2,
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                            const SizedBox(height: 4),
                                            Text(
                                              'Tác giả: ${article.author}',
                                              style: const TextStyle(
                                                fontSize: 12,
                                              ),
                                            ),
                                            const SizedBox(height: 4),
                                            Text(
                                              DateFormat(
                                                'dd/MM/yyyy - HH:mm',
                                              ).format(article.createdAt),
                                              style: const TextStyle(
                                                color: Colors.grey,
                                                fontSize: 12,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          }).toList(),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
