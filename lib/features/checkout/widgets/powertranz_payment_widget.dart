import 'package:flutter/material.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'dart:io' show Platform;
import 'package:get/get.dart';
import 'package:sixam_mart/features/checkout/screens/checkout_screen.dart';
import 'package:sixam_mart/util/dimensions.dart';
import 'package:sixam_mart/util/styles.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/foundation.dart';

class PowerTranzPaymentWidget extends StatefulWidget {
  final double? totalAmount;
  final Function(bool) paymentSuccessCallback;

  const PowerTranzPaymentWidget({super.key, required this.totalAmount, required this.paymentSuccessCallback});

  @override
  State<PowerTranzPaymentWidget> createState() => _PowerTranzPaymentWidgetState();
}

class _PowerTranzPaymentWidgetState extends State<PowerTranzPaymentWidget> {
  final _formKey = GlobalKey<FormState>();
  bool isLoading = false;
  bool iframeLoading = false;
  bool formSubmitted = false;

  String? iframeHtml;
  String? iframeUrl;
  String? statusMessage;
  bool? paymentSuccess;

  // User form fields
  String firstName = '';
  String lastName = '';
  String address = '';
  String city = '';
  String postalCode = '';
  String email = '';
  String phone = '';

  final TextEditingController phoneController = TextEditingController();
  InAppWebViewController? webViewController;

  @override
  void initState() {
    super.initState();
    paymentSuccess = false;
  }

  Future<void> initiatePayment() async {
    setState(() {
      isLoading = true;
      statusMessage = null;
      iframeHtml = null;
      iframeUrl = null;
    });

    try {
      final cleanedPhone = phone.replaceFirst('+', '');

      final response = await http.post(
        Uri.parse('https://payment.tropicaldelivery.com/initiate-payment'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          "amount": widget.totalAmount,
          "currency": "USD",
          "description": "Tropical Delivery Payment",
          "customer": {
            "firstName": firstName,
            "lastName": lastName,
            "address": address,
            "city": city,
            "postalCode": postalCode,
            "email": email,
            "phone": cleanedPhone,
          }
        }),
      );

      final data = json.decode(response.body);

      if (response.statusCode != 200) {
        throw Exception(data['error'] ?? 'Payment initiation failed');
      }

      setState(() {
        iframeHtml = data['redirectData'];
        iframeUrl = data['authenticateUrl'];
        formSubmitted = true;
        iframeLoading = true;
      });
    } catch (e) {
      setState(() {
        statusMessage = "Error: ${e.toString()}";
        paymentSuccess = false;
      });
    } finally {
      setState(() {
        isLoading = false;
      });
    }
  }

  Widget buildStatusMessage() {
    if (statusMessage == null) return const SizedBox.shrink();

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 16),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: paymentSuccess == true ? Colors.green[100] : Colors.red[100],
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        statusMessage!,
        style: TextStyle(
          color: paymentSuccess == true ? Colors.green[800] : Colors.red[800],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (!formSubmitted) ...[
            Form(
              key: _formKey,
              child: Column(
                children: [
                  buildTextField(label: "First Name", onSaved: (v) => firstName = v!),
                  buildTextField(label: "Last Name", onSaved: (v) => lastName = v!),
                  buildTextField(label: "Address Line 1", onSaved: (v) => address = v!),
                  buildTextField(label: "City", onSaved: (v) => city = v!),
                  buildTextField(label: "Postal Code", onSaved: (v) => postalCode = v!),
                  buildTextField(
                    label: "Email Address",
                    onSaved: (v) => email = v!,
                    keyboardType: TextInputType.emailAddress,
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    child: TextFormField(
                      controller: phoneController,
                      decoration: const InputDecoration(
                        labelText: "Phone Number",
                        prefixText: "+1 ",
                        border: OutlineInputBorder(),
                      ),
                      keyboardType: TextInputType.phone,
                      validator: (value) =>
                      value == null || value.isEmpty ? 'Required' : null,
                      onSaved: (value) {
                        phone = '+1${value!.trim()}';
                      },
                    ),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: isLoading
                          ? null
                          : () {
                        if (_formKey.currentState!.validate()) {
                          _formKey.currentState!.save();
                          initiatePayment();
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        backgroundColor: Theme.of(context).primaryColor,
                        foregroundColor: Colors.white,
                        disabledBackgroundColor: Theme.of(context).primaryColor.withOpacity(0.5),
                        disabledForegroundColor: Colors.white.withOpacity(0.5),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      child: Text(
                        isLoading ? "Processing..." : "Proceed to Payment",
                        style: robotoMedium.copyWith(
                          fontSize: Dimensions.fontSizeLarge,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
          buildStatusMessage(),
          if (iframeHtml != null || iframeUrl != null) ...[
            const SizedBox(height: 20),
            const Text("Payment Processing", style: TextStyle(fontWeight: FontWeight.bold)),
            const Text("Please complete your payment details below:"),
            const SizedBox(height: 10),
            Stack(
              alignment: Alignment.center,
              children: [
                SizedBox(
                  height: 500,
                  child: iframeHtml != null
                      ? InAppWebView(
                    key: ValueKey(iframeHtml),
                    initialData: InAppWebViewInitialData(data: iframeHtml!),
                    onWebViewCreated: (controller) {
                      webViewController = controller;
                    },
                    onLoadStart: (controller, url) {
                      setState(() {
                        iframeLoading = true;
                      });
                    },
                    onLoadStop: (controller, url) {
                      setState(() {
                        iframeLoading = false;
                      });
                      // Check for payment success/failure in URL
                      if (url != null) {
                        if (url.toString().contains('payment_success')) {
                          widget.paymentSuccessCallback(true);
                        } else if (url.toString().contains('payment_failed')) {
                          widget.paymentSuccessCallback(false);
                        }
                      }
                    },
                    gestureRecognizers: Set()
                      ..add(Factory<VerticalDragGestureRecognizer>(() => VerticalDragGestureRecognizer()))
                      ..add(Factory<HorizontalDragGestureRecognizer>(() => HorizontalDragGestureRecognizer()))
                      ..add(Factory<ScaleGestureRecognizer>(() => ScaleGestureRecognizer())),
                  )
                      : InAppWebView(
                    key: ValueKey(iframeUrl),
                    initialUrlRequest: URLRequest(
                      url: WebUri.uri(Uri.parse(iframeUrl!)),
                    ),
                    onWebViewCreated: (controller) {
                      webViewController = controller;
                    },
                    onLoadStart: (controller, url) {
                      setState(() {
                        iframeLoading = true;
                      });
                    },
                    onLoadStop: (controller, url) {
                      setState(() {
                        iframeLoading = false;
                      });
                      // Check for payment success/failure in URL
                      if (url != null) {
                        if (url.toString().contains('payment_success')) {
                          widget.paymentSuccessCallback(true);
                        } else if (url.toString().contains('payment_failed')) {
                          widget.paymentSuccessCallback(false);
                        }
                      }
                    },
                    gestureRecognizers: Set()
                      ..add(Factory<VerticalDragGestureRecognizer>(() => VerticalDragGestureRecognizer()))
                      ..add(Factory<HorizontalDragGestureRecognizer>(() => HorizontalDragGestureRecognizer()))
                      ..add(Factory<ScaleGestureRecognizer>(() => ScaleGestureRecognizer())),
                  ),
                ),
                if (iframeLoading)
                  const Positioned.fill(
                    child: ColoredBox(
                      color: Colors.white70,
                      child: Center(child: CircularProgressIndicator()),
                    ),
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget buildTextField({
    required String label,
    required FormFieldSetter<String> onSaved,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: TextFormField(
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        ),
        validator: (value) => value == null || value.isEmpty ? 'Required' : null,
        onSaved: onSaved,
        keyboardType: keyboardType,
      ),
    );
  }
}
