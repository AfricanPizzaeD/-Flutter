import 'package:flutter_bloc/flutter_bloc.dart';

import '../database/database_helper.dart';
import 'history_state.dart';

class HistoryCubit extends Cubit<HistoryState> {
  HistoryCubit() : super(HistoryInitial());

  final DatabaseHelper _database =
      DatabaseHelper.instance;

  Future<void> loadHistory() async {
    emit(HistoryLoading());

    try {
      final calculations =
          await _database.getCalculations();

      emit(HistoryLoaded(calculations));
    } catch (e) {
      emit(HistoryError(
          'Не удалось загрузить историю: $e'));
    }
  }
}