import 'package:flutter/material.dart';
import '../servisi/auth_service.dart';
import 'registracija.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  _LoginPageState createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final AuthService _auth = AuthService();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  bool _isLoading = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color.fromRGBO(241, 255, 240, 1),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 30.0, vertical: 120.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Image.asset('assets/logo.png', height: 120, width: 120,),
              const SizedBox(height: 50),
              const Text(
                "Dobrodošli nazad",
                style: TextStyle(fontSize: 36, fontWeight: FontWeight.bold, color: Color.fromRGBO(21, 110, 12, 1)),
              ),
              const Text(
                "Prijavite se da nastavite sa reciklažom",
                style: TextStyle(fontSize: 14, color: Color.fromRGBO(123, 140, 101, 1)),
              ),
              const SizedBox(height: 50),

              TextField(
                controller: _emailController,
                decoration: InputDecoration(
                  filled: true,
                  fillColor: Color.fromRGBO(226, 255, 224, 1),
                  labelText: 'Mejl adresa',
                  labelStyle: const TextStyle(color: Color.fromRGBO(123, 140, 101, 1),),
                  floatingLabelStyle: const TextStyle(color: Color.fromRGBO(21, 110, 12, 1),fontWeight: FontWeight.bold,),
                  prefixIcon: const Icon(Icons.email_outlined),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(30), borderSide: BorderSide.none),
                ),
              ),
              const SizedBox(height: 20),

              TextField(
                controller: _passwordController,
                obscureText: true,
                decoration: InputDecoration(
                  filled: true,
                  fillColor: Color.fromRGBO(226, 255, 224, 1),
                  labelText: 'Lozinka',
                  labelStyle: const TextStyle(color: Color.fromRGBO(123, 140, 101, 1),),
                  floatingLabelStyle: const TextStyle(color: Color.fromRGBO(21, 110, 12, 1),fontWeight: FontWeight.bold,),
                  prefixIcon: const Icon(Icons.lock_outline),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(30), borderSide: BorderSide.none),
                ),
              ),
              const SizedBox(height: 30),

              SizedBox(
                width: double.infinity,
                height: 55,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color.fromRGBO(19, 232, 14, 1),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                    elevation: 5,
                  ),
                  onPressed: _isLoading ? null : () async {
                    setState(() => _isLoading = true);
                    var user = await _auth.signIn(_emailController.text, _passwordController.text);
                    if (user == null && mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text("Greška pri prijavi. Proverite podatke.")),
                      );
                    }
                    setState(() => _isLoading = false);
                  },
                  child: _isLoading 
                    ? const CircularProgressIndicator(color: Colors.white) 
                    : const Text('ULOGUJ SE', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color.fromRGBO(255, 255, 255, 1))),
                ),
              ),
              
              const SizedBox(height: 20),
              TextButton(
                onPressed: () {
                  Navigator.push(context, MaterialPageRoute(builder: (context) => SignUpPage()));
                },
                child: const Text('Nemaš nalog? Registruj se ovde', style: TextStyle(color: Color.fromRGBO(19, 232, 14, 1))),
              ),
            ],
          ),
        ),
      ),
    );
  }
}