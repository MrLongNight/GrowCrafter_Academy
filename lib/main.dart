import 'package:material_ui/material_ui.dart';

void main() {
  runApp(const MyApp());
}

/// Root application widget.
class MyApp extends StatelessWidget {
  /// Creates the root application widget.
  // ignore: unnecessary_type_name_in_constructor
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'GrowCrafter Academy',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFFF28C28)),
      ),
      home: const Scaffold(body: Center(child: Text('GrowCrafter Academy'))),
    );
  }
}
