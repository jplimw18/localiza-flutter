class ConsultaCepRequest {
  ConsultaCepRequest(this.cep) {
    if (!valido(cep)) {
      throw const FormatException('Informe um CEP de 8 dígitos.');
    }
  }

  final String cep;

  static bool valido(String cep) => RegExp(r'^[0-9]{8}$').hasMatch(cep);
}
