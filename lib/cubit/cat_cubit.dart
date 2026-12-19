import 'dart:convert';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:http/http.dart' as http;

import '../models/cat.dart';
import 'cat_state.dart';

class CatCubit extends Cubit<CatState> {
  CatCubit() : super(CatLoading());

  Future<void> fetchCats() async {
    emit(CatLoading());

    try {
      final url = Uri.parse(
        'https://api.thecatapi.com/v1/images/search?limit=10',
      );

      final response = await http.get(
        url,
        headers: {
          'Content-Type': 'application/json',
          'x-api-key': 'live_EpENcbwYgLUSyCkKvm4cM3nWyWojJByquo4jokgQltczBYqhEeGL2h6Q9u13xpVx'
        },
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);

        final cats = data
            .map((json) => Cat.fromJson(json))
            .toList();

        emit(CatLoaded(cats));
      } else {
        emit(CatError(
          'Ошибка сервера: ${response.statusCode}',
        ));
      }
    } catch (e) {
      emit(CatError('Не удалось загрузить изображения'));
    }
  }
}

