import 'package:flutter/material.dart';
import 'dart:io';
import 'package:image_picker/image_picker.dart';
import 'evidencia.dart';
import 'pdf_service.dart';
import 'package:image/image.dart' as img;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'dart:convert';
import 'ver_pdf.dart';
import 'pdf_visualizador.dart';

class NuevoInforme extends StatefulWidget {

  final File? archivo;

  NuevoInforme({this.archivo});

  @override
  _NuevoInformeState createState() => _NuevoInformeState();
}
class _NuevoInformeState extends State<NuevoInforme> {
  //VARIABLES
   bool compartiendo = false;
  bool informeGuardado = false;
  List<Evidencia> evidencias = [];
  String? tipoIntervencion;
  String? fechaCreacion;
  String? fecha;  
  List<String> tipos = [
    "Mantenimiento",
    "Inspección",
    "Reparación",
    "Instalación",
  ];

  final ImagePicker picker = ImagePicker();

  final TextEditingController ubicacionController = TextEditingController();
  final TextEditingController equipoController = TextEditingController();
  final TextEditingController comentarioController = TextEditingController();
  //final TextEditingController tipoIntervencionController = TextEditingController();
  File? archivoInforme;

  Future<void> seleccionarImagen(ImageSource source, {int? reemplazarIndex}) async {
    final picker = ImagePicker();

    final XFile? imagen = await picker.pickImage(source: source);

    if (imagen != null) {
      setState(() {
        if (reemplazarIndex != null) {
          // Reemplaza la imagen existente
          evidencias[reemplazarIndex].imagen = File(imagen.path);
        } else {
          // Agrega nueva evidencia
          evidencias.add(
            Evidencia(
              imagen: File(imagen.path),
              //controller: TextEditingController(),
              comentario: "",
            ),
          );
        }
      });

      guardarInforme();
    }
  }
  
    @override
    void initState() {
      super.initState();

      if (widget.archivo != null) {
        cargarInforme(widget.archivo!);
      }
      
    }

      Future<void> cargarInforme(File archivo) async {
          
          String contenido = await archivo.readAsString();

          Map data = jsonDecode(contenido);

          ubicacionController.text = data["ubicacion"];
          equipoController.text = data["equipo"];
          
          if(data["tipoIntervencion"]=="")
          {
              tipoIntervencion = "Mantenimiento";
          }
          else{
            tipoIntervencion = data["tipoIntervencion"];
          }
          fechaCreacion = data["fechaCreacion"] ??"";
          fecha = data["fecha"] ??"";
          List evidenciasJson = data["evidencias"];
          //print("Fecha creación guardada: $fechaCreacion");
          evidencias.clear();

          for (var e in evidenciasJson) {

            evidencias.add(
              Evidencia(
                imagen: File(e["imagen"]),
                comentario: e["comentario"] ?? "",
              ),
            );
          
          }

          archivoInforme = archivo;

          setState(() {});
      }
      //FUNCION PARA MOSTRAR IMAGENES
      void mostrarImagen(File imagen) {
        showDialog(
          context: context,
          builder: (context) {
            return Dialog(
              child: InteractiveViewer(
                child: Image.file(imagen),
              ),
            );
          },
        );
      }
      //FUNCION REEMPLAZAR FOTO
      Future<void> reemplazarImagen(int index) async {
        final picker = ImagePicker();

        final XFile? nuevaImagen =
            await picker.pickImage(source: ImageSource.camera);

        if (nuevaImagen != null) {
          setState(() {
            evidencias[index].imagen = File(nuevaImagen.path);
          });

          guardarInforme();
        }
      }
      
    Future<void> guardarInforme() async {

        final dir = await getApplicationDocumentsDirectory();
       
        File archivo;
        fechaCreacion ??= DateTime.now().toString();
        fecha ??= DateTime.now().toString();
        if (archivoInforme != null) {

          archivo = archivoInforme!;

        } else {
          
          
            String fechaArchivo = fechaCreacion!
            
              .replaceAll(":", "-")
              .replaceAll(" ", "_");
              archivo = File("${dir.path}/informe_$fechaArchivo.json");
              archivoInforme = archivo;
              
        }
      List evidenciasJson = evidencias.map((e) {
          return {
            "imagen": e.imagen.path,
            "comentario": e.controller.text
          };
        }).toList();
        Map informe = {
          "ubicacion": formatearProyecto(ubicacionController.text),
          "equipo": equipoController.text.toUpperCase(),
          "tipoIntervencion":  tipoIntervencion ?? "",
          "fechaCreacion": fechaCreacion ?? DateTime.now().toString(),
          "fecha": DateTime.now().toString(),
          "evidencias": evidenciasJson
        };
        await archivo.writeAsString(jsonEncode(informe));
        //setState(() {
        //  ubicacionController.text = formatearProyecto(ubicacionController.text);
        //  equipoController.text = equipoController.text.toUpperCase();
        //});
    }
    //FUNCION FORMATO DE GUARDAR TEXTO
    String formatearProyecto(String texto) {

      if (texto.trim().isEmpty) return "";

      List<String> palabras = texto.trim().split(RegExp(r'\s+'));

      palabras = palabras.map((palabra) {

        if (palabra.isEmpty) return "";

        return palabra[0].toUpperCase() + palabra.substring(1).toLowerCase();

      }).toList();

      return palabras.join(" ");
    }

    Future<void> compartirImagen(File archivo,String comentario) async {
      try {
        await Share.shareXFiles(
          [XFile(archivo.path)],
          text: "📝 Observación:\n $comentario",
        );
      } catch (e) {
        print("Error al compartir: $e");
      }
    }

    Future<bool> mostrarAdvertencia() async {

      return await showDialog(
        context: context,
        builder: (context) {

          return AlertDialog(
            title: Text("Advertencia"),
            content: Text(
              "El informe no ha sido guardado. ¿Desea salir sin guardar?"
            ),
            actions: [

              TextButton(
                onPressed: () {
                  Navigator.pop(context, false);
                },
                child: Text("Cancelar"),
              ),

              TextButton(
                onPressed: () {
                  Navigator.pop(context, true);
                },
                child: Text("Salir"),
              ),

            ],
          );

        },
      ) ?? false;

    }
    
    void mostrarOpcionesFoto({int? reemplazarIndex}) {
      showModalBottomSheet(
        context: context,
        builder: (context) {
          return Column(
            mainAxisSize: MainAxisSize.min,
            children: [

              ListTile(
                leading: Icon(Icons.camera_alt),
                title: Text("Tomar Foto"),
                onTap: () {
                  Navigator.pop(context);
                  seleccionarImagen(ImageSource.camera, reemplazarIndex: reemplazarIndex);
                },
              ),

              ListTile(
                leading: Icon(Icons.photo),
                title: Text("Elegir de Galería"),
                onTap: () {
                  Navigator.pop(context);
                  seleccionarImagen(ImageSource.gallery, reemplazarIndex: reemplazarIndex);
                },
              ),

            ],
          );
        },
      );
    }

    Future<File> comprimirImagen(File file) async {

      final bytes = await file.readAsBytes();

      img.Image? imagen = img.decodeImage(bytes);

      img.Image imagenReducida = img.copyResize(
        imagen!,
        width: 600,
      );

      final tempDir = await getTemporaryDirectory();

      final path = '${tempDir.path}/${DateTime.now().millisecondsSinceEpoch}.jpg';

      final nuevaImagen = File(path)
        ..writeAsBytesSync(img.encodeJpg(imagenReducida, quality: 50));

      return nuevaImagen;
    }




  
  @override
Widget build(BuildContext context) {
  return 
  WillPopScope(
     onWillPop: () async {
        if (!informeGuardado) {

          bool? salir = await showDialog(
            context: context,
            builder: (context) {

              return AlertDialog(
                title: Text("Advertencia"),
                content: Text(
                  "El informe no ha sido guardado. ¿Desea salir sin guardar?"
                ),
                actions: [

                  TextButton(
                    onPressed: () {
                      Navigator.pop(context, false);
                    },
                    child: Text("Cancelar",style: TextStyle(
                        color: Color.fromRGBO(0, 157, 67, 1),
                        fontWeight: FontWeight.bold,),),
                  ),

                  TextButton(
                    onPressed: () {
                      Navigator.pop(context, true);
                    },
                    child: Text("Salir",style: TextStyle(
                          color: Color.fromRGBO(0, 157, 67, 1),
                          fontWeight: FontWeight.bold,),),
                  ),

                ],
              );

            },
          );

          return salir ?? false;

        }

        return true;
      },
   
      child: Scaffold(
        
        appBar: AppBar(
        title: Text("Nuevo Informe",style: TextStyle(
               color: Color.fromRGBO(0, 157, 67, 1),
               fontWeight: FontWeight.bold,),
        ),

      ),
      body: Padding(
        padding: EdgeInsets.all(16),
        child: ListView(
          children: [

            

            TextField(
              controller: ubicacionController,
              decoration: InputDecoration(labelText: "Proyecto"),
              onChanged: (value) {
                guardarInforme();
                //Future.delayed(Duration(milliseconds: 1200), () {
                //ScaffoldMessenger.of(context).showSnackBar(
                //  SnackBar(content: Text("Guardado automáticamente")),
                //);
              //});
              }
            ),
            SizedBox(height: 10),
            TextField(
              controller: equipoController,
              decoration: InputDecoration(labelText: "Empresa"),
              onChanged: (value) {
                guardarInforme();
                //Future.delayed(Duration(milliseconds: 1200), () {
                //ScaffoldMessenger.of(context).showSnackBar(
                //  SnackBar(content: Text("Guardado automáticamente")),
                //);
              //});
              }
            ),
            SizedBox(height: 20),
          

          DropdownButtonFormField<String>(
                value: tipoIntervencion,
                decoration: InputDecoration(
                  labelText: "Tipo de intervención",
                  labelStyle: TextStyle(color: Color.fromRGBO(0, 157, 67, 1)),
                  enabledBorder: OutlineInputBorder(
                    borderSide: BorderSide(
                      color: Color.fromRGBO(0, 157, 67, 1),
                      width: 2,
                    ),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderSide: BorderSide(
                      color: Color.fromRGBO(0, 157, 67, 1),
                      width: 2,
                    ),
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                icon: Icon(Icons.arrow_drop_down, color: Color.fromRGBO(0, 157, 67, 1)),
                dropdownColor: Colors.white,
                items: tipos.map((String tipo) {
                  IconData icono;

                  if (tipo == "Mantenimiento") {
                    icono = Icons.build;
                  } else if (tipo == "Inspección") {
                    icono = Icons.search;
                  } else if (tipo == "Reparación") {
                    icono = Icons.handyman;
                  } else {
                    icono = Icons.settings;
                  }

                  return DropdownMenuItem<String>(
                    value: tipo,
                    child: Row(
                      children: [
                        Icon(icono, color: Color.fromRGBO(0, 157, 67, 1)),
                        SizedBox(width: 10),
                        Text(
                          tipo,
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  );
                }).toList(),
                onChanged: (String? nuevoValor) {
                  setState(() {
                    tipoIntervencion = nuevoValor;
                  });
                  guardarInforme();
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text("Cambios guardados"),
                      duration: Duration(milliseconds: 400),
                      behavior: SnackBarBehavior.floating,
                    ),
                  );
                },
              ),
                    
                
           
            ListView.builder(
              shrinkWrap: true,
              physics: NeverScrollableScrollPhysics(),
              itemCount: evidencias.length,
              itemBuilder: (context, index) {
                return Card(
                  margin: EdgeInsets.symmetric(vertical: 8),
                  child: Column(
                    children: [

                      Stack(
                        children: [
                          GestureDetector(
                            onTap: () {
                              mostrarImagen(evidencias[index].imagen);
                            },
                            child: Image.file(
                              evidencias[index].imagen,
                              height: 200,
                              width: double.infinity,
                              fit: BoxFit.cover,
                            ),
                          ),

                          Positioned(
                            top: 5,
                            right: 5,
                            child: IconButton(
                              icon: Icon(Icons.delete, color: Colors.red),
                              onPressed: () {
                                showDialog(context: context,
                                  builder: (context) => AlertDialog(
                                    title: Text("Eliminar evidencia"),
                                    content: Text("¿Desea eliminar esta foto?"),
                                    actions: [
                                      TextButton(
                                        child: Text("Cancelar"),
                                        style: ElevatedButton.styleFrom(
                                          //backgroundColor: Colors.white,
                                          foregroundColor: Color.fromRGBO(0, 157, 67, 1), // texto verde
                                        ),
                                        onPressed: () => Navigator.pop(context),
                                      ),
                                      TextButton(
                                        child: Text("Eliminar"),
                                        style: ElevatedButton.styleFrom(
                                            //backgroundColor: Colors.white,
                                            foregroundColor: Color.fromRGBO(0, 157, 67, 1), // texto verde
                                          ),
                                        onPressed: () {
                                          setState(() {
                                            evidencias.removeAt(index);
                                          });
                                          guardarInforme();
                                          Navigator.pop(context);
                                        },
                                      ),
                                    ],
                                  ),
                                );
                                guardarInforme();
                              },
                            ),
                          ),

                          Positioned(
                            top: 5,
                            left: 5,
                            child: IconButton(
                              icon: Icon(Icons.camera_alt, color: Colors.white),
                              onPressed: () {
                                mostrarOpcionesFoto(reemplazarIndex: index);
                              },
                            ),
                          ),
                          Positioned(
                            bottom: 5,
                            right: 5,
                            child: IconButton(
                              icon: Icon(Icons.share, color: Colors.white),
                              onPressed: () {
                                compartirImagen(evidencias[index].imagen,evidencias[index].comentario);
                              },
                            ),
                          ),


                        ],
                      ),

                      Padding(
                        padding: EdgeInsets.all(8),
                        child: TextField(
                          controller: evidencias[index].controller,
                          decoration: InputDecoration(
                            labelText: "Comentario",
                            border: OutlineInputBorder(),
                          ),
                          onChanged: (value) {
                            evidencias[index].comentario = value;
                            guardarInforme();
                          },
                        ),
                      )

                    ],
                  ),
                );
              },
            ),



            SizedBox(height: 25),

            ElevatedButton(
              onPressed: mostrarOpcionesFoto,
              style: TextButton.styleFrom(
                  backgroundColor: Color.fromRGBO(0, 157, 67, 1), // color de fondo verde
                  foregroundColor: Colors.white, // color del texto
                ),
              child: Text("Agregar Evidencia"),
               
            ),


            SizedBox(height: 25),

            ElevatedButton(
              style: TextButton.styleFrom(
                  backgroundColor: Color.fromRGBO(0, 157, 67, 1), // color de fondo verde
                  foregroundColor: Colors.white, // color del texto
              ),
              child: Text("Guardar Informe"),
              
              onPressed: () async {

                await guardarInforme();
                informeGuardado = true;
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text("Informe guardado")),
                );
              },
            ),
            SizedBox(height: 25),
            //ElevatedButton(
            //  child: Text("VER PDF"),
            //  onPressed: () {

            //    generarPDF(
            //      ubicacionController.text,
             //     equipoController.text,
            //      evidencias,
            //  );

            // },
           // ),

         ElevatedButton(
          
            onPressed: () async {
              await guardarInforme();
             
              final pdfData = generarPDFBytes(
                ubicacionController.text= formatearProyecto(ubicacionController.text),
                equipoController.text=equipoController.text.toUpperCase(),
                tipoIntervencion ?? "",
                fechaCreacion ?? "",
                fecha ?? "",
                evidencias,
              );
               
              
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => VistaPreviaPDF(pdfBytes: pdfData),
                ),
              );
            },
            
            style: ElevatedButton.styleFrom(
                  backgroundColor: Color.fromRGBO(0, 157, 67, 1), // color de fondo verde
                  foregroundColor: Colors.white, // color del texto
                ),
            child: Text("Ver PDF"),
          ),

          SizedBox(height: 25),
           ElevatedButton(
                onPressed: () async {
                  await guardarInforme();
                  String ruta = await generarPDF(
                    ubicacionController.text=formatearProyecto(ubicacionController.text),
                    equipoController.text=equipoController.text.toUpperCase(),
                    tipoIntervencion ?? "",
                    fechaCreacion ?? "",
                    fecha ??"",
                    evidencias,
                  );

                  if (compartiendo) return;

                    try {
                      compartiendo = true;

                      await Share.shareXFiles(
                        [XFile(ruta)],
                        text: "Reporte técnico eléctrico",
                      );

                    } catch (e) {
                      print(e);
                    } finally {
                      compartiendo = false;
                    }

                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Color.fromRGBO(0, 157, 67, 1), // color de fondo verde
                  foregroundColor: Colors.white, // color del texto
                ),
                child: Text("Compartir informe"),
                
              ),
          ],
        ),
      ),
    ),
   );
  }
}