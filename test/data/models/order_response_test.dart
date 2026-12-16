import 'package:delivery_app/data/enum/order_status.dart';
import 'package:delivery_app/data/models/base_response_data.dart';
import 'package:delivery_app/data/models/detail_batch_model.dart';
import 'package:delivery_app/data/models/detail_order_model.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('reads numeric and string coordinates in a paginated batch', () {
    final response = PagingResponseData<DetailBatchModel>.fromJson({
      'code': 200,
      'data': {
        'current_page': 1,
        'last_page': 2,
        'data': [
          {
            'batch_id': 'B01',
            'pickup_lat': 10.84,
            'pickup_lng': '106.7800',
            'total_distance': 1400,
            'actual_fee': 30000,
            'orders': [
              {
                'id': 14,
                'pickup_lat': 10.84,
                'pickup_lng': '106.7800',
                'dropoff_lat': '10.8200',
                'dropoff_lng': 106.81,
                'duration_minutes': 14,
                'status': 'picked_up',
              },
            ],
          },
        ],
      },
    }, (value) => DetailBatchModel.fromJson(value as Map<String, dynamic>));

    final batch = response.data!.single;
    expect(response.currentPage, 1);
    expect(response.lastPage, 2);
    expect(batch.pickupLat, '10.84');
    expect(batch.pickupLng, '106.7800');
    expect(batch.totalDistance, '1400');
    expect(batch.actualFee, '30000');
    expect(batch.estimatedFee, isNull);
    final order = batch.orders.single;
    expect(order.pickupLat, '10.84');
    expect(order.pickupLng, '106.7800');
    expect(order.dropoffLat, '10.8200');
    expect(order.dropoffLng, '106.81');
    expect(order.durationMinutes, '14');
    expect(order.orderStatus, OrderStatus.pickedUp);
  });

  test('missing coordinates and orders remain absent', () {
    final batch = DetailBatchModel.fromJson({'batch_id': 'B02'});
    final order = DetailOrderModel.fromJson({'id': 7});
    expect(batch.orders, isEmpty);
    expect(batch.pickupLat, isNull);
    expect(order.dropoffLng, isNull);
    expect(order.orderStatus, OrderStatus.unknown);
  });

  test('order equality and later edits keep a local delivery transition', () {
    final original =
        DetailOrderModel.fromJson({'id': 7, 'status': 'picked_up'});
    final updated = original.copyWith(orderStatus: OrderStatus.delivering);
    expect(updated, isNot(original));
    expect(
        updated.copyWith(note: 'changed').orderStatus, OrderStatus.delivering);
    expect(updated.copyWith(status: 'delivered').orderStatus,
        OrderStatus.delivered);
  });
}
