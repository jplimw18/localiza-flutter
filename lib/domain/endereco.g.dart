// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'endereco.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Endereco _$EnderecoFromJson(Map<String, dynamic> json) =>
    $checkedCreate('Endereco', json, ($checkedConvert) {
      final val = Endereco(
        cep: $checkedConvert('cep', (v) => v as String),
        logradouro: $checkedConvert('logradouro', (v) => v as String?),
        complemento: $checkedConvert('complemento', (v) => v as String?),
        bairro: $checkedConvert('bairro', (v) => v as String?),
        municipio: $checkedConvert('municipio', (v) => v as String?),
        ibge: $checkedConvert('ibge', (v) => (v as num?)?.toInt()),
        uf: $checkedConvert('uf', (v) => v as String?),
        nome: $checkedConvert('nome', (v) => v as String?),
        estado: $checkedConvert('estado', (v) => v as String?),
        regiao: $checkedConvert('regiao', (v) => v as String?),
        ddd: $checkedConvert('ddd', (v) => v as String?),
        siafi: $checkedConvert('siafi', (v) => v as String?),
      );
      return val;
    });
