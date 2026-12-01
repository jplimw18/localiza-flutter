import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:json_annotation/json_annotation.dart';

import '../domain/endereco.dart';
import '../dto/pesquisa_endereco.dart';
import '../dto/consulta_cep_request.dart';
import '../dto/consulta_cep_response.dart';

class ConsultaException implements Exception {
  const ConsultaException(this.mensagem);
  final String mensagem;
}

class Cepify {
  Cepify(this.client);
  final http.Client client;

  Future<ConsultaCepResponse> buscar(ConsultaCepRequest pedido) {
    return _consultar(
      Uri.https('cepify.com.br', '/v1/ceps/${pedido.cep}'),
      erroFormato: 'CEP mal formatado. Informe 8 dígitos.',
      converter: (dados) => ConsultaCepResponse(_endereco(dados)),
    );
  }

  Future<PesquisaEnderecoResponse> pesquisar(PesquisaEnderecoRequest pedido) {
    return _consultar(
      Uri.https('cepify.com.br', '/v1/ceps', pedido.parametros),
      erroFormato: 'Verifique a UF, o município e o logradouro.',
      converter: (dados) {
        if (dados is! List) throw const FormatException();
        return PesquisaEnderecoResponse(dados.map(_endereco).toList());
      },
    );
  }

  Endereco _endereco(Object? dados) {
    if (dados is! Map<String, dynamic>) throw const FormatException();
    final endereco = Endereco.fromJson(dados);
    if (!ConsultaCepRequest.valido(endereco.cep)) throw const FormatException();
    return endereco;
  }

  Future<T> _consultar<T>(
    Uri uri, {
    required String erroFormato,
    required T Function(Object?) converter,
  }) async {
    try {
      final resposta = await client
          .get(uri)
          .timeout(const Duration(seconds: 15));
      switch (resposta.statusCode) {
        case 200:
          return converter(jsonDecode(utf8.decode(resposta.bodyBytes)));
        case 400:
          throw ConsultaException(erroFormato);
        case 404:
          throw const ConsultaException('CEP não encontrado.');
        default:
          throw const ConsultaException(
            'Serviço indisponível. Tente novamente.',
          );
      }
    } on TimeoutException {
      throw const ConsultaException(
        'A consulta demorou demais. Tente novamente.',
      );
    } on http.ClientException {
      throw const ConsultaException(
        'Falha na conexão. Verifique sua internet.',
      );
    } on FormatException {
      throw const ConsultaException('Resposta inválida da Cepify.');
    } on CheckedFromJsonException {
      throw const ConsultaException('Resposta inválida da Cepify.');
    }
  }
}
