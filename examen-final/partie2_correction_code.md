Identifiez 5 problèmes architecturaux ou techniques dans ce code.
1. Bug dans inputNumber()
Quand _pendingOperation.isNotEmpty, tu remplaces _display par le nombre. Mais si l'utilisateur tape "2", puis "+", puis "3", puis "4" → ça affichera "4" au lieu de "34". Le 3 est perdu.

2. Conversion double.parse() sans sécurité
Si _currentInput contient juste un point (.), double.parse('.') va CRASH. Même chose pour '' (vide). Faut un try/catch ou une validation.

3. Problème d'arrondi des doubles
result.toString() peut donner "4.300000000000001" au lieu de "4.3". Les calculatrices c'est sensible, les utilisateurs aiment les nombres propres.

4. _resetCalculator() oublie de notifier
Cette méthode est appelée dans calculateResult() (qui notifie après), mais si on l'appelle ailleurs un jour, ça va planter. Et puis _display est modifiée AVANT le reset, c'est un peu bizarre.

5. Logique de setOperation() pas claire
Pourquoi mettre _display = '0' après avoir choisi une opération ? L'utilisateur voit "0" s'afficher soudainement. C'est déroutant.


Pour chaque problème, expliquez pourquoi c'est une mauvaise pratique dans le contexte MVVM.
1. Le bug dans inputNumber()
Imagine : tu tapes 2 + 3 sur ta calculatrice. Logique, non ? Mais là, si après le "+" tu tapes "4", ça efface le 3 et garde seulement "4".

Pourquoi c'est nuls en MVVM ? Parce que le ViewModel, c'est le cerveau de l'app. Et là, le cerveau a oublié un chiffre. Si la vue (l'écran) montre "4" mais que dans sa tête le ViewModel pense à autre chose... c'est comme si ton GPS te disait "Tournez à droite" mais affichait "Tournez à gauche". Gros bordel.

2. Le double.parse() qui peut faire exploser l'app
Quand tu tapes juste un point "." et que tu fais "=", BOOM l'app crash.

Pourquoi c'est nuls en MVVM ? Parce que le ViewModel, c'est le bouclier de l'app. Son job c'est de prendre tous les coups (les erreurs utilisateur) et de les gérer proprement. Là, au premier truc bizarre, il lâche l'affaire et l'app meurt. C'est comme un videur de boîte qui s'enfuit dès qu'il voit quelqu'un de pas très beau.

3. Les nombres à virgule dégueulasses
Parfois, au lieu d'afficher "4.3", ça affiche "4.300000000000001".

Pourquoi c'est nuls en MVVM ? Parce que le ViewModel doit préparer les données propres pour la vue. C'est comme si tu recevais des invités et que tu leur servais la soupe directement dans la casserole, avec le manche de la louche qui dépasse. Non, tu sers dans des bols, proprement.

4. La méthode resetCalculator() silencieuse
_resetCalculator() change plein de trucs dans le ViewModel mais ne dit à personne qu'elle l'a fait.

Pourquoi c'est nuls en MVVM ? Parce que c'est comme changer le plan d'un bâtiment sans prévenir les ouvriers. Eux continuent à construire avec l'ancien plan, résultat : le mur est de travers. En MVVM, dès que tu changes un truc, tu dois crier "HEY, J'AI CHANGÉ UN TRUC !" (avec notifyListeners()).

5. Le zéro qui apparaît magiquement
Tu tapes "2", puis "+", et POUF l'écran montre "0".

Pourquoi c'est nuls en MVVM ? Parce que le ViewModel décide tout seul ce qui est "mieux" pour l'utilisateur, sans réfléchir. En vrai, l'utilisateur vient de taper "2", il s'attend à voir "2" avec un petit "+" quelque part, pas à voir "0" comme s'il avait tout effacé. Le ViewModel devrait exposer l'état ("j'ai 2, et j'attends un autre nombre pour faire +"), et laisser la vue décider comment montrer ça joliment.



3 import 'package:flutter/material.dart';
import '../models/calculation.dart';

class CalculatorViewModel extends ChangeNotifier {
  // État privé
  String _display = '0';
  String _currentInput = '';
  String _pendingOperation = '';
  double _storedValue = 0;
  final List<Calculation> _history = [];
  
  // Getters pour la View
  String get display => _display;
  List<Calculation> get history => List.unmodifiable(_history);
  
  // Formatter pour les nombres "propres"
  String _formatNumber(double number) {
    if (number % 1 == 0) {
      return number.toInt().toString();
    }
    // Limite à 10 décimales et enlève les zéros inutiles
    return number.toStringAsFixed(10).replaceAll(RegExp(r'0*$'), '').replaceAll(RegExp(r'\.$'), '');
  }
  
  // Parse sécurisé
  double? _safeParse(String value) {
    if (value.isEmpty || value == '.') return null;
    try {
      return double.parse(value);
    } catch (e) {
      return null;
    }
  }
  
  void inputNumber(String number) {
    // Si on vient de faire une opération ou si c'est le début
    if (_pendingOperation.isNotEmpty && _currentInput.isEmpty) {
      _display = number;
      _currentInput = number;
    } 
    // Si on est à 0, on remplace
    else if (_display == '0' || _display == 'Erreur') {
      _display = number;
      _currentInput = number;
    }
    // Sinon on ajoute
    else {
      _display += number;
      _currentInput = _display;
    }
    
    notifyListeners();
  }
  
  void inputDecimal() {
    // On n'ajoute un point que si on n'en a pas déjà
    if (!_currentInput.contains('.')) {
      if (_currentInput.isEmpty || _pendingOperation.isNotEmpty) {
        _display = '0.';
        _currentInput = '0.';
      } else {
        _display += '.';
        _currentInput = _display;
      }
      notifyListeners();
    }
  }
  
  void setOperation(String operation) {
    final parsedValue = _safeParse(_currentInput);
    
    // Si on a une valeur en cours, on la stocke
    if (parsedValue != null) {
      _storedValue = parsedValue;
    }
    
    _pendingOperation = operation;
    _currentInput = '';
    
    // On garde l'affichage actuel pour que l'utilisateur s'y retrouve
    // Mais on pourrait aussi montrer "2 +" par exemple
    // C'est à la View de décider comment afficher ça
    notifyListeners();
  }
  
  void calculateResult() {
    // Vérifications de sécurité
    if (_pendingOperation.isEmpty || _currentInput.isEmpty) return;
    
    final currentValue = _safeParse(_currentInput);
    if (currentValue == null) {
      _display = 'Erreur';
      _resetCalculator();
      notifyListeners();
      return;
    }
    
    double result;
    
    try {
      switch (_pendingOperation) {
        case '+':
          result = _storedValue + currentValue;
          break;
        case '-':
          result = _storedValue - currentValue;
          break;
        case '×':
          result = _storedValue * currentValue;
          break;
        case '÷':
          if (currentValue == 0) {
            _display = 'Erreur: Division par zéro';
            _resetCalculator();
            notifyListeners();
            return;
          }
          result = _storedValue / currentValue;
          break;
        default:
          _display = 'Erreur: Opération inconnue';
          _resetCalculator();
          notifyListeners();
          return;
      }
    } catch (e) {
      _display = 'Erreur de calcul';
      _resetCalculator();
      notifyListeners();
      return;
    }
    
    // Création de l'historique
    final calculation = Calculation(
      expression: '${_formatNumber(_storedValue)} $_pendingOperation ${_formatNumber(currentValue)}',
      result: result,
      timestamp: DateTime.now(),
    );
    
    _history.add(calculation);
    
    // Affichage du résultat formaté
    _display = _formatNumber(result);
    
    // Reset propre avec notification
    _resetCalculator();
    notifyListeners();
  }
  
  void clear() {
    _display = '0';
    _currentInput = '';
    _pendingOperation = '';
    _storedValue = 0;
    notifyListeners();
  }
  
  void deleteLast() {
    if (_display == 'Erreur' || _display.contains('Erreur')) {
      clear();
      return;
    }
    
    if (_display.length > 1) {
      _display = _display.substring(0, _display.length - 1);
      _currentInput = _display;
    } else {
      _display = '0';
      _currentInput = '';
    }
    
    notifyListeners();
  }
  
  void clearHistory() {
    _history.clear();
    notifyListeners();
  }
  
  void _resetCalculator() {
    _currentInput = _display; // On garde le résultat comme nouvelle entrée
    _pendingOperation = '';
    _storedValue = 0;
  }
  
  // Méthode utilitaire pour les tests
  String getCurrentState() {
    return 'Display: $_display, Input: $_currentInput, Op: $_pendingOperation, Stored: $_storedValue';
  }
}

4. vous trouverz le test unitaire dans partie test 
import 'package:flutter_test/flutter_test.dart';
import 'package:ton_projet/viewmodels/calculator_viewmodel.dart';

void main() {
  test('Test division par zéro - cas d\'erreur', () {
    // 1. Créer le ViewModel
    final viewModel = CalculatorViewModel();
    
    // 2. Simuler une division par zéro
    viewModel.inputNumber('1');
    viewModel.inputNumber('0'); // Maintenant on a "10"
    viewModel.setOperation('÷');
    viewModel.inputNumber('0');
    
    // 3. Lancer le calcul
    viewModel.calculateResult();
    
    // 4. Vérifier le résultat
    print('Display après division par zéro: ${viewModel.display}');
    
    // Ça devrait afficher "Erreur" ou "Erreur: Division par zéro"
    expect(viewModel.display, contains('Erreur'));
    
    // 5. Vérifier qu'on peut continuer après l'erreur
    viewModel.clear();
    viewModel.inputNumber('5');
    viewModel.setOperation('+');
    viewModel.inputNumber('3');
    viewModel.calculateResult();
    
    print('Display après calcul normal: ${viewModel.display}');
    expect(viewModel.display, '8');
  });
}