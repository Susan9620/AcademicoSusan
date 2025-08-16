import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:provider/provider.dart';
import 'package:academicosusan/navegacionProvider.dart';
import 'package:shared_preferences/shared_preferences.dart';

class Perfil extends StatefulWidget {
  @override
  _PerfilState createState() => _PerfilState();
}

class _PerfilState extends State<Perfil> {
  String nombre = '';
  String correo = '';
  String fotoUrl = '';

  final FirebaseAuth _auth = FirebaseAuth.instance;

  final GoogleSignIn _googleSignIn = GoogleSignIn();

  @override
  void initState() {
    super.initState();
    cargarDatosPerfil();
  }

  Future<void> cargarDatosPerfil() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    setState(() {
      nombre = prefs.getString('nombre') ?? 'Nombre no existe';
      correo = prefs.getString('correo') ?? 'Correo no existe';
      fotoUrl = prefs.getString('foto') ?? '';
    });
  }

  Future<void> cerrarSesion() async {
    bool confirmar = await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text("Confirmar"),
        content: Text("¿Está seguro de que desea cerrar la sesión?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text("Cancelar"),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Color(0xFF49868C)),
            onPressed: () => Navigator.pop(context, true),
            child: Text("Sí, salir", style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );

    if (confirmar == true) {
      //CERRAMOS SESION EN FIREBASE
      await _auth.signOut();

      //CERRARMOS SESION EN GOOGLE
      await _googleSignIn.signOut();

      //LIMPIAMOS LA INFO DEL SHAREPREFERENCES
      final prefs = await SharedPreferences.getInstance();
      await prefs.clear();

      //MOSTRAMOS UN MENSAJE DE SATISFACCION
      EasyLoading.showSuccess('Sesión cerrada');

      //CAMBIAMOS EL INDICE DEL PROVIDER A 0 QUE ES LA PANTALLA DE INICIO
      Provider.of<NavegacionProvider>(context, listen: false).cambioPagina(0);

      //NAVEGAMOS A LA PANTALLA DE INICION DE SESION PERO ELIMINANDO LAS PANTALLAS ANTERIORES
      Navigator.pushNamedAndRemoveUntil(
        context,
        '/inicioSesion',
        (route) => false,
      );
    }
  }

  // Nombre:
  // Susan Aguilar

  Widget _contenedorDeDatos(String titulo, String informacion) {
    return Padding(
      padding: EdgeInsets.all(8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // TÍTULO
          Text(
            titulo,
            style: TextStyle(
              color: Color(0xFF49868C),
              fontWeight: FontWeight.bold,
              fontSize: 15,
            ),
          ),

          //INFORMACIÓN
          Expanded(
            child: Text(
              informacion,
              style: TextStyle(color: Colors.black, fontSize: 15),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFFF9F8F8),

      appBar: AppBar(
        title: Center(
          child: Text(
            'PERFIL DE USUARIO',
            style: TextStyle(color: Colors.white),
          ),
        ),
        backgroundColor: Color(0xFF49868C),
      ),
      body: Center(
        child: Padding(
          padding: EdgeInsets.all(20),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              SizedBox(height: 15),

              // FOTO DEL USUARIO
              Center(
                child: Container(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: Color(0xFF49868C), width: 6),
                  ),
                  child: ClipOval(
                    child: Image.network(
                      fotoUrl,
                      width: 200,
                      height: 200,
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
              ),

              SizedBox(height: 15),

              //CONTENEDOR PARA LOS DATOS
              Card(
                elevation: 5,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Padding(
                  padding: EdgeInsets.all(20),
                  child: Column(
                    children: [
                      //TÍTULO
                      Center(
                        child: Text(
                          'Datos',
                          style: TextStyle(
                            color: Color(0xFF49868C),
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),

                      SizedBox(height: 16),

                      //NOMBRE
                      _contenedorDeDatos('Nombre:', nombre),

                      Divider(color: Colors.grey),

                      //CORREO
                      _contenedorDeDatos('Correo:', correo),
                    ],
                  ),
                ),
              ),

              SizedBox(height: 30),

              //EL BOTON DE CERRAR SESION
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Color(0xFF49868C),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  padding: EdgeInsets.all(13),
                ),
                onPressed: () async {
                  await cerrarSesion();
                },
                child: Text(
                  'Cerrar Sesión',
                  style: TextStyle(color: Colors.white, fontSize: 15),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}