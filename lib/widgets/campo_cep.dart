// O exercício usa a biblioteca Material distribuída com o Flutter.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show FilteringTextInputFormatter;
import '../dto/consulta_cep_request.dart';

class CampoCep extends StatelessWidget {
  const CampoCep({
    super.key,
    required this.controller,
    required this.habilitado,
    required this.aoBuscar,
    required this.aoEditar,
  });
  final TextEditingController controller;
  final bool habilitado;
  final VoidCallback aoBuscar;
  final VoidCallback aoEditar;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      enabled: habilitado,
      keyboardType: TextInputType.number,
      textInputAction: TextInputAction.search,
      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
      maxLength: 8,
      decoration: const InputDecoration(
        labelText: 'CEP',
        hintText: '01001000',
        border: OutlineInputBorder(),
      ),
      validator: (valor) => ConsultaCepRequest.valido(valor ?? '')
          ? null
          : 'Informe os 8 dígitos do CEP.',
      onFieldSubmitted: (_) => aoBuscar(),
      onChanged: (_) => aoEditar(),
    );
  }
}
