// O exercício usa a biblioteca Material distribuída com o Flutter.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import '../domain/endereco.dart';
import 'detalhes_endereco.dart';

class ResultadoConsulta extends StatelessWidget {
  const ResultadoConsulta({
    super.key,
    required this.buscando,
    this.erro,
    this.endereco,
  });
  final bool buscando;
  final String? erro;
  final Endereco? endereco;

  @override
  Widget build(BuildContext context) {
    if (buscando) {
      return const LinearProgressIndicator(semanticsLabel: 'Buscando endereço');
    }
    if (erro case final mensagem?) {
      return Semantics(liveRegion: true, child: Text(mensagem));
    }
    if (endereco case final encontrado?) {
      return DetalhesEndereco(endereco: encontrado);
    }
    return const SizedBox.shrink();
  }
}
