
import 'package:flutter/material.dart';
import 'package:myapp/features/booking/data/models/order_model.dart';
import 'package:myapp/features/booking/data/repositories/booking_repository.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';

class TrackingScreen extends StatefulWidget {
  const TrackingScreen({super.key});

  @override
  State<TrackingScreen> createState() => _TrackingScreenState();
}

class _TrackingScreenState extends State<TrackingScreen> {
  final _trackingIdController = TextEditingController();
  Stream<OrderModel>? _orderStream;

  void _trackOrder() {
    if (_trackingIdController.text.isNotEmpty) {
      setState(() {
        _orderStream = context
            .read<BookingRepository>()
            .getOrderStream(_trackingIdController.text);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Track Your Parcel'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            context.pop();
          },
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            TextField(
              controller: _trackingIdController,
              decoration: InputDecoration(
                labelText: 'Enter Tracking ID',
                suffixIcon: IconButton(
                  icon: const Icon(Icons.search),
                  onPressed: _trackOrder,
                ),
              ),
            ),
            const SizedBox(height: 20),
            if (_orderStream != null)
              StreamBuilder<OrderModel>(
                stream: _orderStream,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (snapshot.hasError) {
                    return Text('Error: ${snapshot.error}');
                  }
                  if (!snapshot.hasData) {
                    return const Text('No order found with that tracking ID.');
                  }
                  final order = snapshot.data!;
                  return Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Status: ${order.status}', style: Theme.of(context).textTheme.titleLarge),
                          const SizedBox(height: 10),
                          Text('From: ${order.pickupAddress}'),
                          const SizedBox(height: 5),
                          Text('To: ${order.deliveryAddress}'),
                        ],
                      ),
                    ),
                  );
                },
              ),
          ],
        ),
      ),
    );
  }
}
