abstract class CalculatorState {}

class CalculatorInitial extends CalculatorState {
  final bool isAgreed;

  CalculatorInitial({
    this.isAgreed = false,
  });
}


class CalculatorLoading extends CalculatorState {}

class CalculatorSuccess extends CalculatorState {
  final double velocity;

  CalculatorSuccess(this.velocity);
}

class CalculatorError extends CalculatorState {
  final String message;

  CalculatorError(this.message);
}

