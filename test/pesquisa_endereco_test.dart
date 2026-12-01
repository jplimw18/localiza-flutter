// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:localiza_flutter/pages/pesquisa_endereco_page.dart';
import 'package:localiza_flutter/services/cepify.dart';

void main() {
  testWidgets('busca com os três filtros e consulta o CEP da segunda linha', (
    tester,
  ) async {
    final chamadas = <Uri>[];
    final client = MockClient((req) async {
      chamadas.add(req.url);
      if (req.url.path == '/v1/ceps') {
        return http.Response('[{"cep":"01001000"},{"cep":"01001001"}]', 200);
      }
      return http.Response(
        '{"cep":"01001001","bairro":"Bairro consultado"}',
        200,
      );
    });
    await tester.pumpWidget(
      MaterialApp(home: PesquisaEnderecoPage(api: Cepify(client))),
    );
    await tester.tap(find.text('Buscar CEPs'));
    await tester.pump();
    expect(chamadas, isEmpty);
    expect(find.text('Selecione a UF.'), findsOneWidget);
    await tester.tap(find.byType(DropdownButtonFormField<String>));
    await tester.pumpAndSettle();
    final opcao = find.text('AC').last;
    await tester.ensureVisible(opcao);
    await tester.tap(opcao);
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).first, ' Rio Branco ');
    await tester.enterText(find.byType(TextFormField).last, 'Brasil');
    await tester.tap(find.text('Buscar CEPs'));
    await tester.pumpAndSettle();
    expect(chamadas.single.queryParameters, {
      'uf': 'AC',
      'municipio': 'Rio Branco',
      'logradouro': 'Brasil',
    });
    final botoes = find.widgetWithText(ElevatedButton, 'Consultar');
    expect(botoes, findsNWidgets(2));
    await tester.ensureVisible(botoes.last);
    await tester.tap(botoes.last);
    await tester.pumpAndSettle();
    expect(chamadas.last.path, '/v1/ceps/01001001');
    expect(find.text('Bairro consultado'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(botoes, findsNWidgets(2));
    expect(chamadas.length, 2);
  });
}
