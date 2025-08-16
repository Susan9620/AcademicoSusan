import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';

class DatosPersonales extends StatefulWidget {
  @override
  _DatosPersonalesState createState() => _DatosPersonalesState();
}

class _DatosPersonalesState extends State<DatosPersonales> {
  final DatabaseReference refDatos = FirebaseDatabase.instance.ref(
    'datos_personales',
  );
  List<Map<String, dynamic>> datos = [];

  @override
  void initState() {
    super.initState();
    cargarDatos();
  }

  Future<void> cargarDatos() async {
    refDatos.onValue.listen((event) {
      final data = event.snapshot.value as Map<dynamic, dynamic>?;
      final List<Map<String, dynamic>> tempDatos = [];

      if (data != null) {
        data.forEach((key, value) {
          tempDatos.add({
            'id': key,
            'altura': value['altura'],
            'peso': value['peso'],
            'edad': value['edad'],
          });
        });
      }

      setState(() {
        datos = tempDatos;
      });
    });
  }

  Future<void> _mostrarFormulario(Map<String, dynamic>? datoExistente) async {
    final TextEditingController alturaCtrl = TextEditingController(
      text: datoExistente?['altura']?.toString() ?? '',
    );
    final TextEditingController pesoCtrl = TextEditingController(
      text: datoExistente?['peso']?.toString() ?? '',
    );
    final TextEditingController edadCtrl = TextEditingController(
      text: datoExistente?['edad']?.toString() ?? '',
    );

    await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          datoExistente == null ? 'Agregar Datos' : 'Actualizar Datos',
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: alturaCtrl,
              decoration: InputDecoration(labelText: 'Altura (cm)'),
              keyboardType: TextInputType.number,
            ),
            TextField(
              controller: pesoCtrl,
              decoration: InputDecoration(labelText: 'Peso (kg)'),
              keyboardType: TextInputType.number,
            ),
            TextField(
              controller: edadCtrl,
              decoration: InputDecoration(labelText: 'Edad'),
              keyboardType: TextInputType.number,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancelar'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Color(0xFF49868C)),
            onPressed: () async {
              if (alturaCtrl.text.isEmpty ||
                  pesoCtrl.text.isEmpty ||
                  edadCtrl.text.isEmpty) {
                EasyLoading.showError('Todos los campos son requeridos');
                return;
              }

              try {
                EasyLoading.show(status: 'Guardando...');

                final datos = {
                  'altura': alturaCtrl.text,
                  'peso': pesoCtrl.text,
                  'edad': edadCtrl.text,
                };

                if (datoExistente == null) {
                  await refDatos.push().set(datos);
                } else {
                  await refDatos.child(datoExistente['id']).update(datos);
                }

                EasyLoading.showSuccess(
                  datoExistente == null
                      ? 'Datos agregados'
                      : 'Datos actualizados',
                );
                Navigator.pop(context);
              } catch (e) {
                EasyLoading.showError('Error al guardar');
              }
            },
            child: Text('Guardar', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  Future<void> _confirmarEliminacion(String id) async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Confirmar eliminación'),
        content: Text('¿Está seguro de eliminar estos datos?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text('Cancelar'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () => Navigator.pop(context, true),
            child: Text('Eliminar', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );

    if (confirmar == true) {
      try {
        EasyLoading.show(status: 'Eliminando...');
        await refDatos.child(id).remove();
        EasyLoading.showSuccess('Datos eliminados');
      } catch (e) {
        EasyLoading.showError('Error al eliminar');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFFF9F8F8),
      appBar: AppBar(
        title: Center(
          child: Text(
            'Datos Personales',
            style: TextStyle(color: Colors.white),
          ),
        ),
        backgroundColor: Color(0xFF49868C),
        actions: [
          IconButton(
            icon: Icon(Icons.add, color: Colors.white),
            onPressed: () => _mostrarFormulario(null),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(15),
        child: Column(
          children: [

            //TODA LA INFORMACIÓN DE LA BASE DE DATOS DE REALTIME
            Expanded(
              child: ListView.builder(
                itemCount: datos.length,
                itemBuilder: (context, index) {
                  final dato = datos[index];
                  return Card(
                    elevation: 5,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    margin: EdgeInsets.symmetric(vertical: 5),
                    child: ListTile(
                      title: Text('Altura: ${dato['altura']} cm'),
                      subtitle: Text(
                        'Peso: ${dato['peso']} kg - Edad: ${dato['edad']} años',
                      ),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            icon: Icon(Icons.edit, color: Color(0xFF49868C)),
                            onPressed: () => _mostrarFormulario(dato),
                          ),
                          IconButton(
                            icon: Icon(Icons.delete, color: Colors.red),
                            onPressed: () => _confirmarEliminacion(dato['id']),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
