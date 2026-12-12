import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../core/api_exception.dart';
import '../models/media_item.dart';
import '../models/media_list_state.dart';
import '../providers/media_list_provider.dart';
import '../router/app_routes.dart';
import '../widgets/media_card.dart';
import '../widgets/state_views.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  final TextEditingController _searchController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  Timer? _debounce;
  bool _loadingMore = false;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _searchController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    final ScrollPosition position = _scrollController.position;
    if (position.pixels >= position.maxScrollExtent - 400) {
      _loadMore();
    }
  }

  Future<void> _loadMore() async {
    if (_loadingMore) return;
    setState(() => _loadingMore = true);
    try {
      await ref.read(mediaListProvider.notifier).loadMore();
    } on ApiException catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(error.message)));
      }
    } finally {
      if (mounted) setState(() => _loadingMore = false);
    }
  }

  void _onSearchChanged(String value) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 500), () {
      ref.read(mediaListProvider.notifier).search(value);
      if (mounted) setState(() {});
    });
  }

  void _onTabSelected(MediaTab tab) {
    ref.read(mediaListProvider.notifier).changeTab(tab);
    if (_scrollController.hasClients) {
      _scrollController.jumpTo(0);
    }
  }

  void _openDetails(MediaItem item) {
    context.pushNamed(
      AppRoutes.detailsName,
      pathParameters: <String, String>{
        'type': item.type.name,
        'id': '${item.id}',
      },
      extra: item,
    );
  }

  @override
  Widget build(BuildContext context) {
    final AsyncValue<MediaListState> listState = ref.watch(mediaListProvider);
    final MediaListState? current = listState.value;

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: <Widget>[
            Image.asset('assets/images/logo.png', width: 26, height: 26),
            const SizedBox(width: 8),
            const Text('Movie Explorer'),
          ],
        ),
      ),
      body: Column(
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
            child: TextField(
              controller: _searchController,
              textInputAction: TextInputAction.search,
              onChanged: _onSearchChanged,
              onSubmitted: (String value) =>
                  ref.read(mediaListProvider.notifier).search(value),
              decoration: InputDecoration(
                hintText: 'ابحث عن فيلم أو مسلسل',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _searchController.text.isEmpty
                    ? null
                    : IconButton(
                        tooltip: 'مسح البحث',
                        icon: const Icon(Icons.close),
                        onPressed: () {
                          _searchController.clear();
                          ref.read(mediaListProvider.notifier).search('');
                          setState(() {});
                        },
                      ),
              ),
            ),
          ),
          _TabSelector(
            selected: current?.tab ?? MediaTab.trending,
            onSelected: _onTabSelected,
          ),
          Expanded(
            child: listState.when(
              data: (MediaListState data) => _buildList(data),
              loading: () => const LoadingView(),
              error: (Object error, StackTrace stack) => ErrorView(
                message: error is ApiException
                    ? error.message
                    : 'حصل خطأ غير متوقع، جرب تاني',
                onRetry: () => ref.read(mediaListProvider.notifier).retry(),
              ),
            ),
          ),
          if (_loadingMore) const LinearProgressIndicator(),
        ],
      ),
    );
  }

  Widget _buildList(MediaListState data) {
    if (data.items.isEmpty) {
      return EmptyView(
        message: data.query.isEmpty
            ? 'مفيش نتائج دلوقتي'
            : 'مفيش نتائج لكلمة "${data.query}"',
        hint: 'جرب كلمة تانية أو غيّر التصنيف',
      );
    }

    final double width = MediaQuery.sizeOf(context).width;
    final int columns = width >= 900 ? 5 : (width >= 600 ? 3 : 2);

    return GridView.builder(
      controller: _scrollController,
      padding: const EdgeInsets.all(16),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: columns,
        childAspectRatio: 0.55,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
      ),
      itemCount: data.items.length,
      itemBuilder: (BuildContext context, int index) {
        final MediaItem item = data.items[index];
        return MediaCard(item: item, onTap: () => _openDetails(item));
      },
    );
  }
}

class _TabSelector extends StatelessWidget {
  const _TabSelector({required this.selected, required this.onSelected});

  final MediaTab selected;
  final ValueChanged<MediaTab> onSelected;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 56,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        itemCount: MediaTab.values.length,
        separatorBuilder: (BuildContext context, int index) =>
            const SizedBox(width: 8),
        itemBuilder: (BuildContext context, int index) {
          final MediaTab tab = MediaTab.values[index];
          return ChoiceChip(
            label: Text(tab.label),
            selected: selected == tab,
            onSelected: (bool value) => onSelected(tab),
          );
        },
      ),
    );
  }
}
