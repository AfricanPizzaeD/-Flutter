class Calculation {
  final int? id;
  final double mass;
  final double radius;
  final double result;
  final String date;

  Calculation({
    this.id,
    required this.mass,
    required this.radius,
    required this.result,
    required this.date,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'mass': mass,
      'radius': radius,
      'result': result,
      'date': date,
    };
  }

  factory Calculation.fromMap(Map<String, dynamic> map) {
    return Calculation(
      id: map['id'] as int?,
      mass: (map['mass'] as num).toDouble(),
      radius: (map['radius'] as num).toDouble(),
      result: (map['result'] as num).toDouble(),
      date: map['date'] as String,
    );
  }
}