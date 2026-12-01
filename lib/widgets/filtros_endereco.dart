// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import '../dto/pesquisa_endereco.dart';

class FiltrosEndereco extends StatefulWidget {
  const FiltrosEndereco({
    super.key,
    required this.buscando,
    required this.aoPesquisar,
    required this.aoEditar,
  });
  final bool buscando;
  final ValueChanged<PesquisaEnderecoRequest> aoPesquisar;
  final VoidCallback aoEditar;

  @override
  State<FiltrosEndereco> createState() => _FiltrosEnderecoState();
}

class _FiltrosEnderecoState extends State<FiltrosEndereco> {
  static const ufs = [
    'AC',
    'AL',
    'AP',
    'AM',
    'BA',
    'CE',
    'DF',
    'ES',
    'GO',
    'MA',
    'MT',
    'MS',
    'MG',
    'PA',
    'PB',
    'PR',
    'PE',
    'PI',
    'RJ',
    'RN',
    'RS',
    'RO',
    'RR',
    'SC',
    'SP',
    'SE',
    'TO',
  ];
  final _form = GlobalKey<FormState>();
  String? _uf;
  String _municipio = '';
  String _logradouro = '';

  void _pesquisar() {
    if (widget.buscando || !_form.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    widget.aoPesquisar(
      PesquisaEnderecoRequest(
        uf: _uf!,
        municipio: _municipio,
        logradouro: _logradouro,
      ),
    );
  }

  String? _validarTexto(String? valor) => (valor ?? '').trim().runes.length < 3
      ? 'Informe pelo menos 3 caracteres.'
      : null;

  @override
  Widget build(BuildContext context) => Form(
    key: _form,
    onChanged: widget.aoEditar,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        DropdownButtonFormField<String>(
          decoration: const InputDecoration(labelText: 'UF'),
          items: [
            for (final uf in ufs) DropdownMenuItem(value: uf, child: Text(uf)),
          ],
          validator: (valor) => valor == null ? 'Selecione a UF.' : null,
          onChanged: widget.buscando ? null : (valor) => _uf = valor,
        ),
        TextFormField(
          enabled: !widget.buscando,
          decoration: const InputDecoration(labelText: 'Município'),
          validator: _validarTexto,
          onChanged: (valor) => _municipio = valor,
        ),
        TextFormField(
          enabled: !widget.buscando,
          decoration: const InputDecoration(labelText: 'Logradouro'),
          validator: _validarTexto,
          onChanged: (valor) => _logradouro = valor,
          onFieldSubmitted: (_) => _pesquisar(),
        ),
        const SizedBox(height: 12),
        FilledButton(
          onPressed: widget.buscando ? null : _pesquisar,
          child: const Text('Buscar CEPs'),
        ),
      ],
    ),
  );
}
