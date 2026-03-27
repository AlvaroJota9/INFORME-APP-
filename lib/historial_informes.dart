import 'package:flutter/material.dart';
import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'dart:convert';
import 'nuevo_informe.dart';
class HistorialInformes extends StatefulWidget {
  @override
  _HistorialInformesState createState() => _HistorialInformesState();
}

class _HistorialInformesState extends State<HistorialInformes> {

  List<FileSystemEntity> informes = [];

  @override
  void initState() {
    super.initState();
    cargarInformes();
  }
    Future<void> eliminarInforme(File archivo) async {

      await archivo.delete();

      cargarInformes(); // vuelve a cargar la lista


    }
  Future<void> confirmarEliminar(File archivo) async {
      showDialog(
        context: context,
        builder: (context) {
          return AlertDialog(
            title: Text("Eliminar informe"),
            content: Text("¿Desea eliminar este informe?"),

            actions: [

              TextButton(
                child: Text("Cancelar"),
                onPressed: () {
                  Navigator.pop(context);
                },
              ),

              TextButton(
                child: Text("Eliminar"),
                onPressed: () {

                  Navigator.pop(context);

                  eliminarInforme(archivo);

                },
              ),

            ],
          );
        },
      );

    }

  Future<void> cargarInformes() async {

    final dir = await getApplicationDocumentsDirectory();

    final archivos = dir.listSync();

    setState(() {
      informes = archivos.where((a) => a.path.endsWith(".json")).toList();
    });

  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(
      appBar: AppBar(
        title: Text("Historial de Informes",
      style: TextStyle(
        color: Color.fromRGBO(0, 157, 67, 1), // verde Ayni
        fontWeight: FontWeight.bold, ),
      ),
      ),
      body: ListView.builder(
        itemCount: informes.length,
        itemBuilder: (context, index) {

          File archivo = File(informes[index].path);

          return 
          

        FutureBuilder(
          future: archivo.readAsString(),
          builder: (context, snapshot) {

            if (!snapshot.hasData) {
              return ListTile(title: Text("Cargando..."));
            }

            Map data = jsonDecode(snapshot.data!);

            String equipo = data["equipo"] ?? "Equipo";
            String ubicacion = data["ubicacion"] ?? "Ubicación";
            String fecha_Creacion = data["fechaCreacion"] ?? "";
            //String fecha = data["fecha"] ?? "";

            List evidencias = data["evidencias"];

            Widget imagen;

            if (evidencias.isNotEmpty) {

              String ruta = evidencias[0]["imagen"];

              imagen = Image.file(
                File(ruta),
                width: 60,
                height: 60,
                fit: BoxFit.cover,
              );

            } else {

              imagen = Icon(Icons.electrical_services, size: 40);

            }

            return ListTile(

              leading: imagen,

              title: Text(
                equipo,
                style: TextStyle(fontWeight: FontWeight.bold),
              ),

              subtitle: Text("$ubicacion • $fecha_Creacion"),

              onTap: () async {

                await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => NuevoInforme(archivo: archivo),
                  ),
                );
                cargarInformes(); // ← recargar lista al regresar
              },

              onLongPress: () {

                confirmarEliminar(archivo);

              },

            );

          },
        );


        },
      ),
    );

  }
}