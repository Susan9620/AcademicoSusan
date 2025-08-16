import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import 'package:shared_preferences/shared_preferences.dart';

class PantallaCarga extends StatefulWidget {
  @override
  _PantallaCargaState createState() => _PantallaCargaState();
}

class _PantallaCargaState extends State<PantallaCarga> {
  @override
  void initState() {
    super.initState();

    verificaUsuario();
  }

  Future<void> verificaUsuario() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? usuario = prefs.getString('nombre');

    print("usuario es: $usuario");

    await Future.delayed(Duration(seconds: 2));

    if (usuario != null) {
      // Usuario ya ha iniciado sesión, navegar a la pantalla principal
      Navigator.pushReplacementNamed(context, '/principal');
    } else {
      // Usuario no ha iniciado sesión, navegar a la pantalla de inicio de sesión
      Navigator.pushReplacementNamed(context, '/inicioSesion');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Container(
          padding: EdgeInsets.all(20),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              //ANIMACION DE CARGA
              Lottie.asset(
                'assets/carga.json',
                width: 200,
                height: 200,
                fit: BoxFit.fill,
              ),

              //MENSAJE DE CARGA
              Center(
                child: Text(
                  "Cargando...",
                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
