import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../cubit/calculator_cubit.dart';
import '../cubit/calculator_state.dart';
import 'history_screen.dart';
import '../cubit/history_cubit.dart';

class CalculatorScreen extends StatefulWidget {
  const CalculatorScreen({super.key});

  @override
  State<CalculatorScreen> createState() =>
      _CalculatorScreenState();
}

class _CalculatorScreenState
    extends State<CalculatorScreen> {

  final TextEditingController massController =
      TextEditingController();

  final TextEditingController radiusController =
      TextEditingController();

  @override
  void initState() {
    super.initState();
    loadValues();
  }

  // Восстановление последних значений
  Future<void> loadValues() async {
    final values = await context
        .read<CalculatorCubit>()
        .loadLastValues();

    if (!mounted) return;

    massController.text = values['mass'].toString();
    radiusController.text = values['radius'].toString();
  }

  @override
  void dispose() {
    massController.dispose();
    radiusController.dispose();
    super.dispose();
  }

  void calculate() {
    final mass = double.tryParse(massController.text);
    final radius = double.tryParse(radiusController.text);

    if (mass == null || radius == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Введите корректные числовые значения'),
        ),
      );
      return;
    }

    context.read<CalculatorCubit>().calculate(
      mass: mass,
      radius: radius,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Первая космическая скорость'),

        leading: IconButton(
          icon: const Icon(Icons.history),
          tooltip: 'История расчётов',

          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => BlocProvider(
                  create: (_) => HistoryCubit()..loadHistory(),
                  child: const HistoryScreen(),
                ),
              ),
            );
          },
        ),
      ),

      body: Padding(
        padding: const EdgeInsets.all(20),

        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,

            children: [

              const SizedBox(height: 20),

              const Text(
                'Калькулятор первой космической скорости',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 30),

              TextField(
                controller: massController,
                keyboardType:
                    const TextInputType.numberWithOptions(
                      decimal: true,
                      signed: false,
                    ),
                decoration: const InputDecoration(
                  labelText: 'Масса планеты (кг)',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.scale),
                ),
              ),

              const SizedBox(height: 20),

              TextField(
                controller: radiusController,
                keyboardType:
                    const TextInputType.numberWithOptions(
                      decimal: true,
                      signed: false,
                    ),
                decoration: const InputDecoration(
                  labelText: 'Радиус планеты (м)',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.circle_outlined),
                ),
              ),

              const SizedBox(height: 25),

              ElevatedButton(
                onPressed: calculate,
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.all(16),
                ),
                child: const Text(
                  'Рассчитать',
                  style: TextStyle(fontSize: 18),
                ),
              ),

              const SizedBox(height: 25),

              BlocConsumer<CalculatorCubit, CalculatorState>(
                listener: (context, state) {
                  if (state is CalculatorError) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(state.message),
                      ),
                    );
                  }
                },

                builder: (context, state) {
                  if (state is CalculatorLoading) {
                    return const Center(
                      child: CircularProgressIndicator(),
                    );
                  }

                  if (state is CalculatorSuccess) {
                    return Card(
                      elevation: 4,
                      child: Padding(
                        padding: const EdgeInsets.all(20),

                        child: Column(
                          children: [
                            const Text(
                              'Результат расчёта:',
                              style: TextStyle(fontSize: 18),
                            ),

                            const SizedBox(height: 15),

                            Text(
                              '${state.result.toStringAsFixed(2)} м/с',
                              style: const TextStyle(
                                fontSize: 25,
                                fontWeight: FontWeight.bold,
                                color: Colors.green,
                              ),
                            ),

                            const SizedBox(height: 10),

                            Text(
                              '${(state.result / 1000).toStringAsFixed(2)} км/с',
                            ),
                          ],
                        ),
                      ),
                    );
                  }

                  return const SizedBox.shrink();
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}