
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:myapp/features/booking/data/models/order_model.dart';

class BookingRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  Future<DocumentReference> createOrder(OrderModel order) async {
    try {
      return await _firestore.collection('orders').add(order.toMap());
    } catch (e) {
      throw Exception('Error creating order: $e');
    }
  }

  Future<void> createOrderWithId(OrderModel order, String id) async {
    try {
      await _firestore.collection('orders').doc(id).set(order.toMap());
    } catch (e) {
      throw Exception('Error creating order: $e');
    }
  }


  Future<void> updateOrderStatus(String orderId, String status) async {
    try {
      await _firestore
          .collection('orders')
          .doc(orderId)
          .update({'status': status});
    } catch (e) {
      throw Exception('Error updating order status: $e');
    }
  }

  Stream<OrderModel> getOrderStream(String orderId) {
    final userId = _auth.currentUser!.uid;
    return _firestore
        .collection('orders')
        .doc(orderId)
        .snapshots()
        .map((snapshot) {
      if (snapshot.exists && snapshot.data() != null) {
        final order = OrderModel.fromMap(
            snapshot.data() as Map<String, dynamic>, snapshot.id);
        if (order.userId == userId) {
          return order;
        } else {
          throw Exception('You are not authorized to view this order.');
        }
      } else {
        throw Exception('No order found with that tracking number.');
      }
    });
  }
}
