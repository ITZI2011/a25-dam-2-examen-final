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
        centerTitle: true,
        actions: [
          Consumer<CalculatorViewModel>(
            builder: (context, viewModel, child) {
              return Padding(
                padding: const EdgeInsets.only(right: 16),
                child: Tooltip(
                  message: 'Mémoire: ${viewModel.memory}',
                  child: Badge(
                    isLabelVisible: viewModel.hasMemory,
                    backgroundColor: Colors.amber,
                    child: const Icon(Icons.memory),
                  ),
                ),
              );
            },
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            // === AFFICHAGE ===
            Expanded(
              flex: 1,
              child: Container(
                padding: const EdgeInsets.all(20),
                alignment: Alignment.bottomRight,
                child: Consumer<CalculatorViewModel>(
                  builder: (context, viewModel, child) {
                    return Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        // Indicateur mémoire
                        if (viewModel.hasMemory)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 8),
                            child: Text(
                              'M = ${viewModel.memory}',
                              style: const TextStyle(
                                color: Colors.green,
                                fontSize: 16,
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
            
            // === BOUTONS MÉMOIRE (plus compacts) ===
            Consumer<CalculatorViewModel>(
              builder: (context, viewModel, child) {
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _buildMemoryButton(
                        context: context,
                        label: 'MC',
                        icon: Icons.clear,
                        color: Colors.red,
                        enabled: viewModel.hasMemory,
                        onPressed: viewModel.clearMemory,
                      ),
                      _buildMemoryButton(
                        context: context,
                        label: 'MR',
                        icon: Icons.download,
                        color: Colors.blue,
                        enabled: viewModel.hasMemory,
                        onPressed: viewModel.recallMemory,
                      ),
                      _buildMemoryButton(
                        context: context,
                        label: 'M+',
                        icon: Icons.add,
                        color: Colors.green,
                        enabled: true,
                        onPressed: viewModel.addToMemory,
                      ),
                      _buildMemoryButton(
                        context: context,
                        label: 'M-',
                        icon: Icons.remove,
                        color: Colors.orange,
                        enabled: true,
                        onPressed: viewModel.subtractFromMemory,
                      ),
                    ],
                  ),
                );
              },
            ),
            
            const Divider(height: 1),
            
            // === CLAVIER CALCULATRICE ===
            Expanded(
              flex: 2,
              child: Padding(
                padding: const EdgeInsets.all(8),
                child: Consumer<CalculatorViewModel>(
                  builder: (context, viewModel, child) {
                    return GridView.count(
                      crossAxisCount: 4,
                      mainAxisSpacing: 8,
                      crossAxisSpacing: 8,
                      childAspectRatio: 1.2,
                      children: [
                        // Première ligne
                        _buildCalcButton('7', () => viewModel.inputNumber('7')),
                        _buildCalcButton('8', () => viewModel.inputNumber('8')),
                        _buildCalcButton('9', () => viewModel.inputNumber('9')),
                        _buildCalcButton('÷', () => viewModel.setOperation('÷'),
                            color: Colors.orange),
                        
                        // Deuxième ligne
                        _buildCalcButton('4', () => viewModel.inputNumber('4')),
                        _buildCalcButton('5', () => viewModel.inputNumber('5')),
                        _buildCalcButton('6', () => viewModel.inputNumber('6')),
                        _buildCalcButton('×', () => viewModel.setOperation('×'),
                            color: Colors.orange),
                        
                        // Troisième ligne
                        _buildCalcButton('1', () => viewModel.inputNumber('1')),
                        _buildCalcButton('2', () => viewModel.inputNumber('2')),
                        _buildCalcButton('3', () => viewModel.inputNumber('3')),
                        _buildCalcButton('-', () => viewModel.setOperation('-'),
                            color: Colors.orange),
                        
                        // Quatrième ligne
                        _buildCalcButton('C', viewModel.clear, color: Colors.red),
                        _buildCalcButton('0', () => viewModel.inputNumber('0')),
                        _buildCalcButton('.', () {
                          if (!viewModel.display.contains('.')) {
                            viewModel.inputNumber('.');
                          }
                        }),
                        _buildCalcButton('+', () => viewModel.setOperation('+'),
                            color: Colors.orange),
                        
                        // Bouton égal (sur 2 colonnes)
                        GestureDetector(
                          onTap: viewModel.calculateResult,
                          child: Container(
                            decoration: BoxDecoration(
                              color: Colors.green,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: const Center(
                              child: Text(
                                '=',
                                style: TextStyle(
                                  fontSize: 32,
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ),
                        ),
                        
                        // Placeholder vide pour compléter la grille
                        Container(),
                      ],
                    );
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
  
  // === BOUTON MÉMOIRE COMPACT ===
  Widget _buildMemoryButton({
    required BuildContext context,
    required String label,
    required IconData icon,
    required Color color,
    required bool enabled,
    required VoidCallback onPressed,
  }) {
    return SizedBox(
      width: MediaQuery.of(context).size.width / 5.5, // Plus petit
      child: Tooltip(
        message: label,
        child: ElevatedButton(
          onPressed: enabled ? onPressed : null,
          style: ElevatedButton.styleFrom(
            backgroundColor: color,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 8),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 18),
              const SizedBox(height: 2),
              Text(
                label,
                style: const TextStyle(fontSize: 12),
              ),
            ],
          ),
        ),
      ),
    );
  }
  
  // === BOUTON CALCULATRICE ===
  Widget _buildCalcButton(String text, VoidCallback onPressed, {Color? color}) {
    return ElevatedButton(
      onPressed: onPressed,
      style: ElevatedButton.styleFrom(
        backgroundColor: color ?? Colors.grey[200],
        foregroundColor: color != null ? Colors.white : Colors.black,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
        ),
        padding: const EdgeInsets.all(16),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 24,
          fontWeight: color != null ? FontWeight.bold : FontWeight.normal,
        ),
      ),
    );
  }
}