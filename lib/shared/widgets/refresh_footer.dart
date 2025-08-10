import 'package:flutter/material.dart';
import 'package:pull_to_refresh/pull_to_refresh.dart';

class RefreshFooter extends CustomFooter {
  RefreshFooter({super.key})
      : super(
          builder: (context, mode) {
            return switch (mode) {
              LoadStatus.canLoading => Container(
                  padding: const EdgeInsets.all(16),
                  width: double.infinity,
                  alignment: Alignment.center,
                  child: const Text('Release to loadmore'),
                ),
              LoadStatus.loading => const Padding(
                  padding: EdgeInsets.all(16),
                  child: Center(child: CircularProgressIndicator()),
                ),
              _ => const SizedBox(),
            };
          },
        );
}
