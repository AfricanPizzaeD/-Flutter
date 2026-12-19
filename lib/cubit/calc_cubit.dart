import 'dart:math';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'calc_state.dart';


class CalculatorCubit extends Cubit<CalculatorState> {
  CalculatorCubit() : super(CalculatorInitial());

  static const double gravitationalConstant = 6.67430e-11;

  // Расчёт первой космической скорости
  void calculate({
    required String mass,
    required String radius,
  }) {
    emit(CalculatorLoading());

    try {
      final double planetMass = double.parse(mass);
      final double planetRadius = double.parse(radius);

      if (planetMass <= 0 || planetRadius <= 0) {
        throw Exception('Значения должны быть больше нуля');
      }

      final double velocity = sqrt(
        (gravitationalConstant * planetMass) / planetRadius,
      );

      emit(CalculatorSuccess(velocity));
    } catch (e) {
      emit(
        CalculatorError(
          e.toString().replaceFirst('Exception: ', ''),
        ),
      );
    }
  }
  void toggleAgreement(bool value) {
  emit(CalculatorInitial(isAgreed: value));
  }


  // Сброс состояния без переключения экранов
  void reset() {
    emit(CalculatorInitial(isAgreed: false));
  }
}

