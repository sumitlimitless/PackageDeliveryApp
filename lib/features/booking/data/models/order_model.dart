
import 'package:cloud_firestore/cloud_firestore.dart';

class OrderModel {
  final String? id;
  final String trackingId; // Added trackingId
  final String userId;
  final String pickupAddress;
  final String deliveryAddress;
  final GeoPoint pickupLocation;
  final GeoPoint deliveryLocation;
  final Map<String, dynamic> packageDetails;
  final double fare;
  final String status;
  final Timestamp createdAt;

  OrderModel({
    this.id,
    required this.trackingId,
    required this.userId,
    required this.pickupAddress,
    required this.deliveryAddress,
    required this.pickupLocation,
    required this.deliveryLocation,
    required this.packageDetails,
    required this.fare,
    this.status = 'Booked',
    required this.createdAt,
  });

  factory OrderModel.fromMap(Map<String, dynamic> data, String documentId) {
    return OrderModel(
      id: documentId,
      trackingId: data['trackingId'], // Added trackingId
      userId: data['userId'],
      pickupAddress: data['pickupAddress'],
      deliveryAddress: data['deliveryAddress'],
      pickupLocation: data['pickupLocation'],
      deliveryLocation: data['deliveryLocation'],
      packageDetails: data['packageDetails'],
      fare: data['fare'],
      status: data['status'],
      createdAt: data['createdAt'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'trackingId': trackingId, // Added trackingId
      'userId': userId,
      'pickupAddress': pickupAddress,
      'deliveryAddress': deliveryAddress,
      'pickupLocation': pickupLocation,
      'deliveryLocation': deliveryLocation,
      'packageDetails': packageDetails,
      'fare': fare,
      'status': status,
      'createdAt': createdAt,
    };
  }
}
