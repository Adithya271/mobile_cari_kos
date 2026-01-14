import 'package:flutter/material.dart';
import 'package:infokos/utils/show_snackBar.dart';
import 'package:infokos/views/pencari/auth/register_pencari_screen.dart';
import 'package:infokos/views/pencari/main_pencari_screen.dart';

import '../../../services/api_services.dart';
import '../../../utils/reset_password.dart';

class LoginPencariScreen extends StatefulWidget {
  const LoginPencariScreen({super.key});

  @override
  State<LoginPencariScreen> createState() => _LoginPencariScreenState();
}

class _LoginPencariScreenState extends State<LoginPencariScreen> {
  final GlobalKey<FormState> _formkey = GlobalKey<FormState>();

  late String email;

  late String password;

  bool _isLoading = false;

  void _loginUsers() async {
    setState(() {
      _isLoading = true;
    });
    if (_formkey.currentState!.validate()) {
      Map<String, dynamic> loginResult =
          await APIService.loginpencari(email, password);

      print('Login: ${loginResult['success']}');

      if (loginResult['success']) {
        // Login successful
        String token = loginResult['token'];
        

        setState(() {
          _isLoading = false;
        });

        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (BuildContext context) {
            return const MainPencariScreen();
          }),
        );
      } else {
        // Login failed
        setState(() {
          _isLoading = false;
        });
        showSnack(context, loginResult['message'] ?? 'Login failed');
      }
    } else {
      setState(() {
        _isLoading = false;
      });
      showSnack(context, 'Data tidak boleh kosong!');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: SingleChildScrollView(
          child: Form(
            key: _formkey,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text(
                  'Login Pencari Kos',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(
                  height: 20,
                ),
                Padding(
                  padding: const EdgeInsets.all(13.0),
                  child: TextFormField(
                    validator: (value) {
                      if (value!.isEmpty) {
                        return 'Email Tidak Boleh Kosong';
                      } else {
                        return null;
                      }
                    },
                    onChanged: (value) {
                      email = value;
                    },
                    decoration: const InputDecoration(
                      labelText: 'Masukkan Email Akun Infokos',
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(13.0),
                  child: TextFormField(
                    obscureText: true,
                    validator: (value) {
                      if (value!.isEmpty) {
                        return 'Password Tidak Boleh Kosong';
                      } else {
                        return null;
                      }
                    },
                    onChanged: (value) {
                      password = value;
                    },
                    decoration: const InputDecoration(
                      labelText: 'Masukkan Password',
                    ),
                  ),
                ),
                const SizedBox(
                  height: 20,
                ),
                InkWell(
                  onTap: () {
                    _loginUsers();
                  },
                  child: Container(
                    width: MediaQuery.of(context).size.width - 40,
                    height: 50,
                    decoration: BoxDecoration(
                        color: Colors.blue,
                        borderRadius: BorderRadius.circular(5)),
                    child: Center(
                      child: _isLoading
                          ? const CircularProgressIndicator(
                              color: Colors.white,
                            )
                          : const Text(
                              'Login',
                              style: TextStyle(
                                fontSize: 19,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                    ),
                  ),
                ),
                const SizedBox(
                  height: 20,
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text('Belum Punya Akun Infokos?'),
                    TextButton(
                      onPressed: () {
                        Navigator.push(context,
                            MaterialPageRoute(builder: (context) {
                          return const RegisterPencariScreen();
                        }));
                      },
                      child: const Text('Daftar sekarang'),
                    )
                  ],
                ),
                const SizedBox(
                  height: 20,
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text('Lupa Password?'),
                    TextButton(
                      onPressed: () {
                        Navigator.push(context,
                            MaterialPageRoute(builder: (context) {
                          return const ResetPasswordScreen();
                        }));
                      },
                      child: const Text(
                        'Reset password',
                        style: TextStyle(color: Colors.red),
                      ),
                    )
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
