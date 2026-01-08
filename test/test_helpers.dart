
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

// This is a helper function to mock Firebase initialization in tests.
// It intercepts the call to Firebase.initializeApp and returns a mock instance,
// allowing widgets that depend on Firebase to be tested without a real Firebase project.
Future<void> setupFirebaseCoreMocks() async {
  TestWidgetsFlutterBinding.ensureInitialized();

  // Mock the FirebaseCoreHostApi
  const MethodChannel channel = MethodChannel('dev.flutter.pigeon.firebase_core_platform_interface.FirebaseCoreHostApi');
  TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
      .setMockMethodCallHandler(channel, (MethodCall methodCall) async {
    if (methodCall.method == 'initializeCore') {
      return {
        'name': '[DEFAULT]',
        'options': {
          'apiKey': '123',
          'appId': '1:123:android:123',
          'messagingSenderId': '123',
          'projectId': 'test',
        },
        'pluginConstants': {},
      };
    }
    if (methodCall.method == 'apps') {
      return [
        {
          'name': '[DEFAULT]',
          'options': {
            'apiKey': '123',
            'appId': '1:123:android:123',
            'messagingSenderId': '123',
            'projectId': 'test',
          },
          'pluginConstants': {},
        }
      ];
    }
    return null;
  });

  // Mock the old Firebase#initializeApp method for backwards compatibility
  const MethodChannel oldChannel = MethodChannel('plugins.flutter.io/firebase_core');
  TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
      .setMockMethodCallHandler(oldChannel, (MethodCall methodCall) async {
    if (methodCall.method == 'Firebase#initializeApp') {
      return {
        'name': methodCall.arguments['appName'],
        'options': methodCall.arguments['options'],
        'pluginConstants': {},
      };
    }
    if (methodCall.method == 'Firebase#apps') {
      return [
        {
          'name': methodCall.arguments['appName'],
          'options': methodCall.arguments['options'],
          'pluginConstants': {},
        }
      ];
    }
    return null;
  });

  await Firebase.initializeApp();
}
