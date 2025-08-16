import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';

class Inicio extends StatefulWidget {
  @override
  _InicioState createState() => _InicioState();
}

class _InicioState extends State<Inicio> {
  final TextEditingController materiaControlador = TextEditingController();
  final TextEditingController ciclo1Controlador = TextEditingController();
  final TextEditingController ciclo2Controlador = TextEditingController();

  final DatabaseReference refMaterias = FirebaseDatabase.instance.ref(
    'materias',
  );

  List<Map<String, dynamic>> materias = [];

  /*
  {
  Materia: App movil
  }

  */

  @override
  void initState() {
    super.initState();

    cargarMaterias();
  }

  Future<void> cargarMaterias() async {
    setState(() {
      materias.clear();
    });

    refMaterias.onValue.listen((event) {
      final data = event.snapshot.value as Map<dynamic, dynamic>;

      if (data != null) {
        final List<Map<String, dynamic>> cargaLocalmenteMaterias = [];

        data.forEach((key, value) {
          cargaLocalmenteMaterias.add({
            'id': key,
            'materia': value['materia'],
            'ciclo1': value['ciclo1'].toString(),
            'ciclo2': value['ciclo2'].toString(),
          });
        });

        print("ESTAS SON LAS MATERIAS: $cargaLocalmenteMaterias");

        setState(() {
          materias.addAll(cargaLocalmenteMaterias);
        });
      }
    });
  }

  Future<void> agregarMateria() async {
    try {
      EasyLoading.show(
        status: 'Agregando...',
        maskType: EasyLoadingMaskType.black,
      );

      String materia = materiaControlador.text;
      double? ciclo1 = double.tryParse(ciclo1Controlador.text);
      double? ciclo2 = double.tryParse(ciclo2Controlador.text);

      if (materia.isNotEmpty && ciclo1 != null && ciclo2 != null) {
        if (ciclo1 < 0 || ciclo1 > 10 || ciclo2 < 0 || ciclo2 > 10) {
          EasyLoading.showError("Las notas deben estar entre 0 y 10");
          return;
        }
        String materiaId = refMaterias.push().key!;

        await refMaterias.child(materiaId).set({
          'materia': materia,
          'ciclo1': ciclo1,
          'ciclo2': ciclo2,
        });

        materiaControlador.clear();
        ciclo1Controlador.clear();
        ciclo2Controlador.clear();

        await cargarMaterias();
      } else {
        EasyLoading.showError("Complete todos los campos correctamente");
      }

      EasyLoading.dismiss();
      EasyLoading.showSuccess("Agregado exitosamente");
    } catch (e) {
      print('SUCEDIÓ UN ERROR AL SUBIR LA MATERIA: $e');
    }
  }

  Future<void> editarMateria(Map<String, dynamic> materia) async {
    final TextEditingController editMateriaCtrl = TextEditingController(
      text: materia['materia'],
    );
    final TextEditingController editCiclo1Ctrl = TextEditingController(
      text: materia['ciclo1'],
    );
    final TextEditingController editCiclo2Ctrl = TextEditingController(
      text: materia['ciclo2'],
    );

    await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          "Editar Materia",
          style: TextStyle(color: Color(0xFF49868C)),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: editMateriaCtrl,
              decoration: InputDecoration(
                labelText: 'Materia',
                labelStyle: TextStyle(color: Color(0xFF49868C)),
              ),
            ),
            TextField(
              controller: editCiclo1Ctrl,
              decoration: InputDecoration(
                labelText: 'Ciclo 1 (0 - 10)',
                labelStyle: TextStyle(color: Color(0xFF49868C)),
              ),
              keyboardType: TextInputType.number,
            ),
            TextField(
              controller: editCiclo2Ctrl,
              decoration: InputDecoration(
                labelText: 'Ciclo 2 (0 - 10)',
                labelStyle: TextStyle(color: Color(0xFF49868C)),
              ),
              keyboardType: TextInputType.number,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text("Cancelar", style: TextStyle(color: Colors.red)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Color(0xFF49868C)),
            onPressed: () async {
              String nuevaMateria = editMateriaCtrl.text;
              double? nuevoCiclo1 = double.tryParse(editCiclo1Ctrl.text);
              double? nuevoCiclo2 = double.tryParse(editCiclo2Ctrl.text);

              if (nuevaMateria.isNotEmpty &&
                  nuevoCiclo1 != null &&
                  nuevoCiclo2 != null) {
                if (nuevoCiclo1 < 0 ||
                    nuevoCiclo1 > 10 ||
                    nuevoCiclo2 < 0 ||
                    nuevoCiclo2 > 10) {
                  EasyLoading.showError("Las notas deben estar entre 0 y 10");
                  return;
                }

                await refMaterias.child(materia['id']).update({
                  'materia': nuevaMateria,
                  'ciclo1': nuevoCiclo1,
                  'ciclo2': nuevoCiclo2,
                });
                await cargarMaterias();
                Navigator.pop(context);
                EasyLoading.showSuccess("Materia actualizada");
              } else {
                EasyLoading.showError("Complete todos los campos");
              }
            },
            child: Text("Guardar", style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  Future<void> eliminarMateria(String id) async {
    bool confirmar = await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          "Confirmar eliminación",
          style: TextStyle(color: Color(0xFF49868C)),
        ),
        content: Text("¿Está seguro de eliminar esta materia?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text("Cancelar", style: TextStyle(color: Colors.red)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Color(0xFF49868C)),
            onPressed: () => Navigator.pop(context, true),
            child: Text("Eliminar", style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );

    if (confirmar == true) {
      try {
        await refMaterias.child(id).remove();
        await cargarMaterias();
        EasyLoading.showSuccess("Materia eliminada");
      } catch (e) {
        EasyLoading.showError("Error al eliminar");
        print("Error al eliminar: $e");
      }
    }
  }

  double calculoDePromedio(double ciclo1, double ciclo2) {
    final total = (ciclo1 + ciclo2) / 2;
    return total;
  }

  double calcularPromedioGeneral() {
    if (materias.isEmpty) return 0.0;

    double suma = 0.0;
    for (var materia in materias) {
      suma += calculoDePromedio(
        double.parse(materia['ciclo1']),
        double.parse(materia['ciclo2']),
      );
    }
    return suma / materias.length;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFFF9F8F8),
      appBar: AppBar(
        title: Center(
          child: Text(
            'Materias y Notas',
            style: TextStyle(color: Colors.white),
          ),
        ),
        backgroundColor: Color(0xFF49868C),
      ),
      body: Padding(
        padding: const EdgeInsets.all(15),
        child: Column(
          children: [
            //INGRESO DEL NOMBRE DE LA MATERIA
            TextField(
              controller: materiaControlador,
              decoration: InputDecoration(labelText: 'Materia'),
            ),
            SizedBox(height: 5),

            //INGRESO DE LA NOTA CICLO 1
            TextField(
              controller: ciclo1Controlador,
              decoration: InputDecoration(labelText: 'Ciclo 1 (0 - 10)'),
              keyboardType: TextInputType.number,
            ),
            SizedBox(height: 5),

            //INGRESO DE LA NOTA CICLO 2
            TextField(
              controller: ciclo2Controlador,
              decoration: InputDecoration(labelText: 'Ciclo 2 (0 - 10)'),
              keyboardType: TextInputType.number,
            ),
            SizedBox(height: 10),

            //EL BOTÓN DE AGREGAR MATERIA
            ElevatedButton(
              onPressed: () async {
                await agregarMateria();
              },
              child: Text('Agregar Materia'),
            ),

            //DESCRIPCIONES
            Padding(
              padding: const EdgeInsets.all(10),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  //TÍTULO DE MATERIA
                  Expanded(
                    flex: 2,
                    child: Text(
                      "Materia",
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),

                  //TÍTULO DE CICLO 1
                  Expanded(flex: 2, child: Text("Ciclo 1")),

                  //TÍTULO DE CICLO 2
                  Expanded(flex: 2, child: Text("Ciclo 2")),

                  //TÍTULO DE PROMEDIO
                  Expanded(
                    flex: 2,
                    child: Text(
                      "Promedio",
                      style: TextStyle(
                        color: Colors.green,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            //Una línea horizontal
            Divider(),

            //TODA LA INFORMACIÓN DE LA BASE DE DATOS DE REALTIME
            Expanded(
              child: ListView.builder(
                itemCount: materias.length,
                itemBuilder: (context, index) {
                  return Card(
                    elevation: 5,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Padding(
                      padding: EdgeInsets.all(9),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          //NOMBRE DE LA MATERIA
                          Expanded(
                            flex: 3,
                            child: Text(
                              materias[index]["materia"],
                              style: TextStyle(fontWeight: FontWeight.w500),
                            ),
                          ),

                          //NOTA DEL CICLO 1
                          Expanded(
                            flex: 2,
                            child: Text(materias[index]["ciclo1"]),
                          ),

                          //NOTA DEL CICLO 2
                          Expanded(
                            flex: 2,
                            child: Text(materias[index]["ciclo2"]),
                          ),

                          //PROMEDIO
                          Expanded(
                            flex: 2,
                            child: Text(
                              calculoDePromedio(
                                double.parse(materias[index]["ciclo1"]),
                                double.parse(materias[index]["ciclo2"]),
                              ).toStringAsFixed(1),
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: Colors.green,
                              ),
                            ),
                          ),

                          // MENÚ DE OPCIONES
                          PopupMenuButton<String>(
                            icon: Icon(
                              Icons.more_vert,
                              color: Color(0xFF49868C),
                            ),
                            onSelected: (String value) {
                              if (value == 'editar') {
                                editarMateria(materias[index]);
                              } else if (value == 'eliminar') {
                                eliminarMateria(materias[index]['id']);
                              }
                            },
                            itemBuilder: (BuildContext context) => [
                              PopupMenuItem<String>(
                                value: 'editar',
                                child: Row(
                                  children: [
                                    Icon(
                                      Icons.edit,
                                      color: Colors.blue,
                                      size: 20,
                                    ),
                                    SizedBox(width: 8),
                                    Text('Editar'),
                                  ],
                                ),
                              ),
                              PopupMenuItem<String>(
                                value: 'eliminar',
                                child: Row(
                                  children: [
                                    Icon(
                                      Icons.delete,
                                      color: Colors.red,
                                      size: 20,
                                    ),
                                    SizedBox(width: 8),
                                    Text('Eliminar'),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),

            //EL CONTENEDOR DE EL PROMEDIO GENERAL
            Card(
              elevation: 5,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
              child: Padding(
                padding: EdgeInsets.all(20),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      "Promedio General:",
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      calcularPromedioGeneral().toStringAsFixed(2),
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.green,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
