import 'package:academicosusan/principal.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:provider/provider.dart';
import 'package:academicosusan/firebase_options.dart';
import 'package:academicosusan/inicioSesion.dart';
import 'package:academicosusan/navegacionProvider.dart';
import 'package:academicosusan/PantallaCarga.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  //runApp(const MyApp());

  runApp(
    ChangeNotifierProvider(
      create: (context) => NavegacionProvider(),
      child: MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Académico Aguilar',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.cyan,
          secondary: Colors.blue,
        ),
        useMaterial3: true,
      ),
      initialRoute: '/',
      routes: {
        '/': (context) => PantallaCarga(),
        '/inicioSesion': (context) => InicioSesion(),
        '/principal': (context) => Principal(),
      },
    );
  }
}
