
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';
import 'package:mockito/annotations.dart';
import 'package:provider/provider.dart';
import 'package:myapp/features/auth/presentation/providers/auth_provider.dart';
import 'package:myapp/features/booking/data/repositories/booking_repository.dart';
import 'package:myapp/features/payment/presentation/screens/payment_screen.dart';
import 'package:myapp/features/auth/data/models/user_model.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:go_router/go_router.dart';

import 'payment_screen_test.mocks.dart';
import 'test_helpers.dart';

// Mock GoRouter
class MockGoRouter extends Mock implements GoRouter {}

@GenerateMocks([BookingRepository, AuthProvider])
void main() {
  late MockBookingRepository mockBookingRepository;
  late MockAuthProvider mockAuthProvider;
  late MockGoRouter mockGoRouter;

  // Set up the Firebase Core mocks before running the tests.
  setUpAll(() async {
    await setupFirebaseCoreMocks();
  });

  setUp(() {
    mockBookingRepository = MockBookingRepository();
    mockAuthProvider = MockAuthProvider();
    mockGoRouter = MockGoRouter();
  });

  final bookingDetails = {
    'senderName': 'John Doe',
    'senderAddress': '123 Main St',
    'senderCity': 'Anytown',
    'senderState': 'Delhi',
    'senderPincode': '110001',
    'senderMobile': '9876543210',
    'receiverName': 'Jane Smith',
    'receiverAddress': '456 Oak Ave',
    'receiverCity': 'Otherville',
    'receiverState': 'Maharashtra',
    'receiverPincode': '400001',
    'receiverMobile': '1234567890',
    'parcelType': 'Document',
    'parcelWeight': '0.5',
  };

  final user = UserModel(uid: 'test_uid', name: 'Test User', email: 'test@example.com', role: 'user');

  Widget createTestWidget() {
    return MultiProvider(
      providers: [
        Provider<BookingRepository>.value(value: mockBookingRepository),
        ChangeNotifierProvider<AuthProvider>.value(value: mockAuthProvider),
      ],
      child: MaterialApp(
        home: InheritedGoRouter(
          goRouter: mockGoRouter, // Use the mock GoRouter
          child: PaymentScreen(bookingDetails: bookingDetails),
        ),
      ),
    );
  }

  testWidgets('PaymentScreen processes payment and shows confirmation', (WidgetTester tester) async {
    // Arrange
    when(mockAuthProvider.authState).thenReturn(Authenticated(user));
    final docRef = FirebaseFirestore.instance.collection('orders').doc('test_order_id');
    when(mockBookingRepository.createOrder(any)).thenAnswer((_) async => docRef);

    // Act
    await tester.pumpWidget(createTestWidget());

    // Find and tap the payment button
    await tester.tap(find.text('Pay Now & Get Tracking ID'));
    await tester.pump(); // Show the loading indicator

    // Verify that createOrder was called
    verify(mockBookingRepository.createOrder(any)).called(1);
    
    await tester.pumpAndSettle(); // Settle all animations and dialogs

    // Verify the confirmation dialog is shown
    expect(find.text('Booking Confirmed!'), findsOneWidget);
    expect(find.text('test_order_id'), findsOneWidget);

    // Tap the track package button
    await tester.tap(find.text('Track Package'));
    await tester.pumpAndSettle();

    // Verify that the router navigated to the tracking page
    verify(mockGoRouter.go('/tracking')).called(1);
  });
}
