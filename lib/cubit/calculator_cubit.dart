import 'dart:math';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../database/database_helper.dart';
import '../models/calculation.dart';
import 'calculator_state.dart';

class CalculatorCubit extends Cubit<CalculatorState> {
  CalculatorCubit() : super(CalculatorInitial());

  static const double G = 6.67430e-11;

  final DatabaseHelper _database =
      DatabaseHelper.instance;

  // Вычисление первой космической скорости
  Future<void> calculate({
    required double mass,
    required double radius,
  }) async {
    if (mass <= 0 || radius <= 0) {
      emit(CalculatorError(
          'Масса и радиус должны быть больше нуля'));
      return;
    }

    emit(CalculatorLoading());

    try {
      final result = sqrt((G * mass) / radius);

      // Сохранение в SharedPreferences
      final prefs = await SharedPreferences.getInstance();

      await prefs.setDouble('last_mass', mass);
      await prefs.setDouble('last_radius', radius);

      // Сохранение в SQLite
      final calculation = Calculation(
        mass: mass,
        radius: radius,
        result: result,
        date: DateTime.now().toIso8601String(),
      );

      await _database.insertCalculation(calculation);

      emit(CalculatorSuccess(result));
    } catch (e) {
      emit(CalculatorError(
          'Ошибка при выполнении расчёта: $e'));
    }
  }

  Future<void> saveCalculation(Calculation calculation) async {
    await _database.insertCalculation(calculation);
  }

  // Загрузка последних введённых значений
  Future<Map<String, double>> loadLastValues() async {
    final prefs = await SharedPreferences.getInstance();

    return {
      'mass': prefs.getDouble('last_mass') ?? 0,
      'radius': prefs.getDouble('last_radius') ?? 0,
    };
  }
}