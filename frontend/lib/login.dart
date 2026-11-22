import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:my_flutter_app/user.dart';
import 'package:my_flutter_app/userprovider.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class Mylogin extends StatefulWidget {
  const Mylogin({super.key});

  @override
  State<Mylogin> createState() => _MyloginState();
}

class _MyloginState extends State<Mylogin> {
  bool _isPasswordVisible = false;
  bool _showLoginOptions = true;
  bool _showEmailLogin = false;
  bool _showGoogleLogin = false;

  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _nameController = TextEditingController();

  final Color buttonColor = Colors.white;
  final double buttonFontSize = 18.0;

  Future<void> firebaseSignInWithEmailAndPassword() async {
    try {
      UserCredential userCredential = await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: _emailController.text,
        password: _passwordController.text,
      );
      final userCredentials = UserCredentials(
        uid: userCredential.user!.uid,
        email: _emailController.text,
        name: '',
      );
      Provider.of<UserProvider>(context, listen: false).setUser(userCredentials);
      Navigator.pushReplacementNamed(context, 'mainPage');
    } on FirebaseAuthException catch (e) {
      String errorMessage = 'An error occurred. Please try again.';
      if (e.code == 'user-not-found') {
        errorMessage = 'No user found for that email.';
      } else if (e.code == 'wrong-password') {
        errorMessage = 'Incorrect password provided for that user.';
      }
      _showErrorDialog(errorMessage);
    }
  }

  Future<void> firebaseSignInWithGoogle() async {
    try {
      print("came inside here ");
      final GoogleSignInAccount? googleUser = await GoogleSignIn().signIn();

      final GoogleSignInAuthentication googleAuth = await googleUser!.authentication;

      final AuthCredential credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      final UserCredential userCredential =
          await FirebaseAuth.instance.signInWithCredential(credential);
      final userCredentials = UserCredentials(
        uid: userCredential.user!.uid,
        email: userCredential.user?.email ?? '',
        name: userCredential.user?.displayName ?? '',
      );
      Provider.of<UserProvider>(context, listen: false).setUser(userCredentials);
      await FirebaseFirestore.instance.collection('users').doc(userCredential.user!.uid).set({
        'name': userCredential.user?.displayName ?? '',
        'email': userCredential.user?.email ?? '',
        'createdAt': DateTime.now(),
      });
      if (userCredential.additionalUserInfo?.isNewUser == true) {
        Navigator.pushReplacementNamed(context, 'askDetails');
      } else {
        Navigator.pushReplacementNamed(context, 'mainPage');
      }
    } catch (e) {
      print("Google Sign-In Error: $e");
      _showErrorDialog(e.toString());
    }
  }

  void _showErrorDialog(String message) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text('Login Failed'),
          content: Text(message),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text('OK'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        image: DecorationImage(
          image: AssetImage('assets/login.png'),
          fit: BoxFit.cover,
        ),
      ),
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          leading: IconButton(
            icon: Icon(Icons.arrow_back),
            onPressed: () {
              setState(() {
                _showLoginOptions = true; // Show the initial "OvaRythm" page
                _showEmailLogin = false;
                _showGoogleLogin = false;
              });
            },
          ),
          backgroundColor: Colors.transparent,
          elevation: 0,
        ),
        body: Stack(
          children: [
            if (_showLoginOptions)
              Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'OvaRythm',
                      style: GoogleFonts.deliusSwashCaps(
                        color: const Color.fromARGB(255, 137, 87, 87),
                        fontSize: 60,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 100),
                    TextButton(
                      onPressed: () {
                        setState(() {
                          _showLoginOptions = false;
                        });
                      },
                      child: Text(
                        'Get Started',
                        style: TextStyle(
                          fontSize: 18,
                          color: const Color.fromARGB(255, 137, 87, 87),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            if (!_showLoginOptions && !_showEmailLogin && !_showGoogleLogin)
              Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextButton(
                      onPressed: () {
                        setState(() {
                          _showEmailLogin = true;
                          _showGoogleLogin = false;
                        });
                      },
                      child: Text(
                        'Sign in with Email/Password',
                        style: TextStyle(
                          fontSize: buttonFontSize,
                          color: const Color.fromARGB(255, 137, 87, 87),
                        ),
                      ),
                    ),
                    TextButton(
                      onPressed: () {
                        setState(() {
                          _showGoogleLogin = true;
                          _showEmailLogin = false;
                        });
                        firebaseSignInWithGoogle();
                      },
                      child: Text(
                        'Sign In/Sign Up With Google',
                        style: TextStyle(
                          fontSize: buttonFontSize,
                          color: const Color.fromARGB(255, 137, 87, 87),
                        ),
                      ),
                    ),
                    TextButton(
                      onPressed: () {
                        Navigator.pushNamed(context, 'register');
                      },
                      child: Text(
                        'Create New Account',
                        style: TextStyle(
                          fontSize: buttonFontSize,
                          color: const Color.fromARGB(255, 137, 87, 87),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            if (_showEmailLogin)
              Container(
                padding: EdgeInsets.only(
                  top: MediaQuery.of(context).size.height * 0.15,
                  right: 35,
                  left: 35,
                ),
                child: Column(
                  children: [
                    Image.asset(
                      'assets/logoo.png',
                      width: 150,
                      height: 150,
                    ),
                    SizedBox(height: 20),
                    TextField(
                      controller: _emailController,
                      decoration: InputDecoration(
                        fillColor: Colors.white,
                        filled: true,
                        hintText: 'Email',
                        border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10)),
                      ),
                    ),
                    SizedBox(height: 30),
                    TextField(
                      controller: _passwordController,
                      obscureText: !_isPasswordVisible,
                      decoration: InputDecoration(
                        fillColor: Colors.white,
                        filled: true,
                        hintText: 'Password',
                        border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10)),
                        suffixIcon: IconButton(
                          icon: Icon(
                            _isPasswordVisible
                                ? Icons.visibility
                                : Icons.visibility_off,
                            color: Colors.grey,
                          ),
                          onPressed: () {
                            setState(() {
                              _isPasswordVisible = !_isPasswordVisible;
                            });
                          },
                        ),
                      ),
                    ),
                    SizedBox(height: 50),
                    ElevatedButton(
                      onPressed: firebaseSignInWithEmailAndPassword,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color.fromARGB(255, 137, 87, 87),
                        padding: EdgeInsets.symmetric(vertical: 10, horizontal: 20),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
                        ),
                      ),
                      child: Text(
                        'Login',
                        style: TextStyle(
                          fontSize: 12,
                          color: const Color.fromARGB(255, 242, 239, 239),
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
}
