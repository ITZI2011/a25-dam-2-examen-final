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