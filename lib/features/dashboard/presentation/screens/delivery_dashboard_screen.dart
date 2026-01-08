
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:myapp/features/booking/data/models/order_model.dart';
import 'package:myapp/features/booking/data/repositories/booking_repository.dart';
import 'package:provider/provider.dart';

class DeliveryDashboardScreen extends StatelessWidget {
  const DeliveryDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Delivery Dashboard'),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance.collection('orders').snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const Center(child: Text('Something went wrong'));
          }
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          final orders = snapshot.data!.docs.map((doc) {
            return OrderModel.fromMap(doc.data() as Map<String, dynamic>, doc.id);
          }).toList();

          return ListView.builder(
            itemCount: orders.length,
            itemBuilder: (context, index) {
              final order = orders[index];
              return Card(
                margin: const EdgeInsets.all(8.0),
                child: ListTile(
                  title: Text('Order: ${order.id}'),
                  subtitle: Text('Status: ${order.status}'),
                  trailing: PopupMenuButton<String>(
                    onSelected: (String newStatus) {
                      context.read<BookingRepository>().updateOrderStatus(order.id!, newStatus);
                    },
                    itemBuilder: (BuildContext context) => <PopupMenuEntry<String>>[
                      const PopupMenuItem<String>(
                        value: 'Out for Delivery',
                        child: Text('Out for Delivery'),
                      ),
                      const PopupMenuItem<String>(
                        value: 'Delivered',
                        child: Text('Delivered'),
                      ),
                      const PopupMenuItem<String>(
                        value: 'Delayed',
                        child: Text('Delayed'),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
