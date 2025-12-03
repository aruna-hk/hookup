import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../services/payment_service.dart';

class SubscriptionPopup extends StatefulWidget {
  final VoidCallback onClose;
  final Function(String plan) onSubscribe;
  final String? authToken;

  const SubscriptionPopup({
    Key? key,
    required this.onClose,
    required this.onSubscribe,
    this.authToken,
  }) : super(key: key);

  @override
  State<SubscriptionPopup> createState() => _SubscriptionPopupState();
}

class _SubscriptionPopupState extends State<SubscriptionPopup> {
  String selectedPlan = 'monthly';
  String selectedPaymentMethod = 'card';
  String? selectedMobileProvider;
  bool isProcessing = false;
  
  final TextEditingController phoneController = TextEditingController();
  final PaymentService _paymentService = PaymentService();

  final Map<String, Map<String, dynamic>> plans = {
    'weekly': {
      'name': 'Weekly',
      'price': 2.99,
      'currency': 'USD',
      'localPrice': 399,
      'localCurrency': 'KES',
      'badge': 'STARTER',
      'badgeColor': Colors.blue,
      'features': [
        'Unlimited Likes',
        'See Who Likes You',
        'Unlimited Messages',
        'Verified Badge',
      ],
    },
    'monthly': {
      'name': 'Monthly',
      'price': 9.99,
      'currency': 'USD',
      'localPrice': 1299,
      'localCurrency': 'KES',
      'badge': 'POPULAR',
      'badgeColor': Colors.orange,
      'features': [
        'Unlimited Likes',
        'See Who Likes You',
        'Unlimited Messages',
        'Verified Badge',
        'Priority Support',
      ],
    },
    'lifetime': {
      'name': 'Lifetime',
      'price': 55,
      'currency': 'USD',
      'localPrice': 7150,
      'localCurrency': 'KES',
      'badge': 'BEST VALUE',
      'badgeColor': Colors.green,
      'features': [
        'All Monthly Features',
        'Lifetime Access',
        'Exclusive Events',
        'Early Feature Access',
        'Premium Support',
      ],
    },
  };

  final Map<String, Map<String, dynamic>> mobileProviders = {
    'mpesa': {
      'name': 'M-Pesa',
      'icon': Icons.phone_android,
      'color': Colors.green,
      'prefix': '254',
      'example': '712345678',
    },
    'airtel': {
      'name': 'Airtel Money',
      'icon': Icons.phone_android,
      'color': Colors.red,
      'prefix': '254',
      'example': '712345678',
    },
    'mtn': {
      'name': 'MTN Mobile Money',
      'icon': Icons.phone_android,
      'color': Colors.yellow.shade700,
      'prefix': '256',
      'example': '712345678',
    },
  };

  @override
  void dispose() {
    phoneController.dispose();
    super.dispose();
  }

  Future<void> _processPayment() async {
    if (widget.authToken == null) {
      _showError('Please login to subscribe');
      return;
    }

    if (selectedPaymentMethod == 'mobile' && selectedMobileProvider == null) {
      _showError('Please select a mobile money provider');
      return;
    }

    setState(() => isProcessing = true);

    try {
      if (selectedPaymentMethod == 'card') {
        await _processStripePayment();
      } else {
        await _processMobileMoneyPayment();
      }
    } catch (e) {
      _showError(e.toString());
    } finally {
      if (mounted) {
        setState(() => isProcessing = false);
      }
    }
  }

  Future<void> _processStripePayment() async {
    final plan = plans[selectedPlan]!;
    
    final paymentData = await _paymentService.createStripePayment(
      token: widget.authToken!,
      planId: selectedPlan,
      amount: plan['price'],
    );

    final success = await _paymentService.processStripePayment(
      clientSecret: paymentData['clientSecret'],
    );

    if (success) {
      widget.onSubscribe(selectedPlan);
      widget.onClose();
    } else {
      _showError('Payment cancelled or failed');
    }
  }

  Future<void> _processMobileMoneyPayment() async {
    final phone = phoneController.text.trim();
    
    if (phone.isEmpty) {
      _showError('Please enter your phone number');
      return;
    }

    if (!_isValidPhone(phone)) {
      _showError('Please enter a valid phone number');
      return;
    }

    final plan = plans[selectedPlan]!;
    
    final response = await _paymentService.initiateMpesaPayment(
      token: widget.authToken!,
      phoneNumber: phone,
      planId: selectedPlan,
      amount: plan['localPrice'].toDouble(),
    );

    final checkoutRequestId = response['CheckoutRequestID'];
    
    if (mounted) {
      _showMobileMoneyWaitingDialog(checkoutRequestId);
    }
  }

  bool _isValidPhone(String phone) {
    final cleaned = phone.replaceAll(RegExp(r'[^0-9]'), '');
    return RegExp(r'^254[17]\d{8}$').hasMatch(cleaned);
  }

  void _showMobileMoneyWaitingDialog(String checkoutRequestId) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => MobileMoneyWaitingDialog(
        checkoutRequestId: checkoutRequestId,
        authToken: widget.authToken!,
        providerName: mobileProviders[selectedMobileProvider]!['name'],
        onSuccess: () {
          Navigator.pop(context);
          widget.onSubscribe(selectedPlan);
          widget.onClose();
        },
        onFailure: (error) {
          Navigator.pop(context);
          _showError(error);
        },
      ),
    );
  }

  void _showError(String message) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: Colors.redAccent,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final blendedRed = Color.lerp(Colors.redAccent, Colors.pinkAccent, 0.65)!;

    return Container(
      margin: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.3),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        children: [
          // Header
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [blendedRed, Colors.pinkAccent],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(20),
                topRight: Radius.circular(20),
              ),
            ),
            child: Row(
              children: [
                const Icon(Icons.diamond, color: Colors.white, size: 32),
                const SizedBox(width: 12),
                const Expanded(
                  child: Text(
                    'Upgrade to Premium',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.close, color: Colors.white),
                  onPressed: widget.onClose,
                ),
              ],
            ),
          ),

          // Content
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Plan Selection with integrated features
                  ...plans.entries.map((entry) {
                    final isSelected = selectedPlan == entry.key;
                    final plan = entry.value;
                    
                    return GestureDetector(
                      onTap: () => setState(() => selectedPlan = entry.key),
                      child: Container(
                        margin: const EdgeInsets.only(bottom: 16),
                        decoration: BoxDecoration(
                          color: isSelected ? blendedRed.withOpacity(0.05) : Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: isSelected ? blendedRed : Colors.grey[300]!,
                            width: isSelected ? 3 : 1,
                          ),
                          boxShadow: isSelected ? [
                            BoxShadow(
                              color: blendedRed.withOpacity(0.2),
                              blurRadius: 12,
                              offset: const Offset(0, 4),
                            ),
                          ] : null,
                        ),
                        child: Column(
                          children: [
                            // Plan Header
                            Container(
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: isSelected ? blendedRed.withOpacity(0.1) : Colors.grey[50],
                                borderRadius: const BorderRadius.only(
                                  topLeft: Radius.circular(16),
                                  topRight: Radius.circular(16),
                                ),
                              ),
                              child: Row(
                                children: [
                                  Icon(
                                    isSelected ? Icons.check_circle : Icons.radio_button_unchecked,
                                    color: isSelected ? blendedRed : Colors.grey,
                                    size: 28,
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          children: [
                                            Text(
                                              plan['name'],
                                              style: TextStyle(
                                                fontWeight: FontWeight.bold,
                                                fontSize: 20,
                                                color: isSelected ? blendedRed : Colors.black87,
                                              ),
                                            ),
                                            const SizedBox(width: 8),
                                            Container(
                                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                              decoration: BoxDecoration(
                                                color: plan['badgeColor'],
                                                borderRadius: BorderRadius.circular(6),
                                              ),
                                              child: Text(
                                                plan['badge'],
                                                style: const TextStyle(
                                                  color: Colors.white,
                                                  fontSize: 10,
                                                  fontWeight: FontWeight.bold,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 6),
                                        Row(
                                          children: [
                                            Text(
                                              selectedPaymentMethod == 'card'
                                                  ? '\$${plan['price']}'
                                                  : '${plan['localCurrency']} ${plan['localPrice']}',
                                              style: TextStyle(
                                                fontSize: 24,
                                                fontWeight: FontWeight.bold,
                                                color: isSelected ? blendedRed : Colors.black87,
                                              ),
                                            ),
                                            const SizedBox(width: 8),
                                            Text(
                                              selectedPaymentMethod == 'card'
                                                  ? plan['currency']
                                                  : plan['localCurrency'],
                                              style: TextStyle(
                                                fontSize: 14,
                                                color: Colors.grey[600],
                                              ),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            
                            // Features List
                            Padding(
                              padding: const EdgeInsets.all(16),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  ...plan['features'].map<Widget>((feature) {
                                    return Padding(
                                      padding: const EdgeInsets.only(bottom: 10),
                                      child: Row(
                                        children: [
                                          Icon(
                                            Icons.check_circle,
                                            color: blendedRed,
                                            size: 20,
                                          ),
                                          const SizedBox(width: 10),
                                          Expanded(
                                            child: Text(
                                              feature,
                                              style: const TextStyle(
                                                fontSize: 14,
                                                height: 1.4,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    );
                                  }).toList(),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }).toList(),

                  const SizedBox(height: 24),

                  // Payment Method Selection
                  const Text(
                    'Payment Method',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),
                  
                  Row(
                    children: [
                      Expanded(
                        child: _buildPaymentMethodCard(
                          'card',
                          'Card Payment',
                          Icons.credit_card,
                          blendedRed,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _buildPaymentMethodCard(
                          'mobile',
                          'Mobile Money',
                          Icons.phone_android,
                          blendedRed,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 20),

                  // Mobile Money Provider Selection
                  if (selectedPaymentMethod == 'mobile') ...[
                    const Text(
                      'Select Provider',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),
                    ...mobileProviders.entries.map((entry) {
                      final isSelected = selectedMobileProvider == entry.key;
                      final provider = entry.value;
                      
                      return GestureDetector(
                        onTap: () => setState(() => selectedMobileProvider = entry.key),
                        child: Container(
                          margin: const EdgeInsets.only(bottom: 10),
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: isSelected ? blendedRed.withOpacity(0.1) : Colors.grey[50],
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: isSelected ? blendedRed : Colors.grey[300]!,
                              width: isSelected ? 2 : 1,
                            ),
                          ),
                          child: Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  color: provider['color'].withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Icon(
                                  provider['icon'],
                                  color: provider['color'],
                                  size: 24,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  provider['name'],
                                  style: TextStyle(
                                    fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                                    fontSize: 15,
                                    color: isSelected ? blendedRed : Colors.black87,
                                  ),
                                ),
                              ),
                              Icon(
                                isSelected ? Icons.radio_button_checked : Icons.radio_button_unchecked,
                                color: isSelected ? blendedRed : Colors.grey,
                              ),
                            ],
                          ),
                        ),
                      );
                    }).toList(),
                    
                    const SizedBox(height: 16),

                    // Phone Number Input
                    if (selectedMobileProvider != null) ...[
                      TextField(
                        controller: phoneController,
                        keyboardType: TextInputType.phone,
                        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                        decoration: InputDecoration(
                          labelText: 'Phone Number',
                          hintText: '${mobileProviders[selectedMobileProvider]!['prefix']}${mobileProviders[selectedMobileProvider]!['example']}',
                          prefixIcon: Icon(Icons.phone, color: blendedRed),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide(color: blendedRed, width: 2),
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Enter your ${mobileProviders[selectedMobileProvider]!['name']} number',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey[600],
                        ),
                      ),
                    ],
                  ],
                ],
              ),
            ),
          ),

          // Subscribe Button
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.grey[50],
              borderRadius: const BorderRadius.only(
                bottomLeft: Radius.circular(20),
                bottomRight: Radius.circular(20),
              ),
            ),
            child: SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton(
                onPressed: isProcessing ? null : _processPayment,
                style: ElevatedButton.styleFrom(
                  backgroundColor: blendedRed,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  elevation: 0,
                ),
                child: isProcessing
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2,
                        ),
                      )
                    : Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.lock, size: 18),
                          const SizedBox(width: 8),
                          Text(
                            'Subscribe Now',
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPaymentMethodCard(
    String method,
    String label,
    IconData icon,
    Color blendedRed,
  ) {
    final isSelected = selectedPaymentMethod == method;
    return GestureDetector(
      onTap: () => setState(() {
        selectedPaymentMethod = method;
        if (method == 'card') {
          selectedMobileProvider = null;
        }
      }),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isSelected ? blendedRed.withOpacity(0.1) : Colors.grey[50],
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? blendedRed : Colors.grey[300]!,
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Column(
          children: [
            Icon(
              icon,
              color: isSelected ? blendedRed : Colors.grey,
              size: 36,
            ),
            const SizedBox(height: 10),
            Text(
              label,
              style: TextStyle(
                color: isSelected ? blendedRed : Colors.grey[700],
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                fontSize: 13,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

// Mobile Money Waiting Dialog
class MobileMoneyWaitingDialog extends StatefulWidget {
  final String checkoutRequestId;
  final String authToken;
  final String providerName;
  final VoidCallback onSuccess;
  final Function(String) onFailure;

  const MobileMoneyWaitingDialog({
    Key? key,
    required this.checkoutRequestId,
    required this.authToken,
    required this.providerName,
    required this.onSuccess,
    required this.onFailure,
  }) : super(key: key);

  @override
  State<MobileMoneyWaitingDialog> createState() => _MobileMoneyWaitingDialogState();
}

class _MobileMoneyWaitingDialogState extends State<MobileMoneyWaitingDialog> {
  final PaymentService _paymentService = PaymentService();
  int _secondsElapsed = 0;
  bool _checking = true;

  @override
  void initState() {
    super.initState();
    _startChecking();
  }

  void _startChecking() async {
    for (int i = 0; i < 20 && _checking; i++) {
      await Future.delayed(const Duration(seconds: 3));
      
      if (!_checking || !mounted) break;

      setState(() => _secondsElapsed += 3);

      try {
        final status = await _paymentService.checkMpesaStatus(
          token: widget.authToken,
          checkoutRequestId: widget.checkoutRequestId,
        );

        if (status['ResultCode'] == 0) {
          widget.onSuccess();
          return;
        } else if (status['ResultCode'] != null && status['ResultCode'] != 1032) {
          widget.onFailure(status['ResultDesc'] ?? 'Payment failed');
          return;
        }
      } catch (e) {
        // Continue checking
      }
    }

    if (_checking) {
      widget.onFailure('Payment timeout. Please try again.');
    }
  }

  @override
  void dispose() {
    _checking = false;
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      contentPadding: const EdgeInsets.all(24),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.green.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.phone_android,
              color: Colors.green,
              size: 48,
            ),
          ),
          const SizedBox(height: 24),
          Text(
            'Waiting for ${widget.providerName} payment...',
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 12),
          Text(
            'Please enter your PIN on your phone to complete the payment.',
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey[600],
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),
          const CircularProgressIndicator(),
          const SizedBox(height: 16),
          Text(
            '${_secondsElapsed}s elapsed',
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey,
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () {
            _checking = false;
            Navigator.pop(context);
          },
          child: const Text('Cancel'),
        ),
      ],
    );
  }
}
