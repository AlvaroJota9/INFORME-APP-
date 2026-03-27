import 'package:flutter/material.dart';
import 'nuevo_informe.dart';
import 'historial_informes.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'configuracion_inicial.dart';


Future<Widget> verificarRegistro() async {
  final prefs = await SharedPreferences.getInstance();

  String? nombre = prefs.getString('nombre');

  if (nombre == null) {
    return ConfiguracionInicial();
  } else {
    return HomeScreen();
  }
}

void main() {
  runApp(InformeElectricoApp());
}

class InformeElectricoApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Reportes Eléctricos',
      theme: ThemeData(primarySwatch: Colors.blue),
      home: FutureBuilder(
        future: verificarRegistro(),
        builder: (context, snapshot) {

          if (!snapshot.hasData) {
            return Scaffold(
              body: Center(child: CircularProgressIndicator()),
            );
          }

          return snapshot.data!;
        },
      ),
    );
  }
  
}

class HomeScreen extends StatelessWidget {
   void mostrarInfo(BuildContext context) {
      showDialog(
        context: context,
        builder: (context) {

          return AlertDialog(
            title: Text("Acerca de"),
            content: Text(
              "Sistema de Informes Técnicos\n\n"
              "Versión 1.0\n\n"
              "© 2026 Alvaro Leyva A:\n\n"
              "Aplicación para generación de "
              "reportes técnicos eléctricos."
            ),
            actions: [

              TextButton(
                onPressed: () {
                  Navigator.pop(context);
                },
                child: Text("Cerrar"),
                 style: TextButton.styleFrom(
                  //backgroundColor: Color.fromRGBO(0, 157, 67, 1), // color de fondo verde
                  foregroundColor: Color.fromRGBO(0, 157, 67, 1), // color del texto
                ),
              )

            ],
          );

        },
      );

    }
  @override
  Widget build(BuildContext context) {
     String fecha = DateFormat('dd/MM/yyyy').format(DateTime.now());
    return Scaffold(

      appBar: AppBar(
        //title: Text("Reportes Eléctricos"),       
        centerTitle: true,
        actions: [

          IconButton(
            icon: Icon(Icons.info_outline,color: Color.fromARGB(255, 0, 157, 67),),
            onPressed: () {
              mostrarInfo(context);
            },
          ),

        ],

      ),

        body: Center(
          child: Padding(
            padding: EdgeInsets.all(20),

            child: Column(
              mainAxisAlignment: MainAxisAlignment.start,
              crossAxisAlignment: CrossAxisAlignment.center,

              children: [

                Image.asset(
                  "assets/logo.png",
                  height: 110,
                ),

                SizedBox(height: 20),

                Text(
                  "Sistema de Informes Eléctricos",
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: const Color.fromARGB(255, 0, 157, 67),
                  ),
                ),

                SizedBox(height: 20),

                Text(
                  fecha,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: const Color.fromARGB(255, 0, 157, 67),
                  )
                ),

                SizedBox(height: 80),

                SizedBox(
                  width: 230,
                  height: 50,
                  child: ElevatedButton.icon(
                    icon: Icon(Icons.add,color: Colors.white),
                    label: Text("Nuevo Informe",style: TextStyle(color: Colors.white)),
                   
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => NuevoInforme(),
                        ),
                      );
                    },
                      style: ElevatedButton.styleFrom(
                      backgroundColor: Color.fromARGB(255, 0, 157, 67), // verde RGB
                      textStyle: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                      padding: EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                    ),
                  ),
                ),

                SizedBox(height: 20),

                SizedBox(
                  width: 230,
                  height: 50,
                  child: ElevatedButton.icon(
                    icon: Icon(Icons.history,color: Colors.white),
                    label: Text("Ver Historial",style: TextStyle(color: Colors.white)),
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => HistorialInformes(),
                        ),
                      );
                    },
                      style: ElevatedButton.styleFrom(
                      backgroundColor: Color.fromARGB(255, 0, 157, 67), // verde RGB
                      textStyle: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                      padding: EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                  ),
                ),
                )
              ],
            ),
          ),
        ),
    );
  }
}