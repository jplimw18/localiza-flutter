// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import '../domain/endereco.dart';

class ItemCep extends StatelessWidget {
  const ItemCep({super.key, required this.endereco, required this.aoConsultar});
  final Endereco endereco;
  final ValueChanged<String> aoConsultar;

  @override
  Widget build(BuildContext context) => ListTile(
    contentPadding: EdgeInsets.zero,
    title: Text(endereco.cep),
    subtitle: Text(
      [
        endereco.logradouro,
        endereco.bairro,
        endereco.municipio,
        endereco.uf,
      ].whereType<String>().where((valor) => valor.isNotEmpty).join(' · '),
    ),
    trailing: ElevatedButton(
      onPressed: () => aoConsultar(endereco.cep),
      child: const Text('Consultar'),
    ),
  );
}
