
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class BookingScreen extends StatefulWidget {
  const BookingScreen({super.key});

  @override
  State<BookingScreen> createState() => _BookingScreenState();
}

class _BookingScreenState extends State<BookingScreen> {
  final _formKey = GlobalKey<FormState>();

  final _senderNameController = TextEditingController();
  final _senderAddressController = TextEditingController();
  final _senderCityController = TextEditingController();
  final _senderPincodeController = TextEditingController();
  final _senderMobileController = TextEditingController();

  final _receiverNameController = TextEditingController();
  final _receiverAddressController = TextEditingController();
  final _receiverCityController = TextEditingController();
  final _receiverPincodeController = TextEditingController();
  final _receiverMobileController = TextEditingController();

  final _parcelTypeController = TextEditingController();
  final _parcelWeightController = TextEditingController();

  String? _selectedSenderState;
  String? _selectedReceiverState;

  final List<String> _indianStates = [
    'Andhra Pradesh',
    'Arunachal Pradesh',
    'Assam',
    'Bihar',
    'Chhattisgarh',
    'Goa',
    'Gujarat',
    'Haryana',
    'Himachal Pradesh',
    'Jharkhand',
    'Karnataka',
    'Kerala',
    'Madhya Pradesh',
    'Maharashtra',
    'Manipur',
    'Meghalaya',
    'Mizoram',
    'Nagaland',
    'Odisha',
    'Punjab',
    'Rajasthan',
    'Sikkim',
    'Tamil Nadu',
    'Telangana',
    'Tripura',
    'Uttar Pradesh',
    'Uttarakhand',
    'West Bengal',
    'Andaman and Nicobar Islands',
    'Chandigarh',
    'Dadra and Nagar Haveli and Daman and Diu',
    'Delhi',
    'Jammu and Kashmir',
    'Ladakh',
    'Lakshadweep',
    'Puducherry',
  ];

  void _proceedToPayment() {
    if (_formKey.currentState!.validate()) {
      final bookingDetails = {
        'senderName': _senderNameController.text,
        'senderAddress': _senderAddressController.text,
        'senderCity': _senderCityController.text,
        'senderState': _selectedSenderState,
        'senderPincode': _senderPincodeController.text,
        'senderMobile': _senderMobileController.text,
        'receiverName': _receiverNameController.text,
        'receiverAddress': _receiverAddressController.text,
        'receiverCity': _receiverCityController.text,
        'receiverState': _selectedReceiverState,
        'receiverPincode': _receiverPincodeController.text,
        'receiverMobile': _receiverMobileController.text,
        'parcelType': _parcelTypeController.text,
        'parcelWeight': _parcelWeightController.text,
      };
      context.go('/payment', extra: bookingDetails);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Book a Shipment'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.go('/'),
        ),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildSectionTitle('Sender Details'),
                _buildTextFormField(_senderNameController, 'Name'),
                _buildTextFormField(_senderAddressController, 'Address'),
                _buildTextFormField(_senderCityController, 'City'),
                _buildStateDropdown(isSender: true),
                _buildTextFormField(_senderPincodeController, 'Pincode', keyboardType: TextInputType.number),
                _buildTextFormField(_senderMobileController, 'Mobile Number', keyboardType: TextInputType.phone),
                const SizedBox(height: 24),
                _buildSectionTitle('Receiver Details'),
                _buildTextFormField(_receiverNameController, 'Name'),
                _buildTextFormField(_receiverAddressController, 'Address'),
                _buildTextFormField(_receiverCityController, 'City'),
                _buildStateDropdown(isSender: false),
                _buildTextFormField(_receiverPincodeController, 'Pincode', keyboardType: TextInputType.number),
                _buildTextFormField(_receiverMobileController, 'Mobile Number', keyboardType: TextInputType.phone),
                const SizedBox(height: 24),
                _buildSectionTitle('Parcel Details'),
                _buildTextFormField(_parcelTypeController, 'Type (e.g., Documents, Electronics)'),
                _buildTextFormField(_parcelWeightController, 'Weight (in kg)', keyboardType: TextInputType.number),
                const SizedBox(height: 32),
                ElevatedButton(
                  onPressed: _proceedToPayment,
                  style: ElevatedButton.styleFrom(
                    minimumSize: const Size(double.infinity, 50),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text('Proceed to Payment'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16.0),
      child: Text(title, style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold)),
    );
  }

  Widget _buildTextFormField(TextEditingController controller, String labelText, {TextInputType? keyboardType}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16.0),
      child: TextFormField(
        controller: controller,
        decoration: InputDecoration(
          labelText: labelText,
          border: const OutlineInputBorder(),
        ),
        keyboardType: keyboardType,
        validator: (value) {
          if (value == null || value.isEmpty) {
            return 'Please enter $labelText';
          }
          return null;
        },
      ),
    );
  }

  Widget _buildStateDropdown({required bool isSender}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16.0),
      child: DropdownButtonFormField<String>(
        initialValue: isSender ? _selectedSenderState : _selectedReceiverState,
        decoration: const InputDecoration(
          labelText: 'State',
          border: OutlineInputBorder(),
        ),
        onChanged: (String? newValue) {
          setState(() {
            if (isSender) {
              _selectedSenderState = newValue!;
            } else {
              _selectedReceiverState = newValue!;
            }
          });
        },
        items: _indianStates.map<DropdownMenuItem<String>>((String value) {
          return DropdownMenuItem<String>(
            value: value,
            child: Text(value),
          );
        }).toList(),
        validator: (value) {
          if (value == null) {
            return 'Please select a state';
          }
          return null;
        },
      ),
    );
  }
}
