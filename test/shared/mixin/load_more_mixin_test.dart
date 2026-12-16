import 'dart:async';

import 'package:delivery_app/data/models/base_response_data.dart';
import 'package:delivery_app/shared/mixin/load_more_mixin.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

class _OrderList extends StatefulWidget {
  const _OrderList();

  @override
  State<_OrderList> createState() => _OrderListState();
}

class _OrderListState extends State<_OrderList>
    with LoadMoreMixin<String, _OrderList> {
  final requests = <(int, int)>[];
  final replies = <Completer<PagingResponseData<String>?>>[];

  @override
  Future<PagingResponseData<String>?> fetchData(int page, int perPage) {
    requests.add((page, perPage));
    final reply = Completer<PagingResponseData<String>?>();
    replies.add(reply);
    return reply.future;
  }

  @override
  Widget build(BuildContext context) {
    return buildRefreshListView(
      builder: (_, data) => ListView(
        children: [Text(data.isEmpty ? 'empty' : data.join(','))],
      ),
    );
  }
}

PagingResponseData<String> _page(List<String>? items, {int lastPage = 2}) {
  return PagingResponseData(
    code: 200,
    message: null,
    page: PagingItem(items: items, lastPage: lastPage),
  );
}

Future<_OrderListState> _mount(WidgetTester tester) async {
  await tester
      .pumpWidget(const MaterialApp(home: Scaffold(body: _OrderList())));
  return tester.state<_OrderListState>(find.byType(_OrderList));
}

void main() {
  testWidgets(
      'ignores duplicate requests, retries the same page and stops at the last page',
      (tester) async {
    final state = await _mount(tester);
    state.loadMore();
    expect(state.requests, [(1, 10)]);
    state.replies.first.complete(_page(['A']));
    await tester.pumpAndSettle();

    state.loadMore();
    state.loadMore();
    expect(state.requests.last, (2, 10));
    state.replies.last.complete(null);
    await tester.pumpAndSettle();
    expect(find.text('A'), findsOneWidget);
    expect(state.isLoading, isFalse);

    state.loadMore();
    state.replies.last.complete(_page(['B']));
    await tester.pumpAndSettle();
    expect(find.text('A,B'), findsOneWidget);
    expect(state.canLoadMore, isFalse);
    state.loadMore();
    expect(state.requests, [(1, 10), (2, 10), (2, 10)]);
  });

  testWidgets('resetting a tab discards late results from the previous tab',
      (tester) async {
    final state = await _mount(tester);
    state.replies.first.complete(_page(['first']));
    await tester.pumpAndSettle();
    state.loadMore();
    state.resetPagination();
    await tester.pump();
    expect(find.text('first'), findsNothing);
    expect(state.requests, [(1, 10), (2, 10), (1, 10)]);
    state.replies.last.complete(_page(['current']));
    await tester.pumpAndSettle();
    state.replies[1].complete(_page(['old']));
    await tester.pumpAndSettle();
    expect(find.text('current'), findsOneWidget);
    expect(state.canLoadMore, isTrue);
  });

  testWidgets('retries an initial failure and accepts a missing items list',
      (tester) async {
    final state = await _mount(tester);
    state.replies.first.completeError(Exception('offline'));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(TextButton));
    state.replies.last.complete(_page(null));
    await tester.pumpAndSettle();
    expect(find.text('empty'), findsOneWidget);
    expect(state.canLoadMore, isFalse);
    state.refreshCurrentData();
    expect(state.requests, [(1, 10), (1, 10), (1, 10)]);
    state.replies.last.complete(_page(['updated']));
    await tester.pumpAndSettle();
    expect(find.text('updated'), findsOneWidget);
  });

  testWidgets('ignores the response after the list is removed', (tester) async {
    final state = await _mount(tester);
    await tester.pumpWidget(const SizedBox.shrink());
    state.replies.single.complete(_page(['late']));
    await tester.pump();
    expect(tester.takeException(), isNull);
  });
}
