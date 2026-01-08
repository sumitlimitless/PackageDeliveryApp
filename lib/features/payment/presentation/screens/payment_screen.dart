
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:myapp/features/booking/data/repositories/booking_repository.dart';
import 'package:myapp/features/booking/data/models/order_model.dart';
import 'package:myapp/features/auth/presentation/providers/auth_provider.dart';

class PaymentScreen extends StatefulWidget {
  const PaymentScreen({
    super.key,
    required this.bookingDetails,
  });

  final Map<String, dynamic> bookingDetails;

  @override
  State<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<PaymentScreen> {
  static const Map<String, GeoPoint> _stateCoordinates = {
    'Andhra Pradesh': GeoPoint(15.9129, 79.7400), 'Arunachal Pradesh': GeoPoint(28.2180, 94.7278),
    'Assam': GeoPoint(26.2006, 92.9376), 'Bihar': GeoPoint(25.0961, 85.3131),
    'Chhattisgarh': GeoPoint(21.2787, 81.8661), 'Goa': GeoPoint(15.2993, 74.1240),
    'Gujarat': GeoPoint(22.2587, 71.1924), 'Haryana': GeoPoint(29.0588, 76.0856),
    'Himachal Pradesh': GeoPoint(31.1048, 77.1734), 'Jharkhand': GeoPoint(23.6102, 85.2799),
    'Karnataka': GeoPoint(15.3173, 75.7139), 'Kerala': GeoPoint(10.8505, 76.2711),
    'Madhya Pradesh': GeoPoint(22.9734, 78.6569), 'Maharashtra': GeoPoint(19.7515, 75.7139),
    'Manipur': GeoPoint(24.6637, 93.9063), 'Meghalaya': GeoPoint(25.4670, 91.3662),
    'Mizoram': GeoPoint(23.1645, 92.9376), 'Nagaland': GeoPoint(26.1584, 94.5624),
    'Odisha': GeoPoint(20.9517, 85.0985), 'Punjab': GeoPoint(31.1471, 75.3412),
    'Rajasthan': GeoPoint(27.0238, 74.2179), 'Sikkim': GeoPoint(27.5330, 88.5122),
    'Tamil Nadu': GeoPoint(11.1271, 78.6569), 'Telangana': GeoPoint(18.1124, 79.0193),
    'Tripura': GeoPoint(23.9408, 91.9882), 'Uttar Pradesh': GeoPoint(26.8467, 80.9462),
    'Uttarakhand': GeoPoint(30.0668, 79.0193), 'West Bengal': GeoPoint(22.9868, 87.8550),
    'Andaman and Nicobar Islands': GeoPoint(11.7401, 92.6586), 'Chandigarh': GeoPoint(30.7333, 76.7794),
    'Dadra and Nagar Haveli and Daman and Diu': GeoPoint(20.1809, 73.0169), 'Delhi': GeoPoint(28.7041, 77.1025),
    'Jammu and Kashmir': GeoPoint(33.7782, 76.5762), 'Ladakh': GeoPoint(34.1526, 77.5771),
    'Lakshadweep': GeoPoint(10.5667, 72.6417), 'Puducherry': GeoPoint(11.9416, 79.8083),
  };

  String _generateTrackingId() {
    final receiverState = widget.bookingDetails['receiverState'] as String;
    final receiverPincode = widget.bookingDetails['receiverPincode'] as String;
    final receiverMobile = widget.bookingDetails['receiverMobile'] as String;

    final stateCode = receiverState.substring(0, 2).toUpperCase();
    final mobileDigits = receiverMobile.substring(0, 5);

    return '$stateCode$receiverPincode$mobileDigits';
  }

  double _calculateCost() {
    final senderState = widget.bookingDetails['senderState'] as String?;
    final receiverState = widget.bookingDetails['receiverState'] as String?;

    if (senderState == null || receiverState == null) {
      return 100.0;
    }

    final p1 = _stateCoordinates[senderState] ?? const GeoPoint(0,0);
    final p2 = _stateCoordinates[receiverState] ?? const GeoPoint(0,0);
    final distance = (p1.latitude - p2.latitude).abs() + (p1.longitude - p2.longitude).abs(); 
    final weight = double.tryParse(widget.bookingDetails['parcelWeight'] ?? '1') ?? 1;
    return 100.0 + (distance * 5) + (weight * 20); 
  }

  Future<void> _processPayment() async {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) => const Center(child: CircularProgressIndicator()),
    );

    try {
      final bookingRepo = context.read<BookingRepository>();
      final authProvider = context.read<AuthProvider>();
      final authState = authProvider.authState;

      if (authState is! Authenticated) {
        throw Exception('User is not authenticated.');
      }
      final userId = authState.user.uid;

      final pickupAddress =
          '${widget.bookingDetails['senderAddress']}, ${widget.bookingDetails['senderCity']}, ${widget.bookingDetails['senderState']} - ${widget.bookingDetails['senderPincode']}';
      final deliveryAddress =
          '${widget.bookingDetails['receiverAddress']}, ${widget.bookingDetails['receiverCity']}, ${widget.bookingDetails['receiverState']} - ${widget.bookingDetails['receiverPincode']}';
      final fare = _calculateCost();
      final trackingId = _generateTrackingId();

      final newOrder = OrderModel(
        trackingId: trackingId,
        userId: userId,
        pickupAddress: pickupAddress,
        deliveryAddress: deliveryAddress,
        pickupLocation: _stateCoordinates[widget.bookingDetails['senderState']]!,
        deliveryLocation: _stateCoordinates[widget.bookingDetails['receiverState']]!,
        packageDetails: {
          'type': widget.bookingDetails['parcelType'],
          'weight': double.tryParse(widget.bookingDetails['parcelWeight'] ?? '0') ?? 0,
        },
        fare: fare,
        status: 'Booked',
        createdAt: Timestamp.now(),
      );

      await bookingRepo.createOrderWithId(newOrder, trackingId);

      if (!mounted) return;
      Navigator.of(context).pop();

      if (!mounted) return;
      await showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => AlertDialog(
          title: const Text('Booking Confirmed!'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Your tracking ID is:'),
              const SizedBox(height: 8),
              SelectableText(
                trackingId,
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              ),
            ],
          ),
          actions: [
            TextButton(
              child: const Text('Copy ID'),
              onPressed: () {
                Clipboard.setData(ClipboardData(text: trackingId));
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Tracking ID copied to clipboard!')),
                );
              },
            ),
            ElevatedButton(
              child: const Text('Track Package'),
              onPressed: () {
                Navigator.of(context).pop();
                context.go('/tracking');
              },
            ),
          ],
        ),
      );
    } catch (e) {
      if (!mounted) return;
      Navigator.of(context).pop();

      if (!mounted) return;
      await showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Error'),
          content: Text('Failed to create booking: $e'),
          actions: [
            TextButton(
              child: const Text('OK'),
              onPressed: () => Navigator.of(context).pop(),
            ),
          ],
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final cost = _calculateCost();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Complete Your Payment'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Card(
              elevation: 4,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Center(
                  child: Column(
                    children: [
                      Text(
                        'Total Estimated Fare',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        '₹${cost.toStringAsFixed(2)}',
                        style: Theme.of(context)
                            .textTheme
                            .displayMedium
                            ?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: Theme.of(context).colorScheme.primary,
                            ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 32),
            Text(
              'Select Payment Method',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 16),
            _buildPaymentOption(
              context,
              icon: Icons.credit_card,
              title: 'Credit/Debit Card',
            ),
            _buildPaymentOption(
              context,
              icon: Icons.account_balance_wallet,
              title: 'UPI / Net Banking',
            ),
            _buildPaymentOption(
              context,
              icon: Icons.local_shipping,
              title: 'Pay on Delivery',
            ),
            const Spacer(),
            ElevatedButton(
              onPressed: _processPayment,
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(double.infinity, 50),
                textStyle: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              child: const Text('Pay Now & Get Tracking ID'),
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  Widget _buildPaymentOption(BuildContext context,
      {required IconData icon, required String title}) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: Icon(icon, color: Theme.of(context).colorScheme.primary),
        title: Text(title),
        trailing: const Icon(Icons.chevron_right),
        onTap: () {},
      ),
    );
  }
}
