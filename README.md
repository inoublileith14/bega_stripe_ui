# Bega Stripe UI

A comprehensive Flutter package providing reusable Stripe UI components with Supabase integration and Riverpod state management.

[![pub package](https://img.shields.io/pub/v/bega_stripe_ui.svg)](https://pub.dev/packages/bega_stripe_ui)
[![style: very good analysis](https://img.shields.io/badge/style-very_good_analysis-B22C89.svg)](https://pub.dev/packages/very_good_analysis)

## 🚀 Features

- **🎨 Pre-built UI Components**
  - `BegaCardInput` - Secure card input with validation
  - `BegaPaymentButton` - Payment sheet, Apple Pay, and Google Pay support
  
- **💳 Complete Stripe Integration**
  - Payment processing
  - Refunds and cancellations
  - Apple Pay and Google Pay support
  - 3D Secure authentication
  
- **📊 Supabase/PostgreSQL Integration**
  - Transaction logging
  - Real-time updates
  - Database seeding utilities
  
- **🔄 Riverpod State Management**
  - Reactive state updates
  - Error handling
  - Loading states
  
- **✅ Full Transaction Lifecycle**
  - Success, failure, refund, and cancellation handling
  - Comprehensive error handling
  - User-friendly error messages

## 📋 Requirements

- Flutter ≥ 3.0.0
- Dart ≥ 3.0.0
- iOS ≥ 11.0
- Android API ≥ 21

## 📦 Installation

Add `bega_stripe_ui` to your `pubspec.yaml`:

```yaml
dependencies:
  bega_stripe_ui: ^1.0.0
  flutter_riverpod: ^2.4.9
```

Then run:

```bash
flutter pub get
```

## ⚙️ Setup

### 1. Stripe Configuration

#### iOS Setup
Add to `ios/Runner/AppDelegate.swift`:

```swift
import Flutter
import UIKit
import Stripe

@main
@objc class AppDelegate: FlutterAppDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    GeneratedPluginRegistrant.register(with: self)
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }
}
```

#### Android Setup
Add to `android/app/src/main/AndroidManifest.xml`:

```xml
<activity android:name="com.reactnativestripesdk.StripeSdkModule" android:exported="true" />
```

### 2. Initialize Services

```dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:bega_stripe_ui/bega_stripe_ui.dart';

void main() {
  runApp(
    const ProviderScope(
      child: MyApp(),
    ),
  );
}

class MyApp extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return FutureBuilder(
      future: _initializeServices(ref),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const MaterialApp(
            home: Scaffold(
              body: Center(child: CircularProgressIndicator()),
            ),
          );
        }
        
        return MaterialApp(
          home: const PaymentScreen(),
        );
      },
    );
  }

  Future<void> _initializeServices(WidgetRef ref) async {
    // Initialize Stripe
    final stripeService = ref.read(stripeServiceProvider);
    await stripeService.initialize(
      publishableKey: 'pk_test_your_publishable_key',
      merchantIdentifier: 'merchant.your.app.identifier',
    );

    // Initialize Supabase (optional)
    final supabaseService = ref.read(supabaseServiceProvider);
    await supabaseService.initialize(
      url: 'https://your-project.supabase.co',
      anonKey: 'your-anon-key',
    );
  }
}
```

## 🎯 Usage

### Basic Payment Form

```dart
class PaymentScreen extends ConsumerStatefulWidget {
  @override
  ConsumerState<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends ConsumerState<PaymentScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Payment')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            // Card Input
            BegaCardInput(
              onCardChanged: (cardDetails) {
                print('Card updated: ${cardDetails.complete}');
              },
              onValidationChanged: (error) {
                print('Validation error: $error');
              },
            ),
            
            const SizedBox(height: 24),
            
            // Payment Button
            BegaPaymentButton(
              amount: 29.99,
              currency: 'usd',
              enableApplePay: true,
              enableGooglePay: true,
              onPaymentSuccess: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Payment successful!')),
                );
              },
              onPaymentFailure: (error) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Payment failed: $error')),
                );
              },
              onRefund: () {
                print('Refund processed');
              },
              onCancel: () {
                print('Payment canceled');
              },
            ),
          ],
        ),
      ),
    );
  }
}
```

## 📱 Example App

A complete example app is included in the `example/` folder. To run it:

```bash
cd example
flutter run
```

The example demonstrates:
- Complete payment flow
- Card validation
- Apple Pay and Google Pay
- Refunds and cancellations
- Error handling
- State management with Riverpod

## 🔧 Configuration Options

### BegaCardInput

| Parameter | Type | Default | Description |
|-----------|------|---------|-------------|
| `onCardChanged` | `ValueChanged<CardDetails>?` | `null` | Callback when card details change |
| `onValidationChanged` | `ValueChanged<String?>?` | `null` | Callback when validation state changes |
| `autofocus` | `bool` | `false` | Auto focus the input |
| `style` | `TextStyle?` | `null` | Custom text style |
| `showValidationErrors` | `bool` | `true` | Show validation error messages |

### BegaPaymentButton

| Parameter | Type | Default | Description |
|-----------|------|---------|-------------|
| `amount` | `double?` | `null` | Payment amount |
| `currency` | `String?` | `'usd'` | Payment currency |
| `enableApplePay` | `bool` | `false` | Enable Apple Pay |
| `enableGooglePay` | `bool` | `false` | Enable Google Pay |
| `onPaymentSuccess` | `VoidCallback?` | `null` | Success callback |
| `onPaymentFailure` | `ValueChanged<String>?` | `null` | Failure callback |
| `onRefund` | `VoidCallback?` | `null` | Refund callback |
| `onCancel` | `VoidCallback?` | `null` | Cancel callback |

## 🛠️ Error Handling

The package provides comprehensive error handling with user-friendly messages for common Stripe errors.

## 🌍 Supported Currencies

The package supports 25+ currencies including USD, EUR, GBP, CAD, AUD, JPY, and many more.

## 🤝 Contributing

Contributions are welcome! Please feel free to submit a Pull Request.

## 📄 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.
