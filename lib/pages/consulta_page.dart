// O exercício usa a biblioteca Material distribuída com o Flutter.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import '../dto/consulta_cep_request.dart';
import '../dto/consulta_cep_response.dart';
import '../services/cepify.dart';
import '../widgets/formulario_consulta.dart';
import '../widgets/resultado_consulta.dart';

import 'pesquisa_endereco_page.dart';

class ConsultaPage extends StatefulWidget {
  const ConsultaPage({super.key});

  @override
  State<ConsultaPage> createState() => _ConsultaPageState();
}

class _ConsultaPageState extends State<ConsultaPage> {
  final _campo = TextEditingController();
  final _form = GlobalKey<FormState>();
  final _client = http.Client();
  late final _api = Cepify(_client);
  ConsultaCepResponse? _resultado;
  String? _erro;
  bool _buscando = false;

  @override
  void dispose() {
    _campo.dispose();
    _client.close();
    super.dispose();
  }

  Future<void> _buscar() async {
    if (_buscando || !_form.currentState!.validate()) return;
    final pedido = ConsultaCepRequest(_campo.text);
    FocusScope.of(context).unfocus();
    setState(() {
      _buscando = true;
      _resultado = null;
      _erro = null;
    });
    try {
      final resposta = await _api.buscar(pedido);
      if (mounted) setState(() => _resultado = resposta);
    } on ConsultaException catch (e) {
      if (mounted) setState(() => _erro = e.mensagem);
    } finally {
      if (mounted) setState(() => _buscando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Localiza CEP')),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                FormularioConsulta(
                  chave: _form,
                  controller: _campo,
                  buscando: _buscando,
                  aoBuscar: _buscar,
                  aoEditar: _limparResultado,
                ),
                TextButton(
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => PesquisaEnderecoPage(api: _api),
                    ),
                  ),
                  child: const Text('Buscar por endereço'),
                ),
                const SizedBox(height: 20),
                ResultadoConsulta(
                  buscando: _buscando,
                  erro: _erro,
                  endereco: _resultado?.endereco,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _limparResultado() {
    if (_resultado == null && _erro == null) return;
    setState(() {
      _resultado = null;
      _erro = null;
    });
  }
}
