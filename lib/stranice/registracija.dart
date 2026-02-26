import 'package:flutter/material.dart';
import '../servisi/auth_service.dart';

class SignUpPage extends StatefulWidget {
  const SignUpPage({super.key});

  @override
  _SignUpPageState createState() => _SignUpPageState();
}

class _SignUpPageState extends State<SignUpPage> {
  final AuthService _auth = AuthService();
  
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _firstNameController = TextEditingController();
  final TextEditingController _lastNameController = TextEditingController();
  
  bool _isLoading = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color.fromRGBO(241, 255, 240, 1),
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.transparent,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Color.fromRGBO(21, 110, 12, 1)),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 30.0, vertical: 20.0),
          child: Column(
            children: [
              Image.asset('assets/logo.png', height: 120, width: 120,),
              const SizedBox(height: 20),
              const Text(
                "Novi nalog",
                style: TextStyle(fontSize: 36, fontWeight: FontWeight.bold, color: Color.fromRGBO(21, 110, 12, 1)),
              ),
              const Text(
                "Pridruži se zajednici i počni da sakupljaš poene!",
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 14, color: Color.fromRGBO(123, 140, 101, 1)),
              ),
              const SizedBox(height: 40),

              TextField(
                controller: _firstNameController,
                decoration: InputDecoration(
                  filled: true,
                  fillColor: const Color.fromRGBO(226, 255, 224, 1),
                  labelText: 'Ime',
                  labelStyle: const TextStyle(color: Color.fromRGBO(123, 140, 101, 1)),
                  floatingLabelStyle: const TextStyle(color: Color.fromRGBO(21, 110, 12, 1), fontWeight: FontWeight.bold),
                  prefixIcon: const Icon(Icons.person_outline, color: Color.fromRGBO(21, 110, 12, 1)),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(30), borderSide: BorderSide.none),
                ),
              ),
              const SizedBox(height: 20),

              TextField(
                controller: _lastNameController,
                decoration: InputDecoration(
                  filled: true,
                  fillColor: const Color.fromRGBO(226, 255, 224, 1),
                  labelText: 'Prezime',
                  labelStyle: const TextStyle(color: Color.fromRGBO(123, 140, 101, 1)),
                  floatingLabelStyle: const TextStyle(color: Color.fromRGBO(21, 110, 12, 1), fontWeight: FontWeight.bold),
                  prefixIcon: const Icon(Icons.person_outline, color: Color.fromRGBO(21, 110, 12, 1)),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(30), borderSide: BorderSide.none),
                  focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(30), borderSide: const BorderSide(color: Color.fromRGBO(21, 110, 12, 1))),
                ),
              ),
              const SizedBox(height: 20),

              TextField(
                controller: _emailController,
                decoration: InputDecoration(
                  filled: true,
                  fillColor: const Color.fromRGBO(226, 255, 224, 1),
                  labelText: 'Mejl adresa',
                  labelStyle: const TextStyle(color: Color.fromRGBO(123, 140, 101, 1)),
                  floatingLabelStyle: const TextStyle(color: Color.fromRGBO(21, 110, 12, 1), fontWeight: FontWeight.bold),
                  prefixIcon: const Icon(Icons.email_outlined, color: Color.fromRGBO(21, 110, 12, 1)),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(30), borderSide: BorderSide.none),
                  focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(30), borderSide: const BorderSide(color: Color.fromRGBO(21, 110, 12, 1))),
                ),
              ),
              const SizedBox(height: 20),

              TextField(
                controller: _passwordController,
                obscureText: true,
                decoration: InputDecoration(
                  filled: true,
                  fillColor: const Color.fromRGBO(226, 255, 224, 1),
                  labelText: 'Lozinka',
                  labelStyle: const TextStyle(color: Color.fromRGBO(123, 140, 101, 1)),
                  floatingLabelStyle: const TextStyle(color: Color.fromRGBO(21, 110, 12, 1), fontWeight: FontWeight.bold),
                  prefixIcon: const Icon(Icons.lock_outline, color: Color.fromRGBO(21, 110, 12, 1)),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(30), borderSide: BorderSide.none),
                  focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(30), borderSide: const BorderSide(color: Color.fromRGBO(21, 110, 12, 1))),
                ),
              ),
              const SizedBox(height: 40),

              SizedBox(
                width: double.infinity,
                height: 55,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color.fromRGBO(19, 232, 14, 1),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                    elevation: 5,
                  ),
                  onPressed: _isLoading ? null : _handleSignUp,
                  child: _isLoading 
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text(
                        'REGISTRUJ SE', 
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white)
                      ),
                ),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  void _handleSignUp() async {
    setState(() => _isLoading = true);
    
    var result = await _auth.signUp(
      _emailController.text, 
      _passwordController.text,
      _firstNameController.text,
      _lastNameController.text
    );

    if (result == null && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Greška pri registraciji. Proveri podatke.')),
      );
    } else if (mounted) {
      Navigator.pop(context);
    }
    
    setState(() => _isLoading = false);
  }
}