import 'package:flutter/material.dart';
import 'package:printing/printing.dart';
import 'dart:typed_data';

class VistaPreviaPDF extends StatelessWidget {
  final Future<Uint8List> pdfBytes;

  VistaPreviaPDF({required this.pdfBytes});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Previsualizar PDF")),
      body: PdfPreview(
        build: (format) => pdfBytes,
      ),
    );
  }
}