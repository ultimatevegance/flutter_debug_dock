// ignore_for_file: deprecated_member_use

// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'dock_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class DockLocalizationsFr extends DockLocalizations {
  DockLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get language => 'Langue';

  @override
  String get backToTools => 'Retour aux outils';

  @override
  String get unpinTool => 'Désépingler l’outil';

  @override
  String get pinTool => 'Épingler l’outil';

  @override
  String unpinNamed(String name) {
    return 'Désépingler $name';
  }

  @override
  String pinNamed(String name) {
    return 'Épingler $name';
  }

  @override
  String get closeDock => 'Fermer Debug Dock';

  @override
  String get openDock => 'Ouvrir Debug Dock';

  @override
  String get expandDock => 'Agrandir Debug Dock';

  @override
  String get collapseDock => 'Réduire Debug Dock';

  @override
  String get toggleTheme => 'Changer le thème de Debug Dock';

  @override
  String hudStatus(int fps, int count) {
    return '$fps FPS, erreurs non lues : $count';
  }

  @override
  String get search => 'Rechercher…';

  @override
  String get searchTools => 'Outils, mots-clés ou actions…';

  @override
  String get all => 'Tout';

  @override
  String get inspect => 'Inspection';

  @override
  String get network => 'Réseau';

  @override
  String get logs => 'Journaux';

  @override
  String get perf => 'Perf.';

  @override
  String get system => 'Système';

  @override
  String get quickActions => 'Actions rapides';

  @override
  String get emptyCategory => 'Aucun outil dans cette catégorie.';

  @override
  String noTools(String query) {
    return 'Aucun outil ni action ne correspond à « $query ».';
  }

  @override
  String actionFailed(String name, String error) {
    return 'Échec de « $name » ($error)';
  }

  @override
  String get layoutBounds => 'Limites de mise en page';

  @override
  String get slowTwice => 'Ralenti ×2';

  @override
  String get touchDots => 'Points de contact';

  @override
  String get action => 'Action';

  @override
  String get dock => 'Panneau';

  @override
  String get exit => 'Quitter';

  @override
  String switchedEnvironment(String name) {
    return 'Environnement actif : $name';
  }

  @override
  String get console => 'Console';

  @override
  String get consoleHint => 'Journaux et exceptions';

  @override
  String get networkHint => 'HTTP, JSON et cURL';

  @override
  String get performance => 'Performances';

  @override
  String get performanceHint => 'Durée des images et mémoire';

  @override
  String get inspector => 'Inspecteur de widgets';

  @override
  String get inspectorHint => 'Limites et espacements';

  @override
  String get loupe => 'Pipette';

  @override
  String get loupeHint => 'Prélever une couleur';

  @override
  String get ruler => 'Règle';

  @override
  String get rulerHint => 'Repères et grille';

  @override
  String get channels => 'Canaux';

  @override
  String get channelsHint => 'Appels natifs';

  @override
  String get systemEnv => 'Système et env.';

  @override
  String get systemEnvHint => 'Appareil et écran';

  @override
  String get storage => 'Stockage';

  @override
  String get storageHint => 'Clés, valeurs et fichiers';

  @override
  String get cancel => 'Annuler';

  @override
  String get copy => 'Copier';

  @override
  String get clear => 'Effacer';

  @override
  String get resetFilters => 'Réinitialiser les filtres';

  @override
  String copied(String name) {
    return 'Copie de $name effectuée';
  }

  @override
  String get valueCopied => 'Valeur copiée dans le presse-papiers';

  @override
  String get none => 'Aucun';

  @override
  String get dartToNative => 'Dart → Natif';

  @override
  String get nativeToDart => 'Natif → Dart';

  @override
  String get errors => 'Erreurs';

  @override
  String get channelCleared => 'Journaux des canaux effacés';

  @override
  String get filterChannels => 'Filtrer par canal ou méthode…';

  @override
  String get channelFailed => 'Échec de l’appel du canal';

  @override
  String get copiedError => 'Message d’erreur copié';

  @override
  String get arguments => 'Arguments';

  @override
  String get noArguments => 'Aucun argument';

  @override
  String get argumentsCopied => 'Arguments copiés';

  @override
  String get result => 'Résultat';

  @override
  String get resultCopied => 'Résultat copié';

  @override
  String get noChannelMatches => 'Aucun appel correspondant';

  @override
  String get adjustChannels => 'Modifiez le sens de l’appel ou la recherche.';

  @override
  String get emptyChannels => 'Aucun message de canal pour le moment';

  @override
  String get captureChannels =>
      'Choisissez une méthode pour enregistrer les appels MethodChannel et BinaryMessenger.';

  @override
  String get traceChannel => '1. Suivre chaque appel MethodChannel';

  @override
  String get traceCopied => 'Code traceInvoke copié';

  @override
  String get traceAll =>
      '2. Capturer tout le trafic BinaryMessenger dès le démarrage';

  @override
  String get bindingCopied => 'Code DebugKitWidgetsBinding copié';

  @override
  String get debugLevel => 'Débogage';

  @override
  String get infoLevel => 'Info';

  @override
  String get warnLevel => 'Alerte';

  @override
  String get errorLevel => 'Erreur';

  @override
  String get fatalLevel => 'Fatale';

  @override
  String get logCopied => 'Entrée copiée';

  @override
  String logsCopied(int count) {
    return 'Entrées copiées : $count';
  }

  @override
  String get consoleCleared => 'Journaux de la console effacés';

  @override
  String get regexFilter => 'Filtrer par expression régulière…';

  @override
  String get filterLogs => 'Journaux, étiquettes ou piles…';

  @override
  String logCount(int count, int total) {
    return '$count sur $total';
  }

  @override
  String get autoScroll => 'Défilement automatique';

  @override
  String get toggleRegex => 'Activer ou désactiver les expressions régulières';

  @override
  String invalidRegex(String message) {
    return 'Expression incorrecte ($message)';
  }

  @override
  String get hideStack => 'Masquer la pile';

  @override
  String get stack => 'Pile d’appels';

  @override
  String get regexError => 'Expression régulière incorrecte';

  @override
  String get fixRegex =>
      'Corrigez l’expression ou désactivez le mode .* pour voir les journaux.';

  @override
  String get noLogMatches => 'Aucune entrée correspondante';

  @override
  String get adjustLogs => 'Modifiez le niveau ou la recherche.';

  @override
  String get emptyConsole => 'Console vide';

  @override
  String get consoleHelp =>
      'Les messages de debugPrint(), FlutterError.onError et les erreurs natives non gérées s’affichent ici.';

  @override
  String replayed(String method, String path) {
    return 'Requête $method $path renvoyée';
  }

  @override
  String get replayFailed => 'Échec du renvoi. Consultez la nouvelle requête.';

  @override
  String get networkCleared => 'Historique réseau effacé';

  @override
  String get curlCopied => 'Commande cURL copiée';

  @override
  String get pending => 'En attente';

  @override
  String get failed => 'Échec';

  @override
  String get filterNetwork => 'URL, méthode ou état…';

  @override
  String get requests => 'Requêtes';

  @override
  String get failures => 'Échecs';

  @override
  String get averageLatency => 'Délai moyen';

  @override
  String get backToList => 'Retour aux requêtes';

  @override
  String get overview => 'Aperçu';

  @override
  String get headers => 'En-têtes';

  @override
  String get request => 'Requête';

  @override
  String get response => 'Réponse';

  @override
  String get copyCurl => 'Copier cURL';

  @override
  String confirmReplay(String method, String path) {
    return 'Renvoyer $method $path ? Cette requête réelle peut répéter des modifications sur le serveur.';
  }

  @override
  String get sendAgain => 'Renvoyer';

  @override
  String get replaying => 'Envoi…';

  @override
  String get replay => 'Renvoyer';

  @override
  String get requestBody => 'Corps de la requête';

  @override
  String get noRequestBody => 'Aucun corps de requête';

  @override
  String get responseBody => 'Corps de la réponse';

  @override
  String get noResponseBody => 'Aucun corps de réponse';

  @override
  String get timing => 'Durée et taille';

  @override
  String get inFlight => 'En cours';

  @override
  String get started => 'Début';

  @override
  String get finishedAt => 'Fin';

  @override
  String get completed => 'Terminée';

  @override
  String get statusDetails => 'État et détails';

  @override
  String get copyUrl => 'Copier l’URL';

  @override
  String get urlCopied => 'URL copiée';

  @override
  String get state => 'État';

  @override
  String get statusCode => 'Code HTTP';

  @override
  String get host => 'Hôte';

  @override
  String get path => 'Chemin';

  @override
  String queryParameters(int count) {
    return 'Paramètres de requête ($count)';
  }

  @override
  String get noQuery => 'Aucun paramètre de requête';

  @override
  String get requestHeaders => 'En-têtes de requête';

  @override
  String get requestHeadersCopied => 'En-têtes de requête copiés';

  @override
  String headerCopied(String name) {
    return 'En-tête $name copié';
  }

  @override
  String get responseHeaders => 'En-têtes de réponse';

  @override
  String get responseHeadersCopied => 'En-têtes de réponse copiés';

  @override
  String get textFormat => 'TEXTE';

  @override
  String get copyRaw => 'Copier le brut';

  @override
  String get rawCopied => 'Données brutes copiées';

  @override
  String get searchJson => 'Rechercher une clé ou une valeur…';

  @override
  String get previousJsonMatch => 'Résultat précédent';

  @override
  String get nextJsonMatch => 'Résultat suivant';

  @override
  String get noJsonMatches => 'Aucun résultat';

  @override
  String get expandAllJson => 'Tout déplier';

  @override
  String get collapseAllJson => 'Tout replier';

  @override
  String get copyJsonKey => 'Copier la clé';

  @override
  String get copyJsonPath => 'Copier le chemin';

  @override
  String get jsonKeyCopied => 'Clé copiée';

  @override
  String get jsonPathCopied => 'Chemin copié';

  @override
  String get jsonCopyUnavailable =>
      'Impossible de copier cette valeur au format JSON. Utilisez « Copier le brut ».';

  @override
  String get noNetworkMatches => 'Aucune requête correspondante';

  @override
  String get emptyNetwork => 'Aucun trafic HTTP pour le moment';

  @override
  String get adjustNetwork => 'Modifiez le filtre d’état ou la recherche.';

  @override
  String get networkHelp =>
      'Envoyez une requête avec HttpClient ou votre client Dio connecté.';

  @override
  String get liveFps => 'FPS en direct';

  @override
  String get paused => 'En pause';

  @override
  String samples(int count) {
    return 'Échantillons : $count';
  }

  @override
  String get uiThread => 'Thread UI';

  @override
  String maxMs(String value) {
    return 'Max. $value ms';
  }

  @override
  String get rasterThread => 'Thread raster';

  @override
  String get memoryRss => 'Mémoire RSS';

  @override
  String jankCount(int count) {
    return 'Saccades : $count';
  }

  @override
  String get frameTimes => 'Durée des images';

  @override
  String get raster => 'Rastérisation';

  @override
  String get jank => 'Saccades';

  @override
  String get resume => 'Reprendre';

  @override
  String get pause => 'Pause';

  @override
  String get framesPaused => 'Enregistrement des images en pause';

  @override
  String get framesResumed => 'Enregistrement des images repris';

  @override
  String get memory => 'Mémoire';

  @override
  String sampled(String value) {
    return 'Mémoire mesurée : $value Mo';
  }

  @override
  String get reset => 'Réinitialiser';

  @override
  String get statsReset => 'Statistiques de performances réinitialisées';

  @override
  String get performanceOverlay => 'Graphiques de performances';

  @override
  String get showGraphs => 'Afficher les graphiques GPU et UI de Flutter';

  @override
  String get waitingFrames => 'En attente des durées d’image…';

  @override
  String get memoryStore => 'En mémoire';

  @override
  String get duplicateKey => 'Cette clé existe déjà. Modifiez-la directement.';

  @override
  String get emptyKey => 'La clé ne peut pas être vide.';

  @override
  String invalidValue(String type) {
    return 'Valeur de type $type incorrecte.';
  }

  @override
  String savedKey(String key) {
    return '« $key » enregistrée';
  }

  @override
  String deletedKey(String key) {
    return '« $key » supprimée';
  }

  @override
  String deleteFailed(String error) {
    return 'Échec de la suppression ($error)';
  }

  @override
  String clearedStore(String name) {
    return 'Contenu de $name effacé';
  }

  @override
  String clearFailed(String error) {
    return 'Échec de l’effacement ($error)';
  }

  @override
  String get sandbox => 'Fichiers du bac à sable';

  @override
  String get filterStorage => 'Filtrer les clés ou valeurs…';

  @override
  String get addKey => 'Ajouter une clé';

  @override
  String get refreshEntries => 'Actualiser les entrées';

  @override
  String confirmClear(String name) {
    return 'Supprimer toutes les entrées de $name ? Les entrées masquées par le filtre seront aussi supprimées.';
  }

  @override
  String get deleteAll => 'Tout supprimer';

  @override
  String get clearAll => 'Tout effacer';

  @override
  String get loadingEntries => 'Chargement…';

  @override
  String emptyStore(String name) {
    return 'Aucune clé dans $name.';
  }

  @override
  String noKeyMatches(String query) {
    return 'Aucune clé ne correspond à « $query ».';
  }

  @override
  String get addEntry => 'Ajouter une entrée';

  @override
  String editKey(String key) {
    return 'Modifier « $key »';
  }

  @override
  String get keyName => 'Nom de la clé';

  @override
  String get stringValue => 'Chaîne de caractères';

  @override
  String get integerValue => 'Entier (ex. 42)';

  @override
  String get decimalValue => 'Double (ex. 3.14)';

  @override
  String get save => 'Enregistrer';

  @override
  String get copyValue => 'Copier la valeur';

  @override
  String copiedKey(String key) {
    return '« $key » copiée';
  }

  @override
  String confirmDelete(String key, String name) {
    return 'Supprimer « $key » de $name ?';
  }

  @override
  String get delete => 'Supprimer';

  @override
  String get deleteKey => 'Supprimer la clé';

  @override
  String get noWebSandbox => 'Le bac à sable est inaccessible sur le Web.';

  @override
  String sandboxCount(int count, int limit) {
    return 'Racine du bac à sable ($count/$limit)';
  }

  @override
  String get refreshFiles => 'Actualiser les fichiers';

  @override
  String get scanning => 'Analyse du bac à sable…';

  @override
  String get emptySandbox => 'Aucun fichier trouvé.';

  @override
  String get directory => 'DOSSIER';

  @override
  String get visualSettings => 'Affichage et animations';

  @override
  String get touchIndicators => 'Indicateurs tactiles';

  @override
  String get touchHelp => 'Afficher les points de contact et leurs coordonnées';

  @override
  String get boundsHelp => 'Tracer les limites des widgets Flutter';

  @override
  String get repaint => 'Colorer les rendus';

  @override
  String get repaintHelp =>
      'Changer la couleur du contour à chaque rendu du calque';

  @override
  String get nativeOverlay => 'Graphiques natifs';

  @override
  String get overlayHelp => 'Superposer les graphiques GPU et UI';

  @override
  String get slowAnimations => 'Ralenti des animations';

  @override
  String get textScale => 'Taille du texte de l’application';

  @override
  String get hostDefault => 'Appli';

  @override
  String get hostBrightness => 'Apparence de l’application';

  @override
  String get light => 'Clair';

  @override
  String get dark => 'Sombre';

  @override
  String get dockTheme => 'Thème de Debug Dock';

  @override
  String get resetFlags => 'Réinitialiser les options';

  @override
  String get flagsReset => 'Options d’exécution réinitialisées';

  @override
  String get environments => 'Environnement';

  @override
  String get deviceMetrics => 'Appareil et écran';

  @override
  String get active => 'Actif';

  @override
  String get run => 'Exécuter';

  @override
  String get browser => 'Navigateur';

  @override
  String get os => 'Système';

  @override
  String get osVersion => 'Version du système';

  @override
  String get dartVersion => 'Version de Dart';

  @override
  String get logicalSize => 'Taille logique';

  @override
  String get physicalSize => 'Taille physique';

  @override
  String get pixelRatio => 'Ratio de pixels (DPR)';

  @override
  String get refreshRate => 'Fréquence';

  @override
  String get unknown => 'Inconnu';

  @override
  String get viewPadding => 'Marges de l’écran';

  @override
  String get viewInsets => 'Zones masquées';

  @override
  String get leftAxis => 'G';

  @override
  String get rightAxis => 'D';

  @override
  String get topAxis => 'H';

  @override
  String get bottomAxis => 'B';

  @override
  String get gridOff => 'Sans grille';

  @override
  String gridSize(int step) {
    return 'Grille ${step}px';
  }

  @override
  String snapped(String name) {
    return 'Aimanté à $name';
  }

  @override
  String get moveDown => 'Déplacer la carte en bas';

  @override
  String get moveUp => 'Déplacer la carte en haut';

  @override
  String get closeRuler => 'Fermer la règle';

  @override
  String get snap => 'Aimantation';

  @override
  String get safeArea => 'Zone sûre';

  @override
  String topPadding(String value) {
    return 'Haut $value';
  }

  @override
  String bottomPadding(String value) {
    return 'Bas $value';
  }

  @override
  String get hostNotReady => 'L’écran de l’application n’est pas encore prêt.';

  @override
  String get hostUnavailable => 'Écran de l’application inaccessible.';

  @override
  String get bufferUnavailable => 'Impossible de lire les pixels.';

  @override
  String frameCaptured(int width, int height) {
    return 'Image $width×$height capturée';
  }

  @override
  String get captureFailed =>
      'Échec de la capture. Touchez Actualiser pour réessayer.';

  @override
  String get capturing => 'Capture…';

  @override
  String get pickColor => 'Touchez ou faites glisser pour prélever';

  @override
  String luminance(int percent, String tone) {
    return 'Lum. $percent % · $tone';
  }

  @override
  String get closeLoupe => 'Fermer la pipette';

  @override
  String get copyHex => 'Copier HEX';

  @override
  String get copyColor => 'Copier Color(...)';

  @override
  String get refresh => 'Actualiser';

  @override
  String get recent => 'Couleurs récentes';

  @override
  String get refCleared => 'Référence A effacée';

  @override
  String pinnedRef(String name) {
    return '$name défini comme référence A';
  }

  @override
  String get tapWidget => 'Touchez un widget';

  @override
  String refName(String name) {
    return 'Réf. $name';
  }

  @override
  String get referenceA => 'RÉF. A';

  @override
  String get closeInspector => 'Fermer l’inspecteur de widgets';

  @override
  String get inspectHelp =>
      'Touchez l’application ou faites glisser le doigt pour inspecter les limites et espacements.';

  @override
  String get size => 'TAILLE';

  @override
  String get origin => 'ORIGINE';

  @override
  String get render => 'RENDU';

  @override
  String get clearRef => 'Effacer la réf.';

  @override
  String get pinRef => 'Fixer la réf.';

  @override
  String get copyType => 'Copier le type';

  @override
  String get chainProps => 'Hiérarchie et propriétés';

  @override
  String filterAncestors(int count) {
    return 'Filtrer les ancêtres ($count)…';
  }

  @override
  String get noAncestors => 'Aucun élément parent correspondant.';

  @override
  String get renderProps => 'Propriétés de rendu';

  @override
  String get noProps => 'Aucune propriété de diagnostic du rendu.';

  @override
  String get property => 'propriété';

  @override
  String get copySubtree => 'Copier le sous-arbre du widget';

  @override
  String get stateInspector => 'Inspecteur d’état';

  @override
  String get stateInspectorHint => 'Bloc, Cubit et Riverpod';

  @override
  String get stateSearch => 'Rechercher une instance, un événement ou un type…';

  @override
  String get stateCreated => 'Création';

  @override
  String get stateChanged => 'Modification';

  @override
  String get stateEvent => 'Événement';

  @override
  String get stateDisposed => 'Libération';

  @override
  String get stateEmpty => 'Aucun changement d’état';

  @override
  String get stateConnect =>
      'Ajoutez un observateur Bloc ou Riverpod, puis utilisez votre application.';

  @override
  String get stateNoResults => 'Aucune activité correspondante';

  @override
  String get stateTimeline => 'Retour à la chronologie';

  @override
  String get stateInstance => 'Cette instance uniquement';

  @override
  String get stateBefore => 'Avant';

  @override
  String get stateAfter => 'Après';

  @override
  String get stateDiff => 'Champs modifiés';

  @override
  String get stateChangedOnly => 'Modifications uniquement';

  @override
  String get stateNoChanges => 'Les champs enregistrés sont inchangés.';

  @override
  String get stateMetadata =>
      'Seuls les types sont enregistrés. Sélectionnez les champs avec StateCollector(snapshot: …) pour comparer les valeurs.';

  @override
  String get statePartial =>
      'Aperçu limité. Certains champs ou valeurs sont omis.';

  @override
  String get stateFailed => 'Impossible d’enregistrer les champs sélectionnés.';

  @override
  String get stateNoBefore => 'Aucun instantané précédent fiable.';

  @override
  String get stateCleared => 'Historique des états effacé';

  @override
  String get stateCopy => 'Copier l’entrée';

  @override
  String get stateCopied => 'Entrée copiée';
}
