import 'package:academicosusan/principal.dart';
import 'package:academicosusan/prueba.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:shared_preferences/shared_preferences.dart';

class InicioSesion extends StatefulWidget {
  @override
  _InicioSesionState createState() => _InicioSesionState();
}

class _InicioSesionState extends State<InicioSesion> {
  final FirebaseAuth _auth = FirebaseAuth.instance;

  final GoogleSignIn _googleSignIn = GoogleSignIn();

  Future<void> _iniciar() async {
    try {
      EasyLoading.show(
        status: 'Iniciando Sesión...',
        maskType: EasyLoadingMaskType.black,
      );

      final user = await iniciarConGoogle();

      if (user == null) {
        EasyLoading.showError("Error al iniciar con gogole");
        return;
      }

      //SE VA A GUARDAR EN SHAREPREFERENCES

      final prefs = await SharedPreferences.getInstance();

      await prefs.setString('uid', user.uid);
      await prefs.setString('correo', user.email ?? 'No existe correo');
      await prefs.setString('nombre', user.displayName ?? 'No existe nombre');
      await prefs.setString('foto', user.photoURL ?? 'No existe foto');

      // photoURL ==> https://google.com/christian/photo.jpg

      //se va a guardar en firebase realtime database

      await guardarEnFirebase(user);

      EasyLoading.dismiss();

      Navigator.pushReplacementNamed(context, '/principal');
    } catch (e) {
      print("Error al iniciar sesión: $e");
      EasyLoading.showError('Error al iniciar sesión');
    }
  }

  Future<void> guardarEnFirebase(User user) async {
    //lógica para guardar en firebase realtime database
    final DatabaseReference nodo = FirebaseDatabase.instance.ref('usuarios');

    //Solicitar los permisos de notificación
    await FirebaseMessaging.instance.requestPermission();

    String? tokenFCM = await FirebaseMessaging.instance.getToken();

    await nodo.child(user.uid).set({
      'correo': user.email ?? 'No existe correo',
      'nombre': user.displayName ?? 'No existe nombre',
      'foto': user.photoURL ?? 'No existe foto',
      'FCMToken': tokenFCM ?? 'No existe Token',
    });

    print("Datos guardados exitosamente");
  }

  Future<User?> iniciarConGoogle() async {
    try {
      final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();

      if (googleUser == null) return null;

      final GoogleSignInAuthentication googleAuth =
          await googleUser.authentication;

      final AuthCredential credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      // Autenticación con Firebase

      UserCredential credencialesUsuario = await _auth.signInWithCredential(
        credential,
      );

      return credencialesUsuario.user;
    } catch (e) {
      print('Error al iniciar sesión con Google: $e');
      EasyLoading.showError('Error al iniciar sesión');
      return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFFF9F8F8),
      body: Center(
        child: Padding(
          padding: EdgeInsets.all(20),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              //LOGO
              Image.asset('assets/Logo1.png', width: 200, height: 200),

              SizedBox(height: 10),

              //NOMBRE DE LA APP
              Center(
                child: Text(
                  "ACADEMICO AGUILAR",
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: const Color.fromARGB(255, 10, 89, 99),
                  ),
                ),
              ),

              SizedBox(height: 40),

              // CONTAINER PARA INICIAR SESION
              Container(
                padding: EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.all(Radius.circular(20)),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black26,
                      blurRadius: 10,
                      spreadRadius: 2,
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    //CAMPO QUE DIGA INICIA SESION
                    Center(
                      child: Text(
                        "INICIAR SESION",
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: const Color.fromARGB(255, 10, 89, 99),
                        ),
                      ),
                    ),

                    SizedBox(height: 15),

                    //BOTON QUE DIGA INIICAR CON GOOGLE
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Color(0xFF49868c),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                          padding: EdgeInsets.all(15),
                        ),
                        onPressed: () async {
                          await _iniciar();
                        },
                        child: Text(
                          "Iniciar con Google",
                          style: TextStyle(
                            fontSize: 19,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              SizedBox(height: 40),

              //DERECHOS DE AUTOR
              Text(
                "© 2025 Susan Aguilar",
                style: TextStyle(fontSize: 14, color: Colors.grey),
              ),

              SizedBox(height: 8),

              //DERECHOS DE AUTOR
              Text(
                "Todos los derechos reservados",
                style: TextStyle(fontSize: 14, color: Colors.grey),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
