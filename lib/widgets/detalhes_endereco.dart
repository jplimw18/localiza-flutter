// O exercício usa a biblioteca Material distribuída com o Flutter.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import '../domain/endereco.dart';

class DetalhesEndereco extends StatelessWidget {
  const DetalhesEndereco({super.key, required this.endereco});
  final Endereco endereco;

  @override
  Widget build(BuildContext context) {
    final campos = <String, String?>{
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
    };

    return ConstrainedBox(
      constraints: const BoxConstraints(maxHeight: 240),
      child: ListView(
        shrinkWrap: true,
        primary: false,
        scrollDirection: Axis.vertical,
        padding: const EdgeInsets.all(20),
        children: [
          for (final campo in campos.entries)
            if (campo.value?.trim().isNotEmpty ?? false)
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(campo.value!),
                subtitle: Text(campo.key),
              ),
        ],
      ),
    );
  }
}
