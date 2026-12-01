// O exercício usa a biblioteca Material distribuída com o Flutter.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show FilteringTextInputFormatter;
import 'package:http/http.dart' as http;

import 'dto/consulta_cep_request.dart';
import 'dto/consulta_cep_response.dart';
import 'services/cepify.dart';

void main() => runApp(const LocalizaApp());

class LocalizaApp extends StatelessWidget {
  const LocalizaApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Localiza CEP',
    theme: ThemeData(colorSchemeSeed: Colors.teal),
    home: const ConsultaPage(),
  );
}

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
    final endereco = _resultado?.endereco;
    return Scaffold(
      appBar: AppBar(title: const Text('Localiza CEP')),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: Form(
              key: _form,
              child: ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  TextFormField(
                    controller: _campo,
                    enabled: !_buscando,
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
                    onFieldSubmitted: (_) => _buscar(),
                    onChanged: (_) {
                      if (_resultado != null || _erro != null) {
                        setState(() {
                          _resultado = null;
                          _erro = null;
                        });
                      }
                    },
                  ),
                  FilledButton(
                    onPressed: _buscando ? null : _buscar,
                    child: const Text('Buscar endereço'),
                  ),
                  const SizedBox(height: 20),
                  if (_buscando)
                    const LinearProgressIndicator(
                      semanticsLabel: 'Buscando endereço',
                    ),
                  if (_erro != null)
                    Semantics(liveRegion: true, child: Text(_erro!)),
                  if (endereco != null)
                    for (final campo in <String, String?>{
                      'CEP': endereco.cep,
                      'Logradouro': endereco.logradouro,
                      'Complemento': endereco.complemento,
                      'Bairro': endereco.bairro,
                      'Município': endereco.municipio,
                      'UF': endereco.uf,
                      'Estado': endereco.estado,
                      'Região': endereco.regiao,
                      'Nome': endereco.nome,
                      'DDD': endereco.ddd,
                      'Código IBGE': endereco.ibge?.toString(),
                      'Código SIAFI': endereco.siafi,
                    }.entries)
                      if (campo.value?.trim().isNotEmpty ?? false)
                        ListTile(
                          contentPadding: EdgeInsets.zero,
                          title: Text(campo.value!),
                          subtitle: Text(campo.key),
                        ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
