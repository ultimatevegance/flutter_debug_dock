// ignore_for_file: deprecated_member_use

// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'demo_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class DemoLocalizationsEs extends DemoLocalizations {
  DemoLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get language => 'Idioma';

  @override
  String get development => 'Desarrollo';

  @override
  String get developmentHint => 'API locales simuladas y registros detallados';

  @override
  String get staging => 'Preproducción';

  @override
  String get stagingHint => 'Pruebas previas a la publicación';

  @override
  String get production => 'Producción';

  @override
  String get productionHint => 'Prueba en producción de solo lectura';

  @override
  String get prefs => 'Preferencias';

  @override
  String get intro =>
      'Ejecuta un ejemplo y abre el panel para ver el resultado.';

  @override
  String requestError(String method, String error) {
    return 'Error de $method ($error)';
  }

  @override
  String captured(String request) {
    return '$request (registrada)';
  }

  @override
  String get logsEmitted => 'Se generaron 4 registros con traza de pila';

  @override
  String get channelsRecorded => 'Se registraron 2 eventos de canal';

  @override
  String get jankSimulated => 'Se simuló un salto de unos 48 ms';

  @override
  String switched(String name) {
    return 'Entorno cambiado a $name';
  }

  @override
  String get sendExamples => 'Enviar solicitudes de prueba';

  @override
  String get sendExamplesHint => 'Simula GET 200 y error 500 con Dio';

  @override
  String get sendLog => 'Generar registro de error';

  @override
  String get sendLogHint => 'Registra una advertencia y una traza de error';

  @override
  String get lab => 'Lab Debug Dock';

  @override
  String get open => 'Abrir panel';

  @override
  String environment(String name) {
    return 'Entorno · $name';
  }

  @override
  String get requests => 'Solicitudes de red';

  @override
  String get requestsHint =>
      'Prueba un pedido, una solicitud lenta o un pago fallido. Todo funciona sin conexión.';

  @override
  String get order => 'POST 201 Pedido';

  @override
  String get slow => 'Demora 320 ms';

  @override
  String get postError => 'POST 500 Error';

  @override
  String get diagnostics => 'Registros, canales y fotogramas lentos';

  @override
  String get diagnosticsHint =>
      'Genera registros de varios niveles, trazas de MethodChannel y retrasos de interfaz.';

  @override
  String get emitLogs => 'Generar registros';

  @override
  String get recordCalls => 'Registrar llamadas';

  @override
  String get triggerJank => 'Simular salto de 48 ms';

  @override
  String get inspect => 'Inspeccionar colores y espaciado';

  @override
  String get inspectHint =>
      'Prueba el cuentagotas, el inspector de widgets y la regla en estas muestras.';

  @override
  String get blue => 'Azul';

  @override
  String get violet => 'Violeta';

  @override
  String get emerald => 'Esmeralda';

  @override
  String get amber => 'Ámbar';

  @override
  String get crimson => 'Carmesí';

  @override
  String get boxA => 'Área A\nFija para medir';

  @override
  String get boxB => 'Área B\nEspacio de 24 px';

  @override
  String get stateTitle => 'Cambios de estado';

  @override
  String get stateHint =>
      'Añade un artículo, activa un cupón o simula un pago fallido. Revisa los cambios en el panel.';

  @override
  String get stateCart => 'Añadir artículo';

  @override
  String get stateCoupon => 'Alternar cupón';

  @override
  String get stateCheckout => 'Pagar';

  @override
  String get stateOpen => 'Inspector de estado';
}
