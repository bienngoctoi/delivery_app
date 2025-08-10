import 'dart:async';

import 'package:delivery_app/data/models/base_response_data.dart';
import 'package:delivery_app/shared/consts/colors.dart';
import 'package:delivery_app/shared/widgets/refresh_footer.dart';
import 'package:flutter/material.dart';
import 'package:pull_to_refresh/pull_to_refresh.dart';

mixin LoadMoreMixin<T, S extends StatefulWidget> on State<S> {
  final ScrollController scrollController = ScrollController();
  final RefreshController refreshController = RefreshController();
  final ValueNotifier<List<T>> _dataNotifier = ValueNotifier([]);
  // List<T> get data => dataNotifier.value;
  final Completer _initLoading = Completer();

  int _currentPage = 0;
  int _perPage = 10;
  int? _totalPage;

  Future<PagingResponseData<T>?> fetchData(currentPage, perPage, totalPage);
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    loadMore();
  }

  @override
  void dispose() {
    refreshController.dispose();
    scrollController.dispose();
    super.dispose();
  }

  bool get canLoadMore => _totalPage == null || _currentPage < _totalPage!;
  bool get isLoading => _isLoading;

  void refresh() {
    _currentPage = 0;
    _perPage = 10;
    _totalPage = null;
    _dataNotifier.value = [];
    loadMore();
  }

  Future loadMore() async {
    _isLoading = true;
    final newData = await fetchData(_currentPage + 1, _perPage, _totalPage);
    if (!_initLoading.isCompleted) _initLoading.complete();
    _isLoading = false;
    if (newData != null && newData.isScuccess) {
      _currentPage += 1;
      if (newData.perPage != null) _perPage = newData.perPage!;
      _totalPage = newData.lastPage;
      _dataNotifier.value = [..._dataNotifier.value, ...newData.data!];
      // log('Data length: ${_dataNotifier.value}');
    }
    refreshController
      ..refreshCompleted()
      ..loadComplete();
  }

  refreshCurrentData() async {
    _isLoading = true;
    // showSimpleLoadingDialog(context);
    final newData = await fetchData(0, _dataNotifier.value.length, _totalPage);
    // dissmissSimpleLoadingDialog(context);
    _isLoading = false;
    if (newData?.isScuccess == true) {
      _dataNotifier.value = [...newData!.data!];
    }
    refreshController
      ..refreshCompleted()
      ..loadComplete();
  }

  // void _listener() async {
  //   if (!mounted ||
  //       !scrollController.hasClients ||
  //       _isLoading ||
  //       !canLoadMore) {536
  //     return;
  //   }
  //   if (scrollController.position.pixels >=
  //       scrollController.position.maxScrollExtent) {
  //     await loadMore();
  //   }
  // }

  Widget buildRefreshListView({
    required Widget Function(
      BuildContext context,
      List<T> data,
    ) builder,
  }) {
    return FutureBuilder(
      future: _initLoading.future,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Center(child: CircularProgressIndicator());
        }
        return ValueListenableBuilder(
          valueListenable: _dataNotifier,
          builder: (context, data, __) {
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
      },
    );
  }
}
