import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'main.dart';
class ConfiguracionInicial extends StatefulWidget {
  @override
  _ConfiguracionInicialState createState() => _ConfiguracionInicialState();
}

class _ConfiguracionInicialState extends State<ConfiguracionInicial> {

  TextEditingController nombreController = TextEditingController();
  TextEditingController apellidoController = TextEditingController();

  final Color verdeApp = Color.fromRGBO(0, 157, 67, 1);
  //FUNCION GUARDAR DATOS
  Future<void> guardarDatos() async {

    if (nombreController.text.isEmpty || apellidoController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Ingrese nombres y apellidos")),
      );
      return;
    }
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('nombre', formatearNombre(nombreController.text));
    await prefs.setString('apellido', formatearNombre(apellidoController.text));

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (context) => HomeScreen(),
      ),
    );
  }
  //FUNCION FORMATEAR NOMBRE Y APELLIDOS
  String formatearNombre(String texto) {
    if (texto.isEmpty) return texto;

    return texto[0].toUpperCase() + texto.substring(1).toLowerCase();
  }

  @override
  Widget build(BuildContext context) {

    return 
    
    Scaffold(
      appBar: AppBar(
        title: Text("Configuración inicial"),
        foregroundColor: Colors.white,
        backgroundColor: verdeApp,
      ),

      body: Padding(
        padding: EdgeInsets.all(20),
        child: Column(
          children: [
            Image.asset("assets/logo.png",height: 110,),
            SizedBox(height: 20),

      

            Text(
              "Registro de Usuario",
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: verdeApp,
              ),
            ),

            SizedBox(height: 25),

            TextField(
              controller: nombreController,
              decoration: InputDecoration(
                labelText: "Nombres",
                labelStyle: TextStyle(color: verdeApp),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                focusedBorder: OutlineInputBorder(
                  borderSide: BorderSide(color: verdeApp, width: 2),
                ),
              ),
            ),

            SizedBox(height: 15),

            TextField(
              controller: apellidoController,
              decoration: InputDecoration(
                labelText: "Apellidos",
                labelStyle: TextStyle(color: verdeApp),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                focusedBorder: OutlineInputBorder(
                  borderSide: BorderSide(color: verdeApp, width: 2),
                ),
              ),
            ),

            SizedBox(height: 25),

            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(

                style: ElevatedButton.styleFrom(
                  backgroundColor: verdeApp,
                ),

                onPressed: guardarDatos,
                child: Text(
                  
                  "Guardar",
                  
                  style: TextStyle(fontSize: 18,color: Colors.white,),
                  
                ),
              ),
            )

          ],
        ),
      ),
    );
  }
}