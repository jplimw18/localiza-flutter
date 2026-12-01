import 'package:json_annotation/json_annotation.dart';

part 'endereco.g.dart';

@JsonSerializable(checked: true, createToJson: false)
class Endereco {
  const Endereco({
    required this.cep,
    this.logradouro,
    this.complemento,
    this.bairro,
    this.municipio,
    this.ibge,
    this.uf,
    this.nome,
    this.estado,
    this.regiao,
    this.ddd,
    this.siafi,
  });

  final String cep;
  final String? logradouro;
  final String? complemento;
  final String? bairro;
  final String? municipio;
  final int? ibge;
  final String? uf;
  final String? nome;
  final String? estado;
  final String? regiao;
  final String? ddd;
  final String? siafi;

  factory Endereco.fromJson(Map<String, dynamic> json) =>
      _$EnderecoFromJson(json);
}
