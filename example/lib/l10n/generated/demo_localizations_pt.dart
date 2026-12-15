// ignore_for_file: deprecated_member_use

// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'demo_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Portuguese (`pt`).
class DemoLocalizationsPt extends DemoLocalizations {
  DemoLocalizationsPt([String locale = 'pt']) : super(locale);

  @override
  String get language => 'Idioma';

  @override
  String get development => 'Desenvolvimento';

  @override
  String get developmentHint => 'APIs locais simuladas e registros detalhados';

  @override
  String get staging => 'Homologação';

  @override
  String get stagingHint => 'Ambiente de testes antes do lançamento';

  @override
  String get production => 'Produção';

  @override
  String get productionHint => 'Teste de produção somente leitura';

  @override
  String get prefs => 'Preferências';

  @override
  String get intro =>
      'Execute um exemplo e abra o painel para ver o resultado.';

  @override
  String requestError(String method, String error) {
    return 'Erro de $method ($error)';
  }

  @override
  String captured(String request) {
    return '$request (registrada)';
  }

  @override
  String get logsEmitted =>
      '4 registros gerados, incluindo a pilha de chamadas';

  @override
  String get channelsRecorded => '2 eventos de canal registrados';

  @override
  String get jankSimulated => 'Atraso de cerca de 48 ms simulado';

  @override
  String switched(String name) {
    return 'Ambiente alterado para $name';
  }

  @override
  String get sendExamples => 'Enviar requisições de teste';

  @override
  String get sendExamplesHint => 'Simula GET 200 e erro 500 via Dio';

  @override
  String get sendLog => 'Gerar registro de erro';

  @override
  String get sendLogHint => 'Registra um aviso e uma pilha de erro';

  @override
  String get lab => 'Lab Debug Dock';

  @override
  String get open => 'Abrir painel';

  @override
  String environment(String name) {
    return 'Ambiente · $name';
  }

  @override
  String get requests => 'Requisições de rede';

  @override
  String get requestsHint =>
      'Teste um pedido, uma requisição lenta ou uma falha no pagamento. Tudo funciona offline.';

  @override
  String get order => 'POST 201 Pedido';

  @override
  String get slow => 'Atraso 320 ms';

  @override
  String get postError => 'POST 500 Erro';

  @override
  String get diagnostics => 'Registros, canais e quadros lentos';

  @override
  String get diagnosticsHint =>
      'Gere registros de vários níveis, rastros de MethodChannel e atrasos na interface.';

  @override
  String get emitLogs => 'Gerar registros';

  @override
  String get recordCalls => 'Registrar chamadas';

  @override
  String get triggerJank => 'Simular atraso de 48 ms';

  @override
  String get inspect => 'Inspecionar cores e espaçamento';

  @override
  String get inspectHint =>
      'Experimente o conta-gotas, o inspetor de widgets e a régua nestas amostras.';

  @override
  String get blue => 'Azul';

  @override
  String get violet => 'Violeta';

  @override
  String get emerald => 'Esmeralda';

  @override
  String get amber => 'Âmbar';

  @override
  String get crimson => 'Carmesim';

  @override
  String get boxA => 'Alvo A\nFixe para medir';

  @override
  String get boxB => 'Alvo B\nEspaço de 24 px';

  @override
  String get stateTitle => 'Alterações de estado';

  @override
  String get stateHint =>
      'Adicione um item, alterne o cupom ou simule uma falha no pagamento. Confira as alterações no painel.';

  @override
  String get stateCart => 'Adicionar item';

  @override
  String get stateCoupon => 'Alternar cupom';

  @override
  String get stateCheckout => 'Finalizar compra';

  @override
  String get stateOpen => 'Inspetor de estado';
}
