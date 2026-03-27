//class Evidencia {
//  String rutaImagen;
//  String comentario;

//  Evidencia(this.rutaImagen, this.comentario);
//}
import 'dart:io';
import 'package:flutter/material.dart';

class Evidencia {

  File imagen;
  String comentario;
  TextEditingController controller;

  Evidencia({
    required this.imagen,
    
    this.comentario = "",
  }) : controller = TextEditingController(text: comentario);

}