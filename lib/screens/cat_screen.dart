import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../cubit/cat_cubit.dart';
import '../cubit/cat_state.dart';

class CatScreen extends StatelessWidget {
  const CatScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Галерея котиков'),
        centerTitle: true,
      ),
      body: BlocProvider(
        create: (_) => CatCubit()..fetchCats(),
        child: const CatView(),
      ),
    );
  }
}

class CatView extends StatelessWidget {
  const CatView({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<CatCubit, CatState>(
      builder: (context, state) {
        // 1. Загрузка
        if (state is CatLoading) {
          return const Center(
            child: CircularProgressIndicator(),
          );
        }

        // 2. Успешная загрузка
        if (state is CatLoaded) {
          if (state.cats.isEmpty) {
            return const Center(
              child: Text('Изображения не найдены'),
            );
          }

          return GridView.builder(
            padding: const EdgeInsets.all(12),
            gridDelegate:
                const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 1,
            ),
            itemCount: state.cats.length,
            itemBuilder: (context, index) {
              final cat = state.cats[index];

              return ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.network(
                  cat.imageUrl,
                  fit: BoxFit.cover,
                  errorBuilder: (_, _, _) {
                    return const Center(
                      child: Icon(Icons.broken_image),
                    );
                  },
                ),
              );
            },
          );
        }

        // 3. Ошибка
        if (state is CatError) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(
                  Icons.error_outline,
                  size: 48,
                  color: Colors.red,
                ),
                const SizedBox(height: 12),
                Text(state.message),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () {
                    context.read<CatCubit>().fetchCats();
                  },
                  child: const Text('Повторить'),
                ),
              ],
            ),
          );
        }

        return const SizedBox.shrink();
      },
    );
  }
}

