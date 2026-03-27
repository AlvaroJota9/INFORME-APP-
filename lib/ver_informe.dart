import 'package:flutter/material.dart';
import 'dart:io';
import 'dart:convert';

class VerInforme extends StatelessWidget {

  final File archivo;

  VerInforme(this.archivo);

  @override
  Widget build(BuildContext context) {

    return FutureBuilder(
      future: archivo.readAsString(),
      builder: (context, snapshot) {

        if (!snapshot.hasData) {
          return Scaffold(
            appBar: AppBar(title: Text("Cargando informe")),
            body: Center(child: CircularProgressIndicator()),
          );
        }

        Map data = jsonDecode(snapshot.data as String);

        List evidencias = data["evidencias"];

        return Scaffold(
          appBar: AppBar(
            title: Text("Informe"),
          ),

          body: ListView(
            padding: EdgeInsets.all(16),
            children: [

              Text("Equipo: ${data['equipo']}",
                  style: TextStyle(fontSize: 18)),

              Text("Empresa: ${data['ubicacion']}"),

              Text("Tipo de Intervencion: ${data['tipoIntervencion']}"),
              
              Text("Fecha Creacion: ${data['fechaCreacion']}"),

              Text("Fecha: ${data['fecha']}"),

              SizedBox(height: 20),

              Text("Evidencias",
                  style: TextStyle(fontSize: 18)),

              SizedBox(height: 10),

              ...evidencias.map((e) {

                return Card(
                  child: Column(
                    children: [

                      Image.file(
                        File(e["imagen"]),
                        height: 200,
                      ),

                      Padding(
                        padding: EdgeInsets.all(8),
                        child: Text(e["comentario"]),
                      )

                    ],
                  ),
                );

              }).toList()

            ],
          ),
        );
      },
    );
  }
}