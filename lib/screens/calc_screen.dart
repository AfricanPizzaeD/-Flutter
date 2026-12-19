import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../cubit/calc_cubit.dart';
import '../cubit/calc_state.dart';

class CalculatorPage extends StatefulWidget {
  const CalculatorPage({super.key});

  @override
  State<CalculatorPage> createState() =>
      _CalculatorPageState();
}

class _CalculatorPageState extends State<CalculatorPage> {
  final massController = TextEditingController();
  final radiusController = TextEditingController();

  @override
  void dispose() {
    massController.dispose();
    radiusController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Первая космическая скорость'),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: BlocBuilder<CalculatorCubit, CalculatorState>(
          builder: (context, state) {
            if (state is CalculatorInitial) {
              return buildCalculator(context);
            }

            if (state is CalculatorLoading) {
              return const Center(
                child: CircularProgressIndicator(),
              );
            }

            if (state is CalculatorSuccess) {
              return buildResult(context, state.velocity);
            }

            if (state is CalculatorError) {
              return buildError(context, state.message);
            }

            return const SizedBox.shrink();
          },
        ),
      ),
    );
  }

  // Основное состояние калькулятора
  Widget buildCalculator(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text(
          'Введите параметры планеты',
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.bold,
          ),
        ),

        const SizedBox(height: 25),

        TextField(
          controller: massController,
          keyboardType: const TextInputType.numberWithOptions(
            decimal: true,
          ),
          decoration: const InputDecoration(
            labelText: 'Масса планеты (кг)',
            border: OutlineInputBorder(),
          ),
        ),

        const SizedBox(height: 20),

        TextField(
          controller: radiusController,
          keyboardType: const TextInputType.numberWithOptions(
            decimal: true,
          ),
          decoration: const InputDecoration(
            labelText: 'Радиус планеты (м)',
            border: OutlineInputBorder(),
          ),
        ),

        const SizedBox(height: 30),
        BlocBuilder<CalculatorCubit, CalculatorState>(
  builder: (context, state) {
    final isAgreed = state is CalculatorInitial
        ? state.isAgreed
        : false;

    return CheckboxListTile(
      value: isAgreed,
      contentPadding: EdgeInsets.zero,
      controlAffinity: ListTileControlAffinity.leading,
      title: const Text(
        'Согласен на обработку введённых данных',
        style: TextStyle(fontSize: 14),
      ),
      onChanged: (value) {
        context.read<CalculatorCubit>().toggleAgreement(
          value ?? false,
        );
      },
    );
  },
),


        ElevatedButton(
  onPressed: context.select<CalculatorCubit, bool>(
    (cubit) {
      final state = cubit.state;

      return state is CalculatorInitial &&
          state.isAgreed;
    },
  )
      ? () {
          context.read<CalculatorCubit>().calculate(
            mass: massController.text.replaceAll(',', '.'),
            radius: radiusController.text.replaceAll(',', '.'),
          );
        }
      : null,
  child: const Text('Рассчитать'),
),

      ],
    );
  }

  // Состояние успешного расчёта
  Widget buildResult(BuildContext context, double velocity) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(
            Icons.check_circle,
            color: Colors.green,
            size: 70,
          ),

          const SizedBox(height: 20),

          const Text(
            'Результат расчёта',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 20),

          Text(
            '${velocity.toStringAsFixed(2)} м/с',
            style: const TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: Colors.blue,
            ),
          ),

          const SizedBox(height: 10),

          Text(
            '${(velocity / 1000).toStringAsFixed(3)} км/с',
            style: const TextStyle(fontSize: 20),
          ),

          const SizedBox(height: 30),

          ElevatedButton(
            onPressed: () {
              context.read<CalculatorCubit>().reset();
            },
            child: const Text('Новый расчёт'),
          ),
        ],
      ),
    );
  }

  // Состояние ошибки
  Widget buildError(BuildContext context, String message) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(
            Icons.error_outline,
            color: Colors.red,
            size: 70,
          ),

          const SizedBox(height: 20),

          Text(
            message,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 18),
          ),

          const SizedBox(height: 30),

          ElevatedButton(
            onPressed: () {
              context.read<CalculatorCubit>().reset();
            },
            child: const Text('Вернуться к расчёту'),
          ),
        ],
      ),
    );
  }
}


