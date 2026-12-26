import 'package:material_ui/material_ui.dart';

class AsyncContent<T> extends StatefulWidget {
  final Future<T> Function()load;
  final Widget Function(BuildContext context, T data) builder;
   
  const AsyncContent({
    super.key, 
    required this.load,
    required this.builder,
  });

  @override
  State<AsyncContent<T>> createState() => _AsyncContentState<T>();
}

class _AsyncContentState<T> extends State<AsyncContent<T>> {
  late Future<T> _future;

  @override
  void initState() {
    super.initState();
    _future = widget.load();
  }

  void _retry() {
    setState(() {
      _future = widget.load();
    });
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<T>(
      future: _future,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          return Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text('Could not load data. Check your connection.'),
                const SizedBox(height: 12),
                FilledButton(onPressed: _retry, child: const Text('Retry')),
              ],
            ),
          );
        }
        return widget.builder(context, snapshot.data as T);
      },
    );
  }
}