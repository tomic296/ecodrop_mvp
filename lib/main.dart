import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'servisi/wrapper.dart';

void main() async{
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  runApp(MaterialApp(home: Wrapper(), theme: ThemeData(useMaterial3: true, fontFamily: 'Inter',)));
}