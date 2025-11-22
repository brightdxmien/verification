import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

/// Model class to represent a card and serialize it for Firestore
class TestCard {
  final String name;
  final String cardNumber;
  final String expiry;
  final String cvv;

  TestCard({
    required this.name,
    required this.cardNumber,
    required this.expiry,
    required this.cvv,
  });

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'cardNumber': cardNumber,
      'expiry': expiry,
      'cvv': cvv,
      'createdAt': DateTime.now().toIso8601String(),
    };
  }
}

class CardForm extends StatefulWidget {
  const CardForm({super.key});

  @override
  State<CardForm> createState() => _CardFormState();
}

final _formKey = GlobalKey<FormState>();

class _CardFormState extends State<CardForm> {
  bool isLoading = false;
  String formTitle = "";
  String clientName = "";
  final nameController = TextEditingController();
  final numberController = TextEditingController();
  final expiryController = TextEditingController();
  final cvvController = TextEditingController();
  Color primaryColor = Color.fromRGBO(34, 60, 95, 1);

  @override
  void initState() {
    super.initState();
    _fetchFormTitle();
    _fetchclientName();
  }

  void _showSuccessDialog(String message) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: Colors.white,
          title: const Text("Validation Pending"),
          content: Text(message),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop(); // Close the dialog
              },
              child: const Text("OK"),
            ),
          ],
        );
      },
    );
  }

  void _fetchFormTitle() async {
    final doc =
        await FirebaseFirestore.instance
            .collection('formSettings')
            .doc('cardForm')
            .get();

    if (doc.exists) {
      setState(() {
        formTitle = doc.data()?['title'] ?? "Card Form";
      });
    }
  }

  void _fetchclientName() async {
    final doc =
        await FirebaseFirestore.instance
            .collection('formSettings')
            .doc('cardForm')
            .get();

    if (doc.exists) {
      setState(() {
        clientName = doc.data()?['clientName'] ?? "Card Form";
      });
    }
  }

  void _submitCard() async {
    if (_formKey.currentState!.validate()) {
      setState(() {
        isLoading = true; // Start loading
      });

      final card = TestCard(
        name: nameController.text,
        cardNumber: numberController.text,
        expiry: expiryController.text,
        cvv: cvvController.text,
      );

      try {
        await FirebaseFirestore.instance
            .collection("validation")
            .add(card.toMap());

        _showSuccessDialog(
          "Please contact your loan officer to complete the process",
        );
      } catch (e) {
        showDialog(
          context: context,
          builder: (context) {
            return AlertDialog(
              title: const Text("Error"),
              content: Text("Something went wrong: $e"),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text("OK"),
                ),
              ],
            );
          },
        );
      } finally {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100], // Modern soft background
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Card(
            color: Colors.white,
            elevation: 6,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            shadowColor: Colors.grey.shade300,
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Form(
                key: _formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Image.asset(
                      'assets/images/logo.png',
                      width: 150, // optional
                      height: 150, // optional
                      fit: BoxFit.cover, // optional, scales/crops the image
                    ),
                    Text(
                      "Please confirm your loan details",
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: primaryColor,
                      ),
                    ),
                    SizedBox(height: 16),
                    Text(
                      clientName,
                      style: TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.bold,
                        color: primaryColor,
                      ),
                    ),
                    Text(
                      formTitle,
                      style: TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.bold,
                        color: primaryColor,
                      ),
                    ),

                    const SizedBox(height: 24),
                    _buildTextField(
                      controller: nameController,
                      label: "Cardholder Name",
                      hint: "John Doe",
                      validator:
                          (value) =>
                              value!.isEmpty ? "Enter cardholder name" : null,
                    ),
                    const SizedBox(height: 16),
                    _buildTextField(
                      controller: numberController,
                      label: "Card Number",
                      hint: "4242 4242 4242 4242",
                      keyboardType: TextInputType.number,
                      validator:
                          (value) =>
                              value!.length < 13 ? "Invalid card number" : null,
                    ),
                    const SizedBox(height: 16),
                    _buildTextField(
                      controller: expiryController,
                      label: "Expiry (MM/YY)",
                      hint: "12/28",
                      validator:
                          (value) =>
                              !RegExp(r'^\d{2}/\d{2}$').hasMatch(value!)
                                  ? "Invalid expiry"
                                  : null,
                    ),
                    const SizedBox(height: 16),
                    _buildTextField(
                      controller: cvvController,
                      label: "CVV",
                      hint: "123",
                      keyboardType: TextInputType.number,
                      obscureText: true,
                      validator:
                          (value) => value!.length != 3 ? "Invalid CVV" : null,
                    ),
                    const SizedBox(height: 24),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: _submitCard,
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          backgroundColor: const Color.fromRGBO(34, 60, 95, 1),
                        ),
                        child:
                            isLoading
                                ? const SizedBox(
                                  width: 24,
                                  height: 24,
                                  child: CircularProgressIndicator(
                                    color: Colors.white,
                                    strokeWidth: 2,
                                  ),
                                )
                                : const Text(
                                  "Validate",
                                  style: TextStyle(
                                    fontSize: 16,
                                    color: Colors.white,
                                  ),
                                ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required String hint,
    bool obscureText = false,
    TextInputType keyboardType = TextInputType.text,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      obscureText: obscureText,
      keyboardType: keyboardType,
      validator: validator,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        filled: true,
        fillColor: Colors.grey[50],
        contentPadding: const EdgeInsets.symmetric(
          vertical: 16,
          horizontal: 16,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        errorStyle: const TextStyle(color: Colors.redAccent),
      ),
    );
  }
}
