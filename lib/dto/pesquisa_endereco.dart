import '../domain/endereco.dart';

class PesquisaEnderecoRequest {
  const PesquisaEnderecoRequest({
    required this.uf,
    required this.municipio,
    required this.logradouro,
  });

  final String uf;
  final String municipio;
  final String logradouro;

  Map<String, String> get parametros => {
    'uf': uf.trim().toUpperCase(),
    'municipio': municipio.trim(),
    'logradouro': logradouro.trim(),
  };
}

class PesquisaEnderecoResponse {
  const PesquisaEnderecoResponse(this.enderecos);
  final List<Endereco> enderecos;
}
