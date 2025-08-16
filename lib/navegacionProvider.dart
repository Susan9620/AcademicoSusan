import 'package:flutter/foundation.dart';

class NavegacionProvider with ChangeNotifier {
  int _paginaActual = 0;

  int get paginaActual => _paginaActual;

  // 0 - 1 - 2

  void cambioPagina(int indice) {
    _paginaActual = indice;
    notifyListeners();
  }
}
