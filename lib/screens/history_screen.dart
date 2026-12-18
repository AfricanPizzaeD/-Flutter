import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../cubit/history_cubit.dart';
import '../cubit/history_state.dart';

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('История расчётов'),
      ),

      body: BlocBuilder<HistoryCubit, HistoryState>(
        builder: (context, state) {

          if (state is HistoryLoading) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          if (state is HistoryError) {
            return Center(
              child: Text(state.message),
            );
          }

          if (state is HistoryLoaded) {
            if (state.calculations.isEmpty) {
              return const Center(
                child: Text(
                  'История расчётов пуста',
                  style: TextStyle(fontSize: 18),
                ),
              );
            }

            return ListView.builder(
              padding: const EdgeInsets.all(12),

              itemCount: state.calculations.length,

              itemBuilder: (context, index) {
                final calculation =
                    state.calculations[index];

                final date =
                    DateTime.parse(calculation.date)
                        .toLocal();

                return Card(
                  elevation: 3,
                  margin: const EdgeInsets.only(bottom: 12),

                  child: Padding(
                    padding: const EdgeInsets.all(16),

                    child: Column(
                      crossAxisAlignment:
                          CrossAxisAlignment.start,

                      children: [
                        Text(
                          'Расчёт №${calculation.id}',
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 18,
                          ),
                        ),

                        const Divider(),

                        Text(
                          'Масса: ${calculation.mass} кг',
                        ),

                        const SizedBox(height: 5),

                        Text(
                          'Радиус: ${calculation.radius} м',
                        ),

                        const SizedBox(height: 10),

                        Text(
                          'Результат: '
                          '${calculation.result.toStringAsFixed(2)} м/с',
                          style: const TextStyle(
                            color: Colors.green,
                            fontWeight: FontWeight.bold,
                          ),
                        ),

                        const SizedBox(height: 10),

                        Text(
                          'Дата: '
                          '${date.day.toString().padLeft(2, '0')}.'
                          '${date.month.toString().padLeft(2, '0')}.'
                          '${date.year} '
                          '${date.hour.toString().padLeft(2, '0')}:'
                          '${date.minute.toString().padLeft(2, '0')}',
                          style: const TextStyle(
                            color: Colors.grey,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            );
          }

          return const Center(
            child: Text('Нет данных'),
          );
        },
      ),
    );
  }
}