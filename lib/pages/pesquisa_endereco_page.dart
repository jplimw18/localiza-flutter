// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'detalhe_cep_page.dart';
import '../dto/pesquisa_endereco.dart';
import '../services/cepify.dart';
import '../widgets/filtros_endereco.dart';
import '../widgets/item_cep.dart';

class PesquisaEnderecoPage extends StatefulWidget {
  const PesquisaEnderecoPage({super.key, required this.api});
  final Cepify api;

  @override
  State<PesquisaEnderecoPage> createState() => _PesquisaEnderecoPageState();
}

class _PesquisaEnderecoPageState extends State<PesquisaEnderecoPage> {
  PesquisaEnderecoResponse? _resultado;
  bool _buscando = false;
  String? _erro;

  void _limpar() {
    if (_resultado == null && _erro == null) return;
    setState(() {
      _resultado = null;
      _erro = null;
    });
  }

  Future<void> _pesquisar(PesquisaEnderecoRequest pedido) async {
    if (_buscando) return;
    setState(() {
      _buscando = true;
      _erro = null;
      _resultado = null;
    });
    try {
      final resposta = await widget.api.pesquisar(pedido);
      if (mounted) setState(() => _resultado = resposta);
    } on ConsultaException catch (e) {
      if (mounted) setState(() => _erro = e.mensagem);
    } finally {
      if (mounted) setState(() => _buscando = false);
    }
  }

  void _consultarCep(String cep) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => DetalheCepPage(api: widget.api, cep: cep),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Buscar por endereço')),
    body: SafeArea(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              FiltrosEndereco(
                buscando: _buscando,
                aoPesquisar: _pesquisar,
                aoEditar: _limpar,
              ),
              const SizedBox(height: 20),
              if (_buscando)
                const LinearProgressIndicator(semanticsLabel: 'Buscando CEPs'),
              if (_erro != null)
                Semantics(liveRegion: true, child: Text(_erro!)),
              if (_resultado case final resposta?)
                if (resposta.enderecos.isEmpty)
                  const Text('Nenhum CEP encontrado.')
                else
                  for (final endereco in resposta.enderecos)
                    ItemCep(endereco: endereco, aoConsultar: _consultarCep),
            ],
          ),
        ),
      ),
    ),
  );
}
