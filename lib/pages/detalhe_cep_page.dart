// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import '../dto/consulta_cep_request.dart';
import '../dto/consulta_cep_response.dart';
import '../services/cepify.dart';
import '../widgets/resultado_consulta.dart';

class DetalheCepPage extends StatefulWidget {
  const DetalheCepPage({super.key, required this.api, required this.cep});
  final Cepify api;
  final String cep;

  @override
  State<DetalheCepPage> createState() => _DetalheCepPageState();
}

class _DetalheCepPageState extends State<DetalheCepPage> {
  late final _consulta = widget.api.buscar(ConsultaCepRequest(widget.cep));

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text('CEP ${widget.cep}')),
    body: SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          FutureBuilder<ConsultaCepResponse>(
            future: _consulta,
            builder: (_, snapshot) {
              final erro = snapshot.error;
              return ResultadoConsulta(
                buscando: snapshot.connectionState != ConnectionState.done,
                erro: erro is ConsultaException ? erro.mensagem : null,
                endereco: snapshot.data?.endereco,
              );
            },
          ),
        ],
      ),
    ),
  );
}
