import 'dart:convert';
 
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:http/http.dart' as http;
 
class Mapa extends StatefulWidget {
  @override
  _MapaState createState() => _MapaState();
}
 
class _MapaState extends State<Mapa> {
  //VARIABLES PRINCIPALES PARA GOOGLE MAPS
  GoogleMapController? _controlador;
  static const LatLng _coordenadasIniciales = LatLng(-1.6567296, -78.6808484);
  static const double _zoomInicial = 15.0;
 
  //VARIABLES PARA LA LLAMADA A LA API DEL CLIMA
  String ciudad = "Riobamba";
  double LatCiudad = -1.6659954;
  double LogCiudad = -78.6992191;
  String temperatura = '';
  String viento = '';
  bool estaCargando = false;
 
  @override
  void initState() {
    super.initState();
 
    obtenerClima();
  }
 
  Future<void> obtenerClima() async {
    setState(() {
      estaCargando = true;
    });
 
    final url =
        'https://api.open-meteo.com/v1/forecast?latitude=$LatCiudad&longitude=$LogCiudad&current_weather=true';
 
    try {
      final respuesta = await http.get(Uri.parse(url));
 
      if (respuesta.statusCode == 200) {
        final data = json.decode(respuesta.body);
 
        setState(() {
          temperatura =
              data['current_weather']['temperature'].toString() +
              data['current_weather_units']['temperature'];
          viento =
              data['current_weather']['windspeed'].toString() +
              data['current_weather_units']['windspeed'];
 
          estaCargando = false;
        });
      } else {
        print("FALLO LA LLAMADA A LA API");
        setState(() {
          estaCargando = false;
        });
      }
    } catch (e) {
      print("ERROR $e");
      setState(() {
        estaCargando = false;
      });
    }
  }
 
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFFF9F8F8),
      appBar: AppBar(
        title: Center(
          child: Text('MAPA GOOGLE', style: TextStyle(color: Colors.white)),
        ),
        backgroundColor: Color(0xFF49868C),
      ),
      body: Column(
        children: [
          SizedBox(height: 15),
 
          //CONTENEDOR DEL CLIMA
          Card(
            elevation: 5,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
            child: Padding(
              padding: EdgeInsets.all(20),
              child: Column(
                children: [
                  // WIDGET DE TEXT DE CLIMA Y EL ICONO DEL CLIMA
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      //TEXT CLIMA
                      Text(
                        "CLIMA",
                        style: TextStyle(
                          color: Colors.black,
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
 
                      //ICONO CLIMA
                      IconButton(
                        onPressed: () async {
                          await obtenerClima();
                        },
                        icon: Icon(Icons.refresh),
                      ),
                    ],
                  ),
 
                  if (estaCargando) ...[
                    CircularProgressIndicator(),
                  ] else ...[
                    Center(
                      child: Text(
                        "$ciudad, $temperatura, $viento",
                        style: TextStyle(color: Colors.black, fontSize: 15),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
 
          SizedBox(height: 15),
 
          Container(
            decoration: BoxDecoration(
              color: Color(0xFF49868C),
              borderRadius: BorderRadius.circular(10),
            ),
            margin: EdgeInsets.all(10),
            child: Center(
              child: Padding(
                padding: EdgeInsets.symmetric(vertical: 10, horizontal: 10),
                child: Text(
                  "Riobamba",
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ),
 
          SizedBox(height: 15),
 
          // MAPA DE GOOGLE  --> Expanded
          Expanded(
            child: GoogleMap(
              onMapCreated: (GoogleMapController controlador) {
                _controlador = controlador;
              },
              initialCameraPosition: CameraPosition(
                target: _coordenadasIniciales,
                zoom: _zoomInicial,
              ),
              minMaxZoomPreference: MinMaxZoomPreference(14.0, 21.0),
 
              //TIPO HIBRIDO = SATELITAL Y NOMBRES CALLES
              //SATELITAL = SATETITAL
              //NORMLA = NOMBRE DE CALLES
              mapType: MapType.hybrid,
              //ESTOS SOLAMENTE VAN A FUNCIONAR SI SE DIO EL PERMISO DE UBICACION
              myLocationButtonEnabled: true,
              myLocationEnabled: true,
            ),
          ),
        ],
      ),
    );
  }
}