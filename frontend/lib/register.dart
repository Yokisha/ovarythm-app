import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:my_flutter_app/user.dart';
import 'package:my_flutter_app/userprovider.dart';
import 'GoogleSignInService.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

class MyRegister extends StatefulWidget {
  const MyRegister({super.key});

  @override
  State<MyRegister> createState() => _MyRegisterState();
}

class _MyRegisterState extends State<MyRegister> {
  bool _obscureTextPassword = true;
  bool _obscureTextConfirmPassword = true;

  final TextEditingController _controllerName = TextEditingController();
  final TextEditingController _controllerEmail = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmPasswordController = TextEditingController();

  Future<void> firebaseCreateUserWithEmailAndPassword() async {
    String name = _controllerName.text.trim();
    String email = _controllerEmail.text.trim();
    String password = _passwordController.text.trim();

    if (name.isEmpty || email.isEmpty || password.isEmpty) {
      _showErrorDialog("All fields are required.");
      return;
    }

    if (password.length < 6) {
      _showErrorDialog("Password must be at least 6 characters long.");
      return;
    }

    try {
      UserCredential userCredential = await FirebaseAuth.instance.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      final userCredentials = UserCredentials(
        uid: userCredential.user!.uid,
        email: email,
        name: '',
      );

      Provider.of<UserProvider>(context, listen: false).setUser(userCredentials);

      await FirebaseFirestore.instance.collection('users').doc(userCredential.user!.uid).set({
        'name': name,
        'email': email,
        'createdAt': DateTime.now(),
      });
      Navigator.pushReplacementNamed(context, 'askDetails');
    } on FirebaseAuthException catch (e) {
      _showErrorDialog(e.message ?? 'An error occurred. Please try again.');
    } catch (e) {
      _showErrorDialog("An unexpected error occurred. Please try again.");
    }
  }

  void _validatePasswords() {
    if (_passwordController.text != _confirmPasswordController.text) {
      _showErrorDialog("Passwords do not match.");
    } else {
      firebaseCreateUserWithEmailAndPassword();
    }
  }

  void _showErrorDialog(String message) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text("Error"),
          content: Text(message),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text("OK"),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        image: DecorationImage(
          image: AssetImage('assets/signup.png'),
          fit: BoxFit.cover,
        ),
      ),
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: Stack(
          children: [
            Positioned(
              top: 80,
              left: 10,
              child: IconButton(
                icon: const Icon(Icons.arrow_back_ios_new),
                color: const Color.fromARGB(255, 137, 87, 87),
                onPressed: () => Navigator.pop(context),
              ),
            ),
            Positioned(
              top: 240,
              left: 30,
              child: Text(
                'Create New Account',
                style: GoogleFonts.deliusSwashCaps(
                  color: Color.fromARGB(255, 137, 87, 87),
                  fontSize: 35,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            Container(
              padding: EdgeInsets.only(
                top: MediaQuery.of(context).size.height * 0.36,
                right: 35,
                left: 35,
              ),
              child: Column(
                children: [
                  _buildTextField(_controllerName, 'Name'),
                  const SizedBox(height: 20),
                  _buildTextField(_controllerEmail, 'Email'),
                  const SizedBox(height: 20),
                  _buildTextField(_passwordController, 'New Password', isPassword: true),
                  const SizedBox(height: 20),
                  _buildTextField(_confirmPasswordController, 'Confirm Password', isPassword: true),
                  const SizedBox(height: 40),
                  ElevatedButton(
                    onPressed: _validatePasswords,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color.fromARGB(255, 137, 87, 87),
                      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 20),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                      ),
                    ),
                    child: const Text(
                      'Register',
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTextField(TextEditingController controller, String hintText, {bool isPassword = false}) {
    return TextField(
      controller: controller,
      obscureText: isPassword ? (controller == _passwordController ? _obscureTextPassword : _obscureTextConfirmPassword) : false,
      decoration: InputDecoration(
        filled: true,
        fillColor: Colors.transparent,
        hintText: hintText,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: Colors.grey, width: 2.0),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: Colors.grey, width: 2.0),
        ),
        suffixIcon: isPassword
            ? IconButton(
                icon: Icon(
                  controller == _passwordController
                      ? (_obscureTextPassword ? Icons.visibility_off : Icons.visibility)
                      : (_obscureTextConfirmPassword ? Icons.visibility_off : Icons.visibility),
                ),
                onPressed: () {
                  setState(() {
                    if (controller == _passwordController) {
                      _obscureTextPassword = !_obscureTextPassword;
                    } else {
                      _obscureTextConfirmPassword = !_obscureTextConfirmPassword;
                    }
                  });
                },
              )
            : null,
      ),
    );
  }
}