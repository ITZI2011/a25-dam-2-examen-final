import 'package:flutter_test/flutter_test.dart';
import 'package:a25_mvvm_flutter_calculator/viewmodels/calculator_viewmodel.dart';

void main() {
  group('Tests de calculateResult() - Cas d\'erreur', () {
    late CalculatorViewModel viewModel;

    setUp(() {
      viewModel = CalculatorViewModel();
    });

    test('Division par zéro doit afficher une erreur', () {
      // Arrange : Préparer une division par zéro
      viewModel.inputNumber('5');
      viewModel.setOperation('÷');
      viewModel.inputNumber('0');
      
      // Act : Exécuter le calcul
      viewModel.calculateResult();
      
      // Assert : Vérifier que l'erreur est gérée
      expect(viewModel.display, contains('Erreur'));
      
      // Vérifier que l'historique n'a pas été ajouté
      expect(viewModel.history.length, 0);
    });
    
    test('Calcul normal fonctionne', () {
      // Arrange
      viewModel.inputNumber('1');
      viewModel.inputNumber('0'); // "10"
      viewModel.setOperation('+');
      viewModel.inputNumber('5');
      
      // Act
      viewModel.calculateResult();
      
      // Assert
      expect(viewModel.display, '15');
      expect(viewModel.history.length, 1);
    });
  });
}