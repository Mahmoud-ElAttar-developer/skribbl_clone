import 'package:material_ui/material_ui.dart';
import 'package:skribbl_clone/home.dart';

void main() {
  runApp(const MainApp());
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      title: 'Skribbl Clone',
      debugShowCheckedModeBanner: false,
      home: HomeScreen(),
    );
  }
}
