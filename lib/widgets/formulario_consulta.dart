// O exercício usa a biblioteca Material distribuída com o Flutter.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'campo_cep.dart';

class FormularioConsulta extends StatelessWidget {
  const FormularioConsulta({
    super.key,
    required this.chave,
    required this.controller,
    required this.buscando,
    required this.aoBuscar,
    required this.aoEditar,
  });
  final GlobalKey<FormState> chave;
  final TextEditingController controller;
  final bool buscando;
  final VoidCallback aoBuscar;
  final VoidCallback aoEditar;

  @override
  Widget build(BuildContext context) => Form(
    key: chave,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        CampoCep(
          controller: controller,
          habilitado: !buscando,
          aoBuscar: aoBuscar,
          aoEditar: aoEditar,
        ),
        ElevatedButton(
          onPressed: buscando ? null : aoBuscar,
          child: const Text('Buscar por CEP'),
        ),
      ],
    ),
  );
}
