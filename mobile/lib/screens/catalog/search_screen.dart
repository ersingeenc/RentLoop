import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../models/product_page.dart';
import '../../providers/catalog_providers.dart';
import '../../widgets/common.dart';
import 'product_list_screen.dart';

class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key});
  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  final input = TextEditingController();
  int page = 0;
  String query = '';

  @override
  void dispose() {
    input.dispose();
    super.dispose();
  }

  void _search() {
    FocusScope.of(context).unfocus();
    setState(() {
      query = input.text.trim();
      page = 0;
    });
  }

  @override
  Widget build(BuildContext context) {
    final source = searchProvider((query, page));
    return Scaffold(
      appBar: AppBar(title: const Text('İlan ara')),
      body: Column(
        children: [
          const Padding(
            padding: EdgeInsets.fromLTRB(18, 14, 18, 2),
            child: PageIntro(
              eyebrow: 'Bir sonraki kullanımın',
              title: 'İlan ara',
              caption: 'İhtiyacın olan eşyayı bul, kullan, paylaşım döngüsüne kat.',
              icon: Icons.travel_explore_rounded,
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
            child: TextField(
              controller: input,
              onSubmitted: (_) => _search(),
              textInputAction: TextInputAction.search,
              decoration: InputDecoration(
                hintText: 'Kamera, çadır, matkap…',
                prefixIcon: IconButton(
                  tooltip: 'Ara',
                  icon: const Icon(Icons.search),
                  onPressed: _search,
                ),
                suffixIcon: IconButton(
                  tooltip: 'Temizle',
                  icon: const Icon(Icons.clear),
                  onPressed: () {
                    input.clear();
                    _search();
                  },
                ),
              ),
            ),
          ),
          Expanded(
            child: LoadView<ProductPage>(
              ref.watch(source),
              reload: () => ref.invalidate(source),
              data: (result) => ListView(
                padding: contentPadding,
                children: [
                  if (result.items.isEmpty)
                    const EmptyView(
                      Icons.search_off,
                      'İlan bulunamadı. Farklı bir kelime dene.',
                    )
                  else ...[
                    Text(
                      '${result.totalElements} ilan',
                      style: const TextStyle(color: muted),
                    ),
                    const SizedBox(height: 12),
                    for (final item in result.items) ProductCard(product: item),
                  ],
                  Pager(
                    page,
                    page + 1 < result.totalPages,
                    (i) => setState(() => page = i),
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
