import 'dart:convert';

// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:localiza_flutter/dto/consulta_cep_request.dart';
import 'package:localiza_flutter/domain/endereco.dart';
import 'package:localiza_flutter/widgets/detalhes_endereco.dart';
import 'package:localiza_flutter/main.dart';
import 'package:localiza_flutter/services/cepify.dart';

void main() {
  final pedido = ConsultaCepRequest('01001000');
  test('converte o JSON em Endereco dentro do DTO de resposta', () async {
    final api = Cepify(
      MockClient((req) async {
        expect(req.url.toString(), 'https://cepify.com.br/v1/ceps/01001000');
        return http.Response.bytes(
          utf8.encode(
            '{"cep":"01001000","municipio":"São Paulo","ibge":3550308}',
          ),
          200,
        );
      }),
    );
    final resultado = await api.buscar(pedido);
    expect(resultado.endereco.cep, pedido.cep);
    expect(resultado.endereco.municipio, 'São Paulo');
    expect(resultado.endereco.ibge, 3550308);
    expect(resultado.endereco.complemento, isNull);
  });

  for (final caso in {
    400: 'CEP mal formatado. Informe 8 dígitos.',
    404: 'CEP não encontrado.',
    503: 'Serviço indisponível. Tente novamente.',
    200: 'Resposta inválida da Cepify.',
  }.entries) {
    test('apresenta mensagem para HTTP ${caso.key} sem endereço', () async {
      final api = Cepify(
        MockClient((_) async => http.Response('{}', caso.key)),
      );
      await expectLater(
        api.buscar(pedido),
        throwsA(
          isA<ConsultaException>().having(
            (e) => e.mensagem,
            'mensagem',
            caso.value,
          ),
        ),
      );
    });
  }

  testWidgets('filtra letras e solicita os oito dígitos antes de buscar', (
    tester,
  ) async {
    await tester.pumpWidget(const LocalizaApp());
    await tester.enterText(find.byType(EditableText), '01A00');
    expect(
      tester.widget<EditableText>(find.byType(EditableText)).controller.text,
      '0100',
    );
    await tester.tap(find.text('Buscar por CEP'));
    await tester.pump();
    expect(find.text('Informe os 8 dígitos do CEP.'), findsOneWidget);
  });

  testWidgets('lista um item para cada campo preenchido do endereço', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: DetalhesEndereco(
            endereco: Endereco(
              cep: '01001000',
              municipio: 'São Paulo',
              complemento: ' ',
            ),
          ),
        ),
      ),
    );
    final itens = find.descendant(
      of: find.byType(ListView),
      matching: find.byType(ListTile),
    );
    expect(itens, findsNWidgets(2));
    expect(find.widgetWithText(ListTile, '01001000'), findsOneWidget);
    expect(find.widgetWithText(ListTile, 'São Paulo'), findsOneWidget);
  });

  testWidgets('permite rolar os detalhes para revelar o último campo', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ListView(
            children: const [
              DetalhesEndereco(
                endereco: Endereco(
                  cep: '01001000',
                  logradouro: 'Praça da Sé',
                  bairro: 'Sé',
                  municipio: 'São Paulo',
                  uf: 'SP',
                  siafi: '7107',
                ),
              ),
            ],
          ),
        ),
      ),
    );
    final lista = find.descendant(
      of: find.byType(DetalhesEndereco),
      matching: find.byType(ListView),
    );
    expect(tester.getSize(lista).height, 240);
    final ultimo = find.text('Código SIAFI').hitTestable();
    expect(ultimo, findsNothing);
    await tester.drag(lista, const Offset(0, -300));
    await tester.pumpAndSettle();
    expect(ultimo, findsOneWidget);
  });
}
