import 'package:delivery_app/data/models/base_response_data.dart';
import 'package:delivery_app/shared/consts/colors.dart';
import 'package:delivery_app/shared/widgets/refresh_footer.dart';
import 'package:flutter/material.dart';
import 'package:pull_to_refresh/pull_to_refresh.dart';

mixin LoadMoreMixin<T, S extends StatefulWidget> on State<S> {
  static const _initialPageSize = 10;
  final ScrollController scrollController = ScrollController();
  final RefreshController refreshController = RefreshController();
  final ValueNotifier<List<T>?> _items = ValueNotifier(null);

  int _currentPage = 0;
  int _perPage = _initialPageSize;
  int? _totalPage;
  int _requestId = 0;
  bool _isLoading = false;
  bool _failed = false;

  bool get canLoadMore => _totalPage == null || _currentPage < _totalPage!;
  bool get isLoading => _isLoading;

  Future<PagingResponseData<T>?> fetchData(int page, int perPage);

  @override
  void initState() {
    super.initState();
    loadMore();
  }

  @override
  void dispose() {
    _items.dispose();
    refreshController.dispose();
    scrollController.dispose();
    super.dispose();
  }

  /// A status change must not keep showing orders from the previous tab.
  Future<void> resetPagination() {
    if (!mounted) return Future.value();
    _currentPage = 0;
    _totalPage = null;
    _perPage = _initialPageSize;
    _items.value = null;
    return refresh();
  }

  Future<void> refresh() => _loadPage(1, _initialPageSize);

  Future<void> refreshCurrentData() {
    final count = _items.value?.length ?? 0;
    return _loadPage(1, count > _initialPageSize ? count : _initialPageSize);
  }

  Future<void> loadMore() async {
    if (_isLoading || !canLoadMore) return;
    await _loadPage(_currentPage + 1, _perPage);
  }

  Future<void> _loadPage(int page, int limit) async {
    if (!mounted) return;
    // A refresh can supersede a pending request for a different tab or page.
    final requestId = ++_requestId;
    _isLoading = true;
    PagingResponseData<T>? response;
    try {
      response = await fetchData(page, limit);
    } on Exception catch (error) {
      debugPrint('Không thể tải danh sách: $error');
    }
    if (!mounted || requestId != _requestId) return;

    _isLoading = false;
    if (response != null && response.isScuccess) {
      _failed = false;
      final items = response.data ?? <T>[];
      _currentPage = page;
      final perPage = response.perPage ?? limit;
      _perPage = perPage > 0 ? perPage : limit;
      _totalPage = items.isEmpty ? page : response.lastPage;
      _items.value = [if (page > 1) ...?_items.value, ...items];
    } else {
      _failed = true;
      if (_items.value?.isEmpty ?? true) _items.value = <T>[];
    }
    if (refreshController.isRefresh) {
      if (_failed) {
        refreshController.refreshFailed();
      } else {
        refreshController.refreshCompleted();
      }
    }
    if (refreshController.isLoading) {
      if (_failed) {
        refreshController.loadFailed();
      } else {
        refreshController.loadComplete();
      }
    }
  }

  Widget buildRefreshListView({
    required Widget Function(BuildContext context, List<T> data) builder,
  }) {
    return ValueListenableBuilder(
      valueListenable: _items,
      builder: (context, data, _) {
        if (data == null) {
          return const Center(child: CircularProgressIndicator());
        }
        if (_failed && data.isEmpty) {
          return Center(
            child: TextButton(
              onPressed: resetPagination,
              child: const Text('Không thể tải dữ liệu. Thử lại'),
            ),
          );
        }
        return SmartRefresher(
          controller: refreshController,
          scrollController: scrollController,
          onRefresh: refresh,
          onLoading: loadMore,
          enablePullUp: canLoadMore,
          footer: RefreshFooter(),
          header: const MaterialClassicHeader(
            backgroundColor: violet500,
            color: yellow500,
          ),
          child: builder(context, data),
        );
      },
    );
  }
}
