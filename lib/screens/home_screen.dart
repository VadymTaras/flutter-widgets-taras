import 'package:material_ui/material_ui.dart';

import '../utils/app_state.dart';
import '../utils/constants.dart';
import '../widgets/profile_widget.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final user = state.currentUser;
    return Scaffold(
      appBar: AppBar(title: const Text('Flutter widgets')),
      body: ListView(
        padding: const EdgeInsets.all(kPadding),
        children: [
          if (user != null) ProfileWidget(user: user, isCompact: true),
          const SizedBox(height: kPadding),
          _NavTile(icon: Icons.person_outline, title: 'Профіль', subtitle: 'Compact і expanded режими, редагування', route: '/profile'),
          _NavTile(
            icon: Icons.storefront_outlined,
            title: 'Товари',
            subtitle: 'Картки зі свайпом, zoom, shimmer; у кошику: ${state.cartItemsCount}',
            route: '/products',
          ),
          const _NavTile(icon: Icons.widgets_outlined, title: 'Showcase', subtitle: 'Усі віджети з інтерактивними параметрами', route: '/showcase'),
          Padding(
            padding: const EdgeInsets.only(top: kPadding),
            child: Text('Обране: ${state.favoriteProducts.length} · Кошик: ${state.cartItemsCount}', style: Theme.of(context).textTheme.bodySmall),
          ),
        ],
      ),
    );
  }
}

class _NavTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final String route;
  const _NavTile({required this.icon, required this.title, required this.subtitle, required this.route});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Card(
        child: ListTile(
          key: ValueKey('nav-$route'),
          leading: Icon(icon),
          title: Text(title),
          subtitle: Text(subtitle),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => Navigator.pushNamed(context, route),
        ),
      ),
    );
  }
}
