Question 1 : Architecture MVVM

Composants MVVM et leurs responsabilités :
Model : Représente les données de l'application. Dans la calculatrice, c'est la classe Calculation qui contient les opérations et résultats. Son rôle c'est de stocker la logique métier pure, sans savoir comment elle sera affichée.

ViewModel : Fait le lien entre Model et View. Dans CalculatorViewModel, il gère la logique de calcul, l'historique, et notifie la View quand les données changent. C'est comme le "cerveau" de l'application qui traite tout.

View : C'est l'interface utilisateur (CalculatorView). Elle montre les données et envoie les actions utilisateur (comme appuyer sur un bouton) au ViewModel. Elle doit être bête, juste afficher ce qu'on lui dit.

ChangeNotifier et notifyListeners() :
ChangeNotifier c'est une classe qui permet à un objet de dire "hé, j'ai changé !". Quand on appelle notifyListeners(), tous les widgets qui écoutent ce ViewModel se mettent à jour. C'est comme crier "Nouveau message !" dans une pièce et tout le monde regarde.

Alternative à ChangeNotifier : On pourrait utiliser ValueNotifier qui est plus simple, ou Stream avec StreamBuilder, ou carrément passer à BLoC avec des StreamController. Mais bon, ChangeNotifier c'est le plus facile pour commencer.

Consumer vs Provider.of :
Consumer<CalculatorViewModel> c'est plus efficace parce qu'il reconstruit seulement la partie du widget qui en a besoin. Alors que Provider.of avec listen: true peut parfois tout reconstruire. C'est comme diffuser une annonce à tout le bâtiment vs seulement aux personnes concernées.

Mais franchement, des fois on utilise Provider.of juste parce que c'est plus court à écrire, même si c'est pas optimal.



Question 2 : Séparation des préoccupations

Immuabilité de la classe Calculation :
Le fait que Calculation soit immuable (avec final partout) c'est super pour éviter les bugs. Une fois créé, un calcul ne peut plus changer. Dans MVVM, ça assure que le Model reste stable et prévisible. Personne peut modifier un calcul existant, on doit en créer un nouveau. Ça évite les effets de bord chelous.

Variables avec underscore (_) :
Le underscore en Dart ça veut dire "privé à la librairie". Mais en pratique, tout le monde l'utilise pour dire "c'est privé à cette classe". Dans CalculatorViewModel, _display, _history etc. sont cachés de l'extérieur. C'est pour respecter l'encapsulation : on expose seulement ce qu'il faut via des getters (get display) et des méthodes.

Bon, en vrai, Dart c'est un peu relou là-dessus parce que c'est privé au fichier, pas à la classe. Mais bon, on fait avec.

Refactorisation du switch pour Open/Closed :
Actuellement, calculateResult() a un gros switch qui check _pendingOperation. Si on veut ajouter une nouvelle opération (genre racine carrée), faut modifier cette méthode. Pas super pour le principe Open/Closed qui dit "ouvert à l'extension, fermé à la modification".

Pour améliorer : on pourrait créer une map d'opérations :

dart
final Map<Operation, double Function(double, double)> _operations = {
  Operation.add: (a, b) => a + b,
  Operation.subtract: (a, b) => a - b,
  // etc.
};
Comme ça, pour ajouter une opération, on ajoute juste une entrée dans la map sans toucher à calculateResult(). Ou mieux, utiliser le pattern Strategy avec des classes pour chaque opération. Mais bon, pour une calculatrice simple, c'est un peu overkill.



Question 3 : Comparaison d'architectures

setState() vs notifyListeners() :
setState() :

Avantage : Hyper simple, direct, pas besoin de packages externes. Parfait pour les petits widgets.

Inconvénient : Ça reconstruit TOUT le widget, même ce qui n'a pas changé. Et la logique est mélangée avec l'UI. Pas terrible pour les grosses apps.

notifyListeners() avec ChangeNotifier :

Avantage : Séparation claire UI/logique. Seuls les widgets qui écoutent se reconstruisent. Plus facile à tester.

Inconvénient : Plus de code à écrire, faut comprendre Provider, et des fois on se trompe entre listen: true et listen: false.

En vrai, setState c'est comme un marteau : ça marche partout mais c'est pas précis. notifyListeners c'est comme une trousse à outils complète.

Migration vers BLoC :
Pour passer à BLoC, faudrait :

Remplacer ChangeNotifier par des StreamController

Transformer les variables en Stream ou BehaviorSubject

Utiliser BlocBuilder au lieu de Consumer

Séparer les Events et les States proprement

Gérer toute la logique dans des mapEventToState

Le ViewModel deviendrait un vrai BLoC avec des Input/Output. C'est plus lourd mais plus scalable pour des grosses apps. Et puis faut aimer les async* et yield, moi perso ça me fatigue.

Provider dans main.dart :
Dans main.dart, y a un ChangeNotifierProvider qui crée le CalculatorViewModel et le met à disposition de toute l'app. C'est comme un gros réservoir d'eau au centre du village : tout le monde peut y puiser.

Si on omet ChangeNotifierProvider :

Provider.of<CalculatorViewModel> va planter avec une erreur du style "Provider not found"

Les Consumer ne verront rien

L'app va crash ou afficher des trucs vides

Bref, c'est la catastrophe, rien ne marche plus

C'est le point d'entrée de toute l'architecture. Sans lui, MVVM devient MVM... enfin, rien qui marche.