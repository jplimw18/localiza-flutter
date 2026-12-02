import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:json_annotation/json_annotation.dart';

import '../domain/endereco.dart';
import '../dto/consulta_cep_request.dart';
import '../dto/consulta_cep_response.dart';

class ConsultaException implements Exception {
  const ConsultaException(this.mensagem);
  final String mensagem;
}

class Cepify {
  Cepify(this.client);
  final http.Client client;

  Future<ConsultaCepResponse> buscar(ConsultaCepRequest pedido) async {
    try {
      final resposta = await client
          .get(Uri.https('cepify.com.br', '/v1/ceps/${pedido.cep}'))
          .timeout(const Duration(seconds: 15));
      switch (resposta.statusCode) {
        case 200:
          final dados = jsonDecode(utf8.decode(resposta.bodyBytes));
          if (dados is! Map<String, dynamic>) throw const FormatException();
          final endereco = Endereco.fromJson(dados);
          return ConsultaCepResponse(endereco);
        case 400:
          throw const ConsultaException(
            'CEP mal formatado. Informe 8 dígitos.',
          );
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
