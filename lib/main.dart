import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Гравитационная постоянная, м³/(кг·с²)
const double kGravitationalConstant = 6.67430e-11;

void main() => runApp(const MyApp());



/// Базовый sealed-класс состояний — гарантирует исчерпывающий switch.
sealed class CosmicVelocityState {
  const CosmicVelocityState();
}

/// Состояние экрана ввода: содержит ошибки валидации и «черновые» значения.
class CosmicVelocityInput extends CosmicVelocityState {
  final String? massError;
  final String? radiusError;
  final String? consentError;

  /// Значения, которыми нужно предзаполнить поля при (пере)создании формы
  /// (например, после возврата с экрана результата).
  final String initialMassText;
  final String initialRadiusText;
  final bool initialConsent;

  const CosmicVelocityInput({
    this.massError,
    this.radiusError,
    this.consentError,
    this.initialMassText = '',
    this.initialRadiusText = '',
    this.initialConsent = false,
  });

  bool get hasErrors =>
      massError != null || radiusError != null || consentError != null;
}

/// Состояние экрана результата — хранит исходные данные и вычисленную скорость.
class CosmicVelocityResult extends CosmicVelocityState {
  /// Масса небесного тела, кг
  final double mass;

  /// Радиус небесного тела, м
  final double radius;

  /// Первая космическая скорость, м/с
  final double velocity;

  /// Исходные тексты полей (для возврата к форме без потери ввода).
  final String massText;
  final String radiusText;
  final bool consent;

  const CosmicVelocityResult({
    required this.mass,
    required this.radius,
    required this.velocity,
    required this.massText,
    required this.radiusText,
    required this.consent,
  });
}

// =============================================================================
// КУБИТ — вся логика: валидация, расчёт, смена «экранов» через состояния
// =============================================================================

class CosmicVelocityCubit extends Cubit<CosmicVelocityState> {
  CosmicVelocityCubit() : super(const CosmicVelocityInput());

  /// Валидирует входные данные и либо эмитит Input с ошибками,
  /// либо Result с вычисленной первой космической скоростью.
  void calculate({
    required String massText,
    required String radiusText,
    required bool consent,
  }) {
    final mass = _parsePositive(massText);
    final radius = _parsePositive(radiusText);

    final massError = mass == null
        ? (massText.trim().isEmpty
            ? 'Введите массу'
            : 'Введите корректное положительное число')
        : null;
    final radiusError = radius == null
        ? (radiusText.trim().isEmpty
            ? 'Введите радиус'
            : 'Введите корректное положительное число')
        : null;
    final consentError =
        consent ? null : 'Необходимо согласие на обработку данных';

    if (massError != null || radiusError != null || consentError != null) {
      emit(CosmicVelocityInput(
        massError: massError,
        radiusError: radiusError,
        consentError: consentError,
        initialMassText: massText,
        initialRadiusText: radiusText,
        initialConsent: consent,
      ));
      return;
    }

    // v = sqrt(G * M / R)
    final velocity = sqrt(kGravitationalConstant * mass! / radius!);

    emit(CosmicVelocityResult(
      mass: mass,
      radius: radius,
      velocity: velocity,
      massText: massText,
      radiusText: radiusText,
      consent: consent,
    ));
  }

  /// Возврат с экрана результата к форме с сохранением введённых значений.
  void backToInput() {
    final s = state;
    if (s is CosmicVelocityResult) {
      emit(CosmicVelocityInput(
        initialMassText: s.massText,
        initialRadiusText: s.radiusText,
        initialConsent: s.consent,
      ));
    }
  }

  double? _parsePositive(String text) {
    final t = text.trim().replaceAll(',', '.');
    if (t.isEmpty) return null;
    final v = double.tryParse(t);
    if (v == null || !v.isFinite || v <= 0) return null;
    return v;
  }
}


class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Калькулятор первой космической скорости',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorSchemeSeed: Colors.indigo, 
        useMaterial3: true),
      home: BlocProvider(
        create: (_) => CosmicVelocityCubit(),
        child: const CosmicVelocityPage(),
      ),
    );
  }
}

/// Один Scaffold. «Экран» выбирается по типу состояния — без Navigator.
class CosmicVelocityPage extends StatelessWidget {
  const CosmicVelocityPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Калькулятор первой космической скорости')),
      body: SafeArea(
        child: BlocBuilder<CosmicVelocityCubit, CosmicVelocityState>(
          builder: (context, state) => switch (state) {
            CosmicVelocityInput() => _InputView(state: state),
            CosmicVelocityResult() => _ResultView(state: state),
          },
        ),
      ),
    );
  }
}


// Форма ввода
class _InputView extends StatefulWidget {
  final CosmicVelocityInput state;

  const _InputView({super.key, required this.state});

  @override
  State<_InputView> createState() => _InputViewState();
}

class _InputViewState extends State<_InputView> {
  late final TextEditingController _massController;
  late final TextEditingController _radiusController;
  late bool _consent;

  @override
  void initState() {
    super.initState();
    _massController = TextEditingController(text: widget.state.initialMassText);
    _radiusController =
        TextEditingController(text: widget.state.initialRadiusText);
    _consent = widget.state.initialConsent;
  }

  @override
  void dispose() {
    _massController.dispose();
    _radiusController.dispose();
    super.dispose();
  }

  void _onCalculatePressed() {
    context.read<CosmicVelocityCubit>().calculate(
          massText: _massController.text,
          radiusText: _radiusController.text,
          consent: _consent,
        );
  }

  @override
  Widget build(BuildContext context) {
    final error = Theme.of(context).colorScheme.error;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextFormField(
            controller: _massController,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            textInputAction: TextInputAction.next,
            decoration: InputDecoration(
              labelText: 'Масса небесного тела',
              suffixText: 'кг',
              helperText: 'Например: 5.972e24 (Земля)',
              border: const OutlineInputBorder(),
              prefixIcon: const Icon(Icons.public),
              errorText: widget.state.massError,
            ),
          ),
          const SizedBox(height: 16),

          TextFormField(
            controller: _radiusController,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            textInputAction: TextInputAction.done,
            decoration: InputDecoration(
              labelText: 'Радиус небесного тела',
              suffixText: 'м',
              helperText: 'Например: 6.371e6 (Земля)',
              border: const OutlineInputBorder(),
              prefixIcon: const Icon(Icons.circle_outlined),
              errorText: widget.state.radiusError,
            ),
          ),
          const SizedBox(height: 16),

          CheckboxListTile(
            value: _consent,
            onChanged: (v) => setState(() => _consent = v ?? false),
            title: const Text('Согласен на обработку данных'),
            controlAffinity: ListTileControlAffinity.leading,
            contentPadding: EdgeInsets.zero,
            activeColor: Theme.of(context).colorScheme.primary,
          ),
          if (widget.state.consentError != null)
            Padding(
              padding: const EdgeInsets.only(left: 4, bottom: 8),
              child: Text(
                widget.state.consentError!,
                style: TextStyle(color: error, fontSize: 12),
              ),
            ),

          const SizedBox(height: 24),

          FilledButton.icon(
            onPressed: _onCalculatePressed,
            icon: const Icon(Icons.calculate),
            label: const Padding(
              padding: EdgeInsets.symmetric(vertical: 12),
              child: Text('Рассчитать'),
            ),
          ),
        ],
      ),
    );
  }
}


// Виджет с результатами

class _ResultView extends StatelessWidget {
  final CosmicVelocityResult state;

  const _ResultView({super.key, required this.state});

  @override
  Widget build(BuildContext context) {
    final v = state.velocity;
    final vKm = v / 1000;

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Исходные данные',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 8),
                  Text('Масса:  ${state.mass.toStringAsExponential(4)} кг'),
                  Text('Радиус: ${state.radius.toStringAsExponential(4)} м'),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          Card(
            color: Theme.of(context).colorScheme.primaryContainer,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Первая космическая скорость',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '${v.toStringAsFixed(2)} м/с',
                    style: Theme.of(context)
                        .textTheme
                        .headlineMedium
                        ?.copyWith(fontWeight: FontWeight.bold),
                  ),
                  Text(
                    '= ${vKm.toStringAsFixed(2)} км/с',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ],
              ),
            ),
          ),

          const Spacer(),

          OutlinedButton.icon(
            onPressed: () =>
                context.read<CosmicVelocityCubit>().backToInput(),
            icon: const Icon(Icons.arrow_back),
            label: const Padding(
              padding: EdgeInsets.symmetric(vertical: 12),
              child: Text('Назад'),
            ),
          ),
        ],
      ),
    );
  }
}