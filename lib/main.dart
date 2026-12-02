// O exercício usa a biblioteca Material distribuída com o Flutter.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'pages/consulta_page.dart';

void main() => runApp(const LocalizaApp());

class LocalizaApp extends StatelessWidget {
  const LocalizaApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Localiza CEP',
    theme: ThemeData(colorSchemeSeed: Colors.teal),
    debugShowCheckedModeBanner: false,
    home: const ConsultaPage(),
  );
}
