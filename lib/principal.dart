import 'package:academicosusan/datosPersonales.dart';
import 'package:academicosusan/inicio.dart';
import 'package:academicosusan/mapa.dart';
import 'package:academicosusan/navegacionProvider.dart';
import 'package:academicosusan/perfil.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class Principal extends StatefulWidget {
  @override
  _PrincipalState createState() => _PrincipalState();
}

class _PrincipalState extends State<Principal> with WidgetsBindingObserver {
  List<Widget> _paginas = [];

  List<BottomNavigationBarItem> _items = [];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _cargarPaginas();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  Future<void> _cargarPaginas() async {
    setState(() {
      _paginas = [Inicio(), Mapa(), DatosPersonales(), Perfil()];

      _items = [
        const BottomNavigationBarItem(
          icon: Icon(Icons.home_filled),
          label: 'Inicio',
        ),

        const BottomNavigationBarItem(
          icon: Icon(Icons.map_rounded),
          label: 'Mapa',
        ),

        const BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Datos'),

        const BottomNavigationBarItem(
          icon: Icon(Icons.person_2),
          label: 'Perfil',
        ),
      ];
    });
  }

  @override
  Widget build(BuildContext context) {
    final varNavegacionProvider = Provider.of<NavegacionProvider>(context);

    final int paginaActual = varNavegacionProvider.paginaActual;

    if (_paginas.isEmpty) {
      return Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      body: IndexedStack(index: paginaActual, children: _paginas),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: paginaActual,
        onTap: (index) {
          varNavegacionProvider.cambioPagina(index);
        },
        type: BottomNavigationBarType.fixed,
        items: _items,
        backgroundColor: Color(0xFF49868C),
        selectedItemColor: Colors.white,
        unselectedItemColor: Colors.black,
      ),
    );
  }
}
