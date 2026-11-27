import 'dart:math';
import 'package:flutter/material.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Первая космическая скорость',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
        useMaterial3: true,
      ),
      home: const InputScreen(),
    );
  }
}

/// Первый экран: ввод данных и валидация
class InputScreen extends StatefulWidget {
  const InputScreen({super.key});

  @override
  State<InputScreen> createState() => _InputScreenState();
}

class _InputScreenState extends State<InputScreen> {
  final _formKey = GlobalKey<FormState>();

  
  final _massController = TextEditingController();
  final _radiusController = TextEditingController();

  // чек-бокс
  bool _isAgreed = false;
  bool _showCheckboxError = false;

  @override
  void dispose() {
    _massController.dispose();
    _radiusController.dispose();
    super.dispose();
  }

  // Валидатор числовых полей
  String? _validatePositiveNumber(String? value, String fieldName) {
    if (value == null || value.trim().isEmpty) {
      return 'Введите $fieldName';
    }
    final normalized = value.trim().replaceAll(',', '.');
    final number = double.tryParse(normalized);

    if (number == null) {
      return 'Некорректный формат числа';
    }
    if (number <= 0 || number.isNaN || number.isInfinite) {
      return 'Значение должно быть больше нуля';
    }
    return null;
  }

  // Обработка нажатия на кнопку расчёта
  void _onCalculatePressed() {
  
    final isFormValid = _formKey.currentState?.validate() ?? false;

    
    setState(() {
      _showCheckboxError = !_isAgreed;
    });

    
    if (isFormValid && _isAgreed) {
      final mass = double.parse(_massController.text.trim().replaceAll(',', '.'));
      final radius = double.parse(_radiusController.text.trim().replaceAll(',', '.'));

      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => ResultScreen(
            mass: mass,
            radius: radius,
          ),
        ),
      );
    }
  }


  void _fillEarthData() {
    setState(() {
      _massController.text = '5.972e24';
      _radiusController.text = '6371000';
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Параметры небесного тела'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'Введите характеристики небесного тела для расчёта первой космической скорости:',
                style: TextStyle(fontSize: 16),
              ),
              const SizedBox(height: 20),

              // Поле ввода массы
              TextFormField(
                controller: _massController,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: const InputDecoration(
                  labelText: 'Масса небесного тела (кг)',
                  hintText: 'Например: 5.972e24',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.scale),
                ),
                validator: (value) => _validatePositiveNumber(value, 'массу'),
              ),
              const SizedBox(height: 16),

              // Поле ввода радиуса
              TextFormField(
                controller: _radiusController,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: const InputDecoration(
                  labelText: 'Радиус небесного тела (м)',
                  hintText: 'Например: 6371000',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.public),
                ),
                validator: (value) => _validatePositiveNumber(value, 'радиус'),
              ),
              const SizedBox(height: 8),

              Align(
                alignment: Alignment.centerRight,
                child: TextButton.icon(
                  onPressed: _fillEarthData,
                  icon: const Icon(Icons.auto_fix_high, size: 18),
                  label: const Text('Подставить параметры Земли'),
                ),
              ),
              const SizedBox(height: 12),

              // Чек-бокс согласия на обработку данных
              Container(
                decoration: BoxDecoration(
                  border: Border.all(
                    color: _showCheckboxError ? Colors.red : Colors.grey.shade400,
                    width: _showCheckboxError ? 1.5 : 1.0,
                  ),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: CheckboxListTile(
                  value: _isAgreed,
                  onChanged: (bool? value) {
                    setState(() {
                      _isAgreed = value ?? false;
                      if (_isAgreed) {
                        _showCheckboxError = false;
                      }
                    });
                  },
                  title: const Text(
                    'Я согласен на обработку введённых данных',
                    style: TextStyle(fontSize: 14),
                  ),
                  controlAffinity: ListTileControlAffinity.leading,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 8),
                ),
              ),

              if (_showCheckboxError)
                const Padding(
                  padding: EdgeInsets.only(top: 6.0, left: 12.0),
                  child: Text(
                    'Необходимо дать согласие на обработку данных',
                    style: TextStyle(color: Colors.red, fontSize: 12),
                  ),
                ),

              const SizedBox(height: 28),

              // Кнопка перехода и расчёта
              FilledButton(
                onPressed: _onCalculatePressed,
                style: FilledButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                child: const Text(
                  'Рассчитать скорость',
                  style: TextStyle(fontSize: 16),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// Второй экран: расчёт и отображение результатов
class ResultScreen extends StatelessWidget {
  final double mass;
  final double radius;

  // Гравитационная постоянная G (м³·кг⁻¹·с⁻²)
  static const double gravitationalConstant = 6.67430e-11;

  const ResultScreen({
    super.key,
    required this.mass,
    required this.radius,
  });

  // Расчёт первой космической скорости в м/с
  double _calculateFirstCosmicVelocity() {
    return sqrt((gravitationalConstant * mass) / radius);
  }

  @override
  Widget build(BuildContext context) {
    final velocityMetersPerSec = _calculateFirstCosmicVelocity();
    final velocityKmPerSec = velocityMetersPerSec / 1000;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Результат расчёта'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Card(
              elevation: 2,
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Переданные параметры:',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const Divider(),
                    const SizedBox(height: 8),
                    Text('Масса (M): ${mass.toStringAsExponential(3)} кг'),
                    const SizedBox(height: 6),
                    Text('Радиус (R): ${radius.toStringAsExponential(3)} м'),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            Card(
              color: Theme.of(context).colorScheme.primaryContainer,
              elevation: 3,
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  children: [
                    const Text(
                      'Первая космическая скорость:',
                      style: TextStyle(fontSize: 16),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      '${velocityKmPerSec.toStringAsFixed(2)} км/с',
                      style: TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.bold,
                        color: Theme.of(context).colorScheme.onPrimaryContainer,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '(${velocityMetersPerSec.toStringAsFixed(1)} м/с)',
                      style: TextStyle(
                        fontSize: 16,
                        color: Theme.of(context).colorScheme.onPrimaryContainer,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const Spacer(),
            OutlinedButton.icon(
              onPressed: () => Navigator.pop(context),
              icon: const Icon(Icons.arrow_back),
              label: const Text('Вернуться к вводу данных'),
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

