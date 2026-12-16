import 'package:material_ui/material_ui.dart';

import 'screens/home_screen.dart';
import 'screens/products_screen.dart';
import 'screens/profile_screen.dart';
import 'screens/showcase_screen.dart';
import 'utils/app_state.dart';
import 'utils/constants.dart';
import 'utils/themes.dart';

void main() => runApp(const FlutterWidgetsApp());

class FlutterWidgetsApp extends StatefulWidget {
  /// Для тестів можна підставити готовий стан і швидше завантаження списку.
  final AppState? state;
  final Duration loadingDelay;
  const FlutterWidgetsApp({super.key, this.state, this.loadingDelay = const Duration(milliseconds: 1200)});

  @override
  State<FlutterWidgetsApp> createState() => _FlutterWidgetsAppState();
}

class _FlutterWidgetsAppState extends State<FlutterWidgetsApp> {
  late final AppState _state = widget.state ?? AppState(user: demoUser);

  @override
  void dispose() {
    if (widget.state == null) _state.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AppScope(
      state: _state,
      child: MaterialApp(
        title: 'Flutter widgets',
        debugShowCheckedModeBanner: false,
        theme: buildTheme(Brightness.light),
        darkTheme: buildTheme(Brightness.dark),
        initialRoute: '/',
        routes: {
          '/': (_) => const HomeScreen(),
          '/profile': (_) => const ProfileScreen(),
          '/products': (_) => ProductsScreen(loadingDelay: widget.loadingDelay),
          '/showcase': (_) => const ShowcaseScreen(),
        },
      ),
    );
  }
}
