import 'package:delivery_app/data/models/detail_order_model.dart';
import 'package:delivery_app/features/map_navigation/order_map_navigation_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('invalid coordinates show a fallback before starting GPS',
      (tester) async {
    for (final latitude in [null, 'missing', 'NaN', '95']) {
      await tester.pumpWidget(MaterialApp(
        home: OrderMapNavigationScreen(
          order: DetailOrderModel(
            id: 1,
            userId: 2,
            pickupLat: latitude,
            pickupLng: '106.7',
            dropoffLat: '10.75',
            dropoffLng: '106.68',
          ),
        ),
      ));
      expect(find.text('Tọa độ đơn hàng không hợp lệ.'), findsOneWidget);
      expect(tester.takeException(), isNull);
    }
  });
}
