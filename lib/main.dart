import 'package:flutter/material.dart';
import 'package:validation/form.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: const FirebaseOptions(
      apiKey: "AIzaSyDgxsL8Ibu3pBNg0cY15z0QwXgzP_U4PhQ",
      authDomain: "loan-verification-ab89c.firebaseapp.com",
      projectId: "loan-verification-ab89c",
      storageBucket: "loan-verification-ab89c.firebasestorage.app",
      messagingSenderId: "336970129100",
      appId: "1:336970129100:web:24e8e39673b86f8c21ac69",
    ),
  );
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: const CardForm(),
    );
  }
}
