import 'package:material_ui/material_ui.dart';

import '../services/meal_service.dart';
import '../screens/recipe_screen.dart';

class RandomButton extends StatelessWidget {
  final MealService service;
  const RandomButton(this.service, {super.key});

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(right: 12),
    child: IconButton.filled(
      style: IconButton.styleFrom(
        backgroundColor: const Color(0xffc34a24),
        foregroundColor: Colors.white,
      ),
      tooltip: 'Случаен рецепт',
      icon: const Icon(Icons.shuffle_rounded),
      onPressed: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => RecipeScreen(service: service)),
      ),
    ),
  );
}

class SearchField extends StatefulWidget {
  final String hint;
  final ValueChanged<String> onChanged;
  const SearchField(this.hint, this.onChanged, {super.key});
  @override
  State<SearchField> createState() => _SearchFieldState();
}

class _SearchFieldState extends State<SearchField>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;
  final controller = TextEditingController();
  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
      child: TextField(
        controller: controller,
        onChanged: widget.onChanged,
        textInputAction: TextInputAction.search,
        decoration: InputDecoration(
          filled: true,
          fillColor: const Color(0xffeceee7),
          border: OutlineInputBorder(
            borderSide: BorderSide.none,
            borderRadius: BorderRadius.circular(16),
          ),
          prefixIcon: const Icon(Icons.search_rounded),
          hintText: widget.hint,
          suffixIcon: ValueListenableBuilder(
            valueListenable: controller,
            builder: (_, value, child) => value.text.isEmpty
                ? const SizedBox.shrink()
                : IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () {
                      controller.clear();
                      widget.onChanged('');
                    },
                  ),
          ),
        ),
      ),
    );
  }
}

class FoodImage extends StatelessWidget {
  final String url;
  final BoxFit fit;
  const FoodImage(this.url, {super.key, this.fit = BoxFit.cover});
  @override
  Widget build(BuildContext context) => Image.network(
    url,
    fit: fit,
    errorBuilder: (_, error, stack) =>
        const Center(child: Icon(Icons.restaurant_rounded)),
  );
}

class ResultView<T> extends StatelessWidget {
  final Future<T> future;
  final VoidCallback retry;
  final Widget Function(T) content;
  const ResultView(this.future, this.retry, this.content, {super.key});

  @override
  Widget build(BuildContext context) => FutureBuilder<T>(
    future: future,
    builder: (_, snapshot) {
      if (snapshot.connectionState != ConnectionState.done) {
        return const Center(child: CircularProgressIndicator());
      }
      if (snapshot.hasError) {
        return Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('Неуспешно вчитување.'),
              TextButton(
                onPressed: retry,
                child: const Text('Обиди се повторно'),
              ),
            ],
          ),
        );
      }
      return content(snapshot.requireData);
    },
  );
}
