import 'package:pdf/widgets.dart' as pw;
import 'package:intl/intl.dart';
import 'package:flutter/services.dart';
import 'evidencia.dart';
import 'dart:io';
import 'package:path_provider/path_provider.dart';

import 'package:pdf/pdf.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<String> obtenerResponsable() async {
  final prefs = await SharedPreferences.getInstance();

  String nombre = prefs.getString('nombre') ?? "";
  String apellido = prefs.getString('apellido') ?? "";

  return "$nombre $apellido";
}

Future<Uint8List> generarPDFBytes(
  String ubicacion,
  String equipo,
  String tipoIntervencion,
  String fechaCreacion,
  String fecha,
  List<Evidencia> evidencias,
) async {

  final pdf = pw.Document();
  String fechaCreacionFormateada = DateFormat('dd/MM/yyyy').format(DateTime.parse(fechaCreacion ?? DateTime.now().toString()));
  String fechaModificacionFormateada =DateFormat('dd/MM/yyyy HH:mm').format(DateTime.parse(fecha!)); 
  //String fechaModificacion = DateFormat('dd/MM/yyyy').format(DateTime.now());
  final logoBytes = await rootBundle.load('assets/logo.png');
  String responsable = await obtenerResponsable();
  
  
  final logo = pw.MemoryImage(
    logoBytes.buffer.asUint8List(),
  );
  pdf.addPage(
    pw.MultiPage(
      pageFormat: PdfPageFormat.a4,

      footer: (context) {
        return pw.Align(
          alignment: pw.Alignment.centerRight,
          child: pw.Text(
            'Informe Técnico - Página ${context.pageNumber} de ${context.pagesCount}',
            style: pw.TextStyle(fontSize: 10),
          ),
        );
      },

      build: (pw.Context context) {

        List<pw.Widget> contenido = [];
      

        contenido.add(
          pw.Center(
            child: pw.Image(
              logo,
              height: 100,
            ),
          ),
        );

        contenido.add(
          pw.Center(
            child: pw.Text(
              "REPORTE TÉNICO ELÉCTRICO",
              style: pw.TextStyle(
                fontSize: 22,
                fontWeight: pw.FontWeight.bold,
              ),
            ),
          ),
        );
        contenido.add(pw.SizedBox(height: 20));

        contenido.add(
          pw.Table(
          border: pw.TableBorder.all(width: 0.5),
          columnWidths: {
            0: pw.FlexColumnWidth(2),
            1: pw.FlexColumnWidth(3),
            2: pw.FlexColumnWidth(2),
            3: pw.FlexColumnWidth(3),
          },
          children: [

            pw.TableRow(
              children: [
            pw.Padding(
              padding: pw.EdgeInsets.all(5),
              child: pw.Text("Proyecto:",
                  style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
            ),
            pw.Padding(
              padding: pw.EdgeInsets.all(5),
              child: pw.Text(ubicacion),
            ),

            pw.Padding(
              padding: pw.EdgeInsets.all(5),
              child: pw.Text("Empresa:",
                  style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
            ),
            pw.Padding(
              padding: pw.EdgeInsets.all(5),
              child: pw.Text(equipo),
            ),
          ],
        ),

           pw.TableRow(
              children: [
                pw.Padding(
                  padding: pw.EdgeInsets.all(5),
                  child: pw.Text("Fecha Creación:",
                      style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
                ),
                pw.Padding(
                  padding: pw.EdgeInsets.all(5),
                  child: pw.Text(fechaCreacionFormateada),
                ),

                pw.Padding(
                  padding: pw.EdgeInsets.all(5),
                  child: pw.Text("Última Modificación:",
                      style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
                ),
                pw.Padding(
                  padding: pw.EdgeInsets.all(5),
                  child: pw.Text(fechaModificacionFormateada),
                ),
              ],
            ),

            pw.TableRow(
              children: [
                pw.Padding(
                  padding: pw.EdgeInsets.all(5),
                  child: pw.Text("Tipo de Intervención:",
                      style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
                ),
                pw.Padding(
                  padding: pw.EdgeInsets.all(5),
                  child: pw.Text(tipoIntervencion),
                ),

                pw.Padding(
                  padding: pw.EdgeInsets.all(5),
                  child: pw.Text("Responsable:",
                      style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
                ),
                pw.Padding(
                  padding: pw.EdgeInsets.all(5),
                  child: pw.Text(responsable),
                ),
              ],
            ),

          ],
        )
          );
         contenido.add(pw.SizedBox(height: 20));

        contenido.add(
          pw.Text("DOCUMENTACIÓN FOTOGRÁFICA",
              style: pw.TextStyle(fontSize: 18)),
        );

        contenido.add(pw.SizedBox(height: 10));

        final rows = <pw.TableRow>[];

          for (int i = 0; i < evidencias.length; i += 3) {

            List<pw.Widget> cells = [];

            for (int j = i; j < i + 3; j++) {

              if (j < evidencias.length) {

                final e = evidencias[j];

                final image = pw.MemoryImage(
                  e.imagen.readAsBytesSync(),
                );

                cells.add(
                  pw.Container(
                    margin: pw.EdgeInsets.all(5),
                    padding: pw.EdgeInsets.all(5),

                    decoration: pw.BoxDecoration(
                      border: pw.Border.all(width: 1),
                    ),

                    child: pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.start,
                      children: [

                        pw.Text(
                          "Evidencia ${j + 1}",
                          style: pw.TextStyle(fontSize: 9),
                        ),

                        pw.SizedBox(height: 4),

                        pw.Center(
                          child: pw.Image(
                            image,
                            height: 80,
                          ),
                        ),

                        pw.SizedBox(height: 4),

                        pw.Text(
                          e.comentario,
                          style: pw.TextStyle(fontSize: 8),
                        ),

                      ],
                    ),
                  ),
                );

              } else {

                cells.add(pw.Container());

              }

            }

            rows.add(pw.TableRow(children: cells));

          }

          contenido.add(
            pw.Table(
              columnWidths: {
                0: pw.FlexColumnWidth(),
                1: pw.FlexColumnWidth(),
                2: pw.FlexColumnWidth(),
              },
              children: rows,
            ),
          );
        return contenido;
      },
    ),
  );
  String proyecto = ubicacion;
  //String fechaArchivo = DateFormat('yyyy-MM-dd').format(DateTime.now());
  String equipoNombre = equipo.replaceAll(" ", "_");
  String nombreArchivo =
    "${proyecto}_${equipoNombre}_${fechaCreacion}.pdf";

  final dir = await getApplicationDocumentsDirectory();

  final file = File("${dir.path}/$nombreArchivo");

  await file.writeAsBytes(await pdf.save());

  return pdf.save();
}