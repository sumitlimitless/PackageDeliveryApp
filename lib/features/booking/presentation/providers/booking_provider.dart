
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:myapp/features/booking/data/repositories/booking_repository.dart';

enum BookingState { idle, loading, success, error }

class BookingProvider with ChangeNotifier {

  BookingState _state = BookingState.idle;
  String? _errorMessage;

  GeoPoint? _pickupLocation;
  GeoPoint? _deliveryLocation;
  String? _pickupAddress;
  String? _deliveryAddress;
  double? _fare;

  BookingProvider(BookingRepository bookingRepository);

  BookingState get state => _state;
  String? get errorMessage => _errorMessage;
  GeoPoint? get pickupLocation => _pickupLocation;
  GeoPoint? get deliveryLocation => _deliveryLocation;
  String? get pickupAddress => _pickupAddress;
  String? get deliveryAddress => _deliveryAddress;
  double? get fare => _fare;

  void setPickupLocation(GeoPoint location, String address) {
    _pickupLocation = location;
    _pickupAddress = address;
    _calculateFare();
    notifyListeners();
  }

  void setDeliveryLocation(GeoPoint location, String address) {
    _deliveryLocation = location;
    _deliveryAddress = address;
    _calculateFare();
    notifyListeners();
  }

  void setPackageDetails(Map<String, dynamic> details) {
    notifyListeners();
  }

  void _calculateFare() {
    if (_pickupLocation != null && _deliveryLocation != null) {
      // This is a simplified fare calculation. 
      // In a real app, you'd use a more complex algorithm, 
      // potentially involving a Google Maps API call to get the distance.
      final distance = _getDistanceInKm(_pickupLocation!, _deliveryLocation!);
      _fare = distance * 1.5; // $1.5 per km
    } else {
      _fare = null;
    }
  }

  double _getDistanceInKm(GeoPoint p1, GeoPoint p2) {
      // A simple approximation for distance. For more accuracy, use the haversine formula
      // or a directions API.
      return (p1.latitude - p2.latitude).abs() * 111 + (p1.longitude - p2.longitude).abs() * 111;
  }

  void reset() {
    _pickupLocation = null;
    _deliveryLocation = null;
    _pickupAddress = null;
    _deliveryAddress = null;
    _fare = null;
    _state = BookingState.idle;
  }
}
