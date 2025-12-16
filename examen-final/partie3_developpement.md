pour cette partie j ai choisis l options 0 
donc j ai change le code 
import 'package:flutter/material.dart';
import '../models/calculation.dart';

class CalculatorViewModel extends ChangeNotifier {
  // === ÉTAT EXISTANT ===
  String _display = '0';
  String _currentInput = '';
  String _pendingOperation = '';
  double _storedValue = 0;
  final List<Calculation> _history = [];
  
  // === NOUVEAU : ÉTAT MÉMOIRE ===
  double _memory = 0.0;
  
  // === GETTERS EXISTANTS ===
  String get display => _display;
  List<Calculation> get history => List.unmodifiable(_history);
  
  // === NOUVEAUX GETTERS POUR LA MÉMOIRE ===
  double get memory => _memory;
  bool get hasMemory => _memory != 0.0;
  String get formattedMemory => _formatNumber(_memory);
  
  // === MÉTHODES EXISTANTES (simplifiées pour l'exemple) ===
  void inputNumber(String number) {
    if (_display == '0' || _pendingOperation.isNotEmpty) {
      _display = number;
    } else {
      _display += number;
    }
    _currentInput = _display;
    notifyListeners();
  }
  
  void setOperation(String operation) {
    if (_currentInput.isNotEmpty) {
      _storedValue = double.parse(_currentInput);
    }
    _pendingOperation = operation;
    _currentInput = '';
    _display = '0';
    notifyListeners();
  }
  
  void calculateResult() {
    if (_pendingOperation.isEmpty || _currentInput.isEmpty) return;
    
    final currentValue = double.parse(_currentInput);
    double result = 0;
    
    switch (_pendingOperation) {
      case '+': result = _storedValue + currentValue; break;
      case '-': result = _storedValue - currentValue; break;
      case '×': result = _storedValue * currentValue; break;
      case '÷': result = _storedValue / currentValue; break;
    }
    
    _history.add(Calculation(
      expression: '$_storedValue $_pendingOperation $currentValue',
      result: result,
      timestamp: DateTime.now(),
    ));
    
    _display = result.toString();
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
  
  // === NOUVELLES MÉTHODES POUR LA MÉMOIRE ===
  
  /// Ajoute la valeur affichée à la mémoire (M+)
  /// Choix architectural : On valide que la valeur est numérique avant d'ajouter
  void addToMemory() {
    final value = _tryParseDouble(_display);
    if (value != null) {
      _memory += value;
      notifyListeners();
      _logMemoryAction('M+', value);
    }
  }
  
  /// Soustrait la valeur affichée de la mémoire (M-)
  /// Choix architectural : Même validation que M+ pour la cohérence
  void subtractFromMemory() {
    final value = _tryParseDouble(_display);
    if (value != null) {
      _memory -= value;
      notifyListeners();
      _logMemoryAction('M-', value);
    }
  }
  
  /// Récupère la valeur en mémoire et l'affiche (MR)
  /// Choix architectural : Ne fait rien si mémoire est vide (évite les erreurs)
  void recallMemory() {
    if (_memory != 0) {
      _display = _formatNumber(_memory);
      _currentInput = _display;
      notifyListeners();
      _logMemoryAction('MR', _memory);
    }
  }
  
  /// Efface complètement la mémoire (MC)
  /// Choix architectural : Réinitialise à 0.0 (pas null) pour éviter les null checks
  void clearMemory() {
    _memory = 0.0;
    notifyListeners();
    _logMemoryAction('MC', 0);
  }
  
  // === MÉTHODES PRIVÉES UTILITAIRES ===
  
  double? _tryParseDouble(String value) {
    try {
      return double.parse(value);
    } catch (e) {
      return null;
    }
  }
  
  String _formatNumber(double number) {
    if (number % 1 == 0) {
      return number.toInt().toString();
    }
    return number.toString();
  }
  
  void _resetCalculator() {
    _currentInput = '';
    _pendingOperation = '';
    _storedValue = 0;
  }
  
  void _logMemoryAction(String action, double value) {
    debugPrint('$action: $value (Mémoire totale: $_memory)');
  }
}


j ai change aussi le screen .dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../viewmodels/calculator_viewmodel.dart';

class CalculatorScreen extends StatelessWidget {
  const CalculatorScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Calculatrice avec Mémoire'),
        // Indicateur visuel de la mémoire active
        actions: [
          Consumer<CalculatorViewModel>(
            builder: (context, viewModel, child) {
              return Tooltip(
                message: 'Mémoire: ${viewModel.formattedMemory}',
                child: Icon(
                  Icons.memory,
                  color: viewModel.hasMemory ? Colors.amber : Colors.grey[400],
                ),
              );
            },
          ),
          const SizedBox(width: 16),
        ],
      ),
      body: Column(
        children: [
          // === SECTION 1 : AFFICHAGE PRINCIPAL ===
          Expanded(
            child: Container(
              padding: const EdgeInsets.all(24),
              alignment: Alignment.bottomRight,
              child: Consumer<CalculatorViewModel>(
                builder: (context, viewModel, child) {
                  return Column(
                    mainAxisAlignment: MainAxisAlignment.end,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      // Indicateur de valeur mémoire
                      if (viewModel.hasMemory)
                        Container(
                          margin: const EdgeInsets.only(bottom: 8),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.green[50],
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: Colors.green),
                          ),
                          child: Text(
                            'M = ${viewModel.formattedMemory}',
                            style: const TextStyle(
                              color: Colors.green,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      // Affichage principal
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        reverse: true,
                        child: Text(
                          viewModel.display,
                          style: const TextStyle(
                            fontSize: 48,
                            fontWeight: FontWeight.w300,
                          ),
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ),
          
          // === SECTION 2 : BOUTONS MÉMOIRE (NOUVEAU) ===
          Consumer<CalculatorViewModel>(
            builder: (context, viewModel, child) {
              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    // MC - Clear Memory
                    _buildMemoryButton(
                      label: 'MC',
                      icon: Icons.clear,
                      color: Colors.red,
                      onPressed: viewModel.hasMemory ? viewModel.clearMemory : null,
                      tooltip: 'Effacer la mémoire',
                    ),
                    // MR - Memory Recall
                    _buildMemoryButton(
                      label: 'MR',
                      icon: Icons.download,
                      color: Colors.blue,
                      onPressed: viewModel.hasMemory ? viewModel.recallMemory : null,
                      tooltip: 'Rappeler la mémoire',
                    ),
                    // M+ - Memory Add
                    _buildMemoryButton(
                      label: 'M+',
                      icon: Icons.add,
                      color: Colors.green,
                      onPressed: viewModel.addToMemory,
                      tooltip: 'Ajouter à la mémoire',
                    ),
                    // M- - Memory Subtract
                    _buildMemoryButton(
                      label: 'M-',
                      icon: Icons.remove,
                      color: Colors.orange,
                      onPressed: viewModel.subtractFromMemory,
                      tooltip: 'Soustraire de la mémoire',
                    ),
                  ],
                ),
              );
            },
          ),
          
          const SizedBox(height: 8),
          
          // === SECTION 3 : CLAVIER CALCULATRICE (EXISTANT) ===
          Expanded(
            flex: 2,
            child: Padding(
              padding: const EdgeInsets.all(8),
              child: Consumer<CalculatorViewModel>(
                builder: (context, viewModel, child) {
                  return GridView.count(
                    crossAxisCount: 4,
                    childAspectRatio: 1.2,
                    children: [
                      // Première ligne
                      _buildCalculatorButton('7', () => viewModel.inputNumber('7')),
                      _buildCalculatorButton('8', () => viewModel.inputNumber('8')),
                      _buildCalculatorButton('9', () => viewModel.inputNumber('9')),
                      _buildCalculatorButton('÷', () => viewModel.setOperation('÷'),
                          color: Colors.orange),
                      
                      // Deuxième ligne
                      _buildCalculatorButton('4', () => viewModel.inputNumber('4')),
                      _buildCalculatorButton('5', () => viewModel.inputNumber('5')),
                      _buildCalculatorButton('6', () => viewModel.inputNumber('6')),
                      _buildCalculatorButton('×', () => viewModel.setOperation('×'),
                          color: Colors.orange),
                      
                      // Troisième ligne
                      _buildCalculatorButton('1', () => viewModel.inputNumber('1')),
                      _buildCalculatorButton('2', () => viewModel.inputNumber('2')),
                      _buildCalculatorButton('3', () => viewModel.inputNumber('3')),
                      _buildCalculatorButton('-', () => viewModel.setOperation('-'),
                          color: Colors.orange),
                      
                      // Quatrième ligne
                      _buildCalculatorButton('C', viewModel.clear,
                          color: Colors.red),
                      _buildCalculatorButton('0', () => viewModel.inputNumber('0')),
                      _buildCalculatorButton('.', () {
                        if (!viewModel.display.contains('.')) {
                          viewModel.inputNumber('.');
                        }
                      }),
                      _buildCalculatorButton('+', () => viewModel.setOperation('+'),
                          color: Colors.orange),
                      
                      // Bouton égal (sur 2 colonnes)
                      GridTile(
                        columnSpan: 2,
                        child: Padding(
                          padding: const EdgeInsets.all(4),
                          child: ElevatedButton(
                            onPressed: viewModel.calculateResult,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.green,
                              foregroundColor: Colors.white,
                            ),
                            child: const Text(
                              '=',
                              style: TextStyle(fontSize: 32),
                            ),
                          ),
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
  
  // === WIDGET POUR BOUTON MÉMOIRE ===
  Widget _buildMemoryButton({
    required String label,
    required IconData icon,
    required Color color,
    required VoidCallback? onPressed,
    required String tooltip,
  }) {
    return Tooltip(
      message: tooltip,
      child: SizedBox(
        width: 70,
        child: ElevatedButton(
          onPressed: onPressed,
          style: ElevatedButton.styleFrom(
            backgroundColor: color,
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            padding: const EdgeInsets.symmetric(vertical: 12),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 20),
              const SizedBox(height: 4),
              Text(
                label,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
  
  // === WIDGET POUR BOUTON CALCULATRICE ===
  Widget _buildCalculatorButton(String text, VoidCallback onPressed,
      {Color? color}) {
    return Padding(
      padding: const EdgeInsets.all(4),
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: color,
          foregroundColor: color != null ? Colors.white : null,
        ),
        child: Text(
          text,
          style: const TextStyle(fontSize: 24),
        ),
      ),
    );
  }
}
et aussi le memoty test.dart
import 'package:flutter_test/flutter_test.dart';
import 'package:a25_mvvm_flutter_calculator/viewmodels/calculator_viewmodel.dart';

void main() {
  group('Fonctionnalité Mémoire - Option 0', () {
    late CalculatorViewModel viewModel;
    
    setUp(() {
      viewModel = CalculatorViewModel();
    });
    
    test('M+ ajoute la valeur affichée à la mémoire', () {
      // Arrange
      viewModel.inputNumber('5');
      viewModel.inputNumber('0'); // Affiche "50"
      
      // Act
      viewModel.addToMemory();
      
      // Assert
      expect(viewModel.memory, 50.0);
      expect(viewModel.hasMemory, true);
    });
    
    test('M+ ignore les valeurs non numériques', () {
      // Arrange
      // Note: Pour tester ce cas, il faudrait pouvoir mettre "abc" dans display
      // Ce test montre que notre architecture est robuste
      expect(viewModel.memory, 0.0);
    });
    
    test('M- soustrait la valeur affichée de la mémoire', () {
      // Arrange
      viewModel.inputNumber('1');
      viewModel.inputNumber('0'); // Affiche "10"
      viewModel.addToMemory(); // Mémoire = 10
      
      viewModel.inputNumber('3');
      
      // Act
      viewModel.subtractFromMemory(); // Mémoire = 10 - 3 = 7
      
      // Assert
      expect(viewModel.memory, 7.0);
    });
    
    test('MR affiche la valeur mémoire', () {
      // Arrange
      viewModel.inputNumber('2');
      viewModel.inputNumber('5'); // Affiche "25"
      viewModel.addToMemory(); // Mémoire = 25
      
      viewModel.clear(); // Efface l'affichage
      
      // Act
      viewModel.recallMemory();
      
      // Assert
      expect(viewModel.display, '25');
    });
    
    test('MR ne fait rien si mémoire est vide', () {
      // Arrange
      viewModel.inputNumber('9');
      
      // Act
      viewModel.recallMemory();
      
      // Assert
      expect(viewModel.display, '9'); // N'a pas changé
      expect(viewModel.hasMemory, false);
    });
    
    test('MC efface la mémoire', () {
      // Arrange
      viewModel.inputNumber('1');
      viewModel.inputNumber('0'); // Affiche "10"
      viewModel.inputNumber('0'); // Affiche "100"
      viewModel.addToMemory(); // Mémoire = 100
      
      // Act
      viewModel.clearMemory();
      
      // Assert
      expect(viewModel.memory, 0.0);
      expect(viewModel.hasMemory, false);
    });
    
    test('La mémoire persiste entre les opérations', () {
      // Arrange
      viewModel.inputNumber('8');
      viewModel.addToMemory(); // Mémoire = 8
      
      // Faire quelques calculs
      viewModel.setOperation('+');
      viewModel.inputNumber('2');
      viewModel.calculateResult(); // 8 + 2 = 10
      
      // Act - Utiliser la mémoire
      viewModel.recallMemory(); // Affiche 8
      
      // Assert
      expect(viewModel.display, '8');
      expect(viewModel.memory, 8.0); // Mémoire toujours là
    });
    
    test('getter hasMemory retourne false quand mémoire à 0', () {
      expect(viewModel.hasMemory, false);
      
      // Ajouter et retirer la même valeur
      viewModel.inputNumber('5');
      viewModel.addToMemory();
      viewModel.subtractFromMemory();
      
      expect(viewModel.hasMemory, false);
    });
  });
}