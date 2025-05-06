import 'package:flutter/material.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class PowerTranzPaymentWidget extends StatefulWidget {
  final double? totalAmount;

  const PowerTranzPaymentWidget({
    super.key,
    required this.totalAmount,
  });

  @override
  State<PowerTranzPaymentWidget> createState() => _PowerTranzPaymentWidgetState();
}

class _PowerTranzPaymentWidgetState extends State<PowerTranzPaymentWidget> {
  bool isLoading = false;
  String? iframeHtml;
  String? iframeUrl;
  String? statusMessage;
  bool? paymentSuccess;

  @override
  void initState() {
    super.initState();
    initiatePayment(widget.totalAmount);
  }

  Future<void> initiatePayment(double? amount) async {
    setState(() {
      isLoading = true;
      statusMessage = null;
      iframeHtml = null;
      iframeUrl = null;
    });

    try {
      final response = await http.post(
        Uri.parse('http://localhost:3000/initiate-payment'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          "amount": amount,
          "currency": "USD",
          "description": "Tropical Delivery Payment",
        }),
      );

      final data = json.decode(response.body);

      if (response.statusCode != 200) {
        throw Exception(data['error'] ?? 'Payment initiation failed');
      }

      setState(() {
        iframeHtml = data['redirectData'];
        iframeUrl = data['authenticateUrl'];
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
    if (statusMessage == null) return SizedBox.shrink();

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
    final theme = Theme.of(context);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Text("PowerTranz HPP Integration Test", style: theme.textTheme.headlineSmall),
          // const SizedBox(height: 16),
          // Card(
          //   color: Colors.grey[100],
          //   elevation: 1,
          //   shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          //   child: Padding(
          //     padding: const EdgeInsets.all(16.0),
          //     child: Column(
          //       crossAxisAlignment: CrossAxisAlignment.start,
          //       children: const [
          //         Text("Order Summary", style: TextStyle(fontWeight: FontWeight.bold)),
          //         SizedBox(height: 8),
          //         Text("Product: Test Product"),
          //         Text("Amount: \$10.00 USD"),
          //       ],
          //     ),
          //   ),
          // ),
          const SizedBox(height: 16),
          // ElevatedButton(
          //   onPressed: isLoading ? null : initiatePayment,
          //   child: Text(isLoading ? "Processing..." : "Proceed to Payment"),
          // ),
          buildStatusMessage(),
          if (iframeHtml != null || iframeUrl != null) ...[
            const SizedBox(height: 20),
            const Text("Payment Processing", style: TextStyle(fontWeight: FontWeight.bold)),
            const Text("Please complete your payment details below:"),
            const SizedBox(height: 10),
            SizedBox(
              height: 500,
              child: iframeHtml != null
                  ? InAppWebView(
                initialData: InAppWebViewInitialData(data: iframeHtml!),
              )
                  : InAppWebView(
                initialUrlRequest: URLRequest(
                  url: WebUri.uri(Uri.parse(iframeUrl!)),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
