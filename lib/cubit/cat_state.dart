import 'package:equatable/equatable.dart';
import '../models/cat.dart';

abstract class CatState extends Equatable {
  const CatState();

  @override
  List<Object?> get props => [];
}

// Состояние загрузки
class CatLoading extends CatState {}

// Успешная загрузка
class CatLoaded extends CatState {
  final List<Cat> cats;

  const CatLoaded(this.cats);

  @override
  List<Object?> get props => [cats];
}

// Ошибка
class CatError extends CatState {
  final String message;

  const CatError(this.message);

  @override
  List<Object?> get props => [message];
}
