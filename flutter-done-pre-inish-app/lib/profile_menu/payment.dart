import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hireup/main.dart'; // عشان themeNotifier

class PaymentScreen extends StatefulWidget {
  const PaymentScreen({super.key});

  @override
  State<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<PaymentScreen> {
  final _formKey = GlobalKey<FormState>();

  final TextEditingController _cardNumberController = TextEditingController();
  final TextEditingController _expiryController = TextEditingController();
  final TextEditingController _cvvController = TextEditingController();

  final Color primaryGreen = const Color(0xff35CA60);

  @override
  void dispose() {
    _cardNumberController.dispose();
    _expiryController.dispose();
    _cvvController.dispose();
    super.dispose();
  }

  void _submitPayment() {
    if (_formKey.currentState!.validate()) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Processing Payment...')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: themeNotifier,
      builder: (context, currentMode, _) {
        bool isDark;
        if (currentMode == ThemeMode.system) {
          isDark = MediaQuery.of(context).platformBrightness == Brightness.dark;
        } else {
          isDark = currentMode == ThemeMode.dark;
        }

        // ألوان خلفية الشاشة (بريميوم كحلي أو أسود عميق)
        final Color darkBlue = isDark
            ? const Color(0xFF121212)
            : const Color(0xFF1A1D3D);
        final Color fieldBg = Colors.white.withOpacity(0.08);

        return Scaffold(
          backgroundColor: darkBlue,
          body: SafeArea(
            child: SingleChildScrollView(
              padding: EdgeInsets.all(24.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  IconButton(
                    icon: Icon(
                      Icons.arrow_back_ios_new,
                      color: primaryGreen,
                      size: 22.sp,
                    ),
                    onPressed: () => Navigator.pop(context),
                  ),
                  SizedBox(height: 20.h),

                  Center(
                    child: Column(
                      children: [
                        Container(
                          height: 90.h,
                          width: 90.w,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: LinearGradient(
                              colors: [
                                primaryGreen.withOpacity(0.8),
                                primaryGreen.withOpacity(0.3),
                              ],
                            ),
                          ),
                          child: Icon(
                            Icons.payment_rounded,
                            size: 45.sp,
                            color: Colors.white,
                          ),
                        ),
                        SizedBox(height: 20.h),
                        Text(
                          'Complete Your Payment',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 26.sp,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        SizedBox(height: 8.h),
                        Text(
                          'Secure and fast payment with your preferred method',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Colors.white.withOpacity(0.6),
                            fontSize: 14.sp,
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: 30.h),

                  // ===== Card Details Form =====
                  Form(
                    key: _formKey,
                    child: Container(
                      padding: EdgeInsets.all(24.w),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.05),
                        borderRadius: BorderRadius.circular(18.r),
                        border: Border.all(
                          color: Colors.white.withOpacity(0.05),
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Card Details',
                            style: TextStyle(
                              color: primaryGreen,
                              fontSize: 20.sp,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          SizedBox(height: 20.h),
                          _buildInputField(
                            'Card Number',
                            'XXXX XXXX XXXX XXXX',
                            _cardNumberController,
                            fieldBg,
                            (value) {
                              if (value == null || value.isEmpty)
                                return 'Required';
                              if (value.replaceAll(' ', '').length != 16)
                                return 'Must be 16 digits';
                              return null;
                            },
                          ),
                          SizedBox(height: 15.h),
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: _buildInputField(
                                  'Expiry Date',
                                  'MM/YY',
                                  _expiryController,
                                  fieldBg,
                                  (value) {
                                    if (value == null || value.isEmpty)
                                      return 'Required';
                                    if (!RegExp(
                                      r'^(0[1-9]|1[0-2])\/\d{2}$',
                                    ).hasMatch(value))
                                      return 'Invalid';
                                    return null;
                                  },
                                ),
                              ),
                              SizedBox(width: 15.w),
                              Expanded(
                                child: _buildInputField(
                                  'CVV',
                                  'XXX',
                                  _cvvController,
                                  fieldBg,
                                  (value) {
                                    if (value == null || value.isEmpty)
                                      return 'Required';
                                    if (value.length != 3) return 'Invalid';
                                    return null;
                                  },
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: 25.h),
                          SizedBox(
                            width: double.infinity,
                            height: 56.h,
                            child: ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: primaryGreen,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(18.r),
                                ),
                                elevation: 0,
                              ),
                              onPressed: _submitPayment,
                              child: Text(
                                'Pay \$19.99',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16.sp,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  SizedBox(height: 30.h),

                  Center(
                    child: Text(
                      'Or pay with',
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.6),
                        fontSize: 14.sp,
                      ),
                    ),
                  ),
                  SizedBox(height: 15.h),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      _buildPayOption(
                        Icons.account_balance_wallet,
                        'Wallet',
                        primaryGreen,
                      ),
                      _buildPayOption(Icons.paypal, 'PayPal', primaryGreen),
                      _buildPayOption(Icons.credit_card, 'Card', primaryGreen),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildInputField(
    String label,
    String hint,
    TextEditingController controller,
    Color fieldBg,
    String? Function(String?) validator,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            color: primaryGreen,
            fontWeight: FontWeight.bold,
            fontSize: 14.sp,
          ),
        ),
        SizedBox(height: 8.h),
        TextFormField(
          controller: controller,
          validator: validator,
          style: const TextStyle(color: Colors.white),
          keyboardType: TextInputType.number,
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: const TextStyle(color: Colors.white38),
            filled: true,
            fillColor: fieldBg,
            contentPadding: EdgeInsets.symmetric(
              horizontal: 15.w,
              vertical: 15.h,
            ),
            errorStyle: const TextStyle(color: Colors.redAccent),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12.r),
              borderSide: BorderSide.none,
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12.r),
              borderSide: BorderSide(color: primaryGreen, width: 1),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12.r),
              borderSide: const BorderSide(color: Colors.redAccent, width: 1),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildPayOption(IconData icon, String title, Color primaryGreen) {
    return Column(
      children: [
        Container(
          padding: EdgeInsets.all(15.w),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.05),
            borderRadius: BorderRadius.circular(15.r),
          ),
          child: Icon(icon, color: primaryGreen, size: 30.sp),
        ),
        SizedBox(height: 8.h),
        Text(
          title,
          style: TextStyle(color: primaryGreen, fontSize: 12.sp),
        ),
      ],
    );
  }
}
