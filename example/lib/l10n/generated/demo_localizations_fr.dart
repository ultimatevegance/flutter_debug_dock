// ignore_for_file: deprecated_member_use

// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'demo_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class DemoLocalizationsFr extends DemoLocalizations {
  DemoLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get language => 'Langue';

  @override
  String get development => 'Développement';

  @override
  String get developmentHint => 'API locales simulées et journaux détaillés';

  @override
  String get staging => 'Préproduction';

  @override
  String get stagingHint => 'Environnement de test avant publication';

  @override
  String get production => 'Production';

  @override
  String get productionHint => 'Production pilote en lecture seule';

  @override
  String get prefs => 'Préférences';

  @override
  String get intro =>
      'Lancez un exemple, puis ouvrez le panneau pour voir le résultat.';

  @override
  String requestError(String method, String error) {
    return 'Erreur $method ($error)';
  }

  @override
  String captured(String request) {
    return '$request (enregistrée)';
  }

  @override
  String get logsEmitted => '4 entrées enregistrées, pile d’appels comprise';

  @override
  String get channelsRecorded => '2 événements de canal enregistrés';

  @override
  String get jankSimulated => 'Saccade d’environ 48 ms simulée';

  @override
  String switched(String name) {
    return 'Environnement actif : $name';
  }

  @override
  String get sendExamples => 'Envoyer des requêtes de test';

  @override
  String get sendExamplesHint =>
      'Simuler une réponse 200 et une erreur 500 avec Dio';

  @override
  String get sendLog => 'Générer une erreur de test';

  @override
  String get sendLogHint =>
      'Enregistrer un avertissement et une trace d’erreur';

  @override
  String get lab => 'Labo Debug Dock';

  @override
  String get open => 'Ouvrir';

  @override
  String environment(String name) {
    return 'Env. · $name';
  }

  @override
  String get requests => 'Requêtes réseau';

  @override
  String get requestsHint =>
      'Simulez une commande, une requête lente ou un échec de paiement. Tout fonctionne hors ligne.';

  @override
  String get order => 'POST 201 Commande';

  @override
  String get slow => 'Délai 320 ms';

  @override
  String get postError => 'POST 500 Erreur';

  @override
  String get diagnostics => 'Journaux, canaux et saccades';

  @override
  String get diagnosticsHint =>
      'Générez des journaux de plusieurs niveaux, des traces MethodChannel et des ralentissements.';

  @override
  String get emitLogs => 'Générer des journaux';

  @override
  String get recordCalls => 'Enregistrer des appels';

  @override
  String get triggerJank => 'Simuler un retard de 48 ms';

  @override
  String get inspect => 'Inspecter les couleurs et espacements';

  @override
  String get inspectHint =>
      'Essayez la pipette, l’inspecteur de widgets et la règle sur ces échantillons.';

  @override
  String get blue => 'Bleu';

  @override
  String get violet => 'Violet';

  @override
  String get emerald => 'Émeraude';

  @override
  String get amber => 'Ambre';

  @override
  String get crimson => 'Carmin';

  @override
  String get boxA => 'Zone A\nÉpinglez pour mesurer';

  @override
  String get boxB => 'Zone B\nÉcart de 24 px';

  @override
  String get stateTitle => 'Changements d’état';

  @override
  String get stateHint =>
      'Ajoutez un article, activez un coupon ou simulez un échec de paiement, puis inspectez les changements.';

  @override
  String get stateCart => 'Ajouter un article';

  @override
  String get stateCoupon => 'Activer ou désactiver le coupon';

  @override
  String get stateCheckout => 'Paiement';

  @override
  String get stateOpen => 'Inspecteur d’état';
}
