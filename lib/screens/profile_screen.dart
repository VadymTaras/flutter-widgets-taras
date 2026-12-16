import 'package:material_ui/material_ui.dart';

import '../models/user.dart';
import '../utils/app_state.dart';
import '../utils/constants.dart';
import '../widgets/profile_widget.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  Future<void> _edit(BuildContext context, AppState state, User user) async {
    final name = TextEditingController(text: user.name);
    final email = TextEditingController(text: user.email);
    final formKey = GlobalKey<FormState>();
    final saved = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Редагувати профіль'),
        content: Form(
          key: formKey,
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            TextFormField(
              key: const ValueKey('field-name'),
              controller: name,
              decoration: const InputDecoration(labelText: 'Ім’я'),
              validator: (v) => (v == null || v.trim().isEmpty) ? 'Введіть ім’я' : null,
            ),
            TextFormField(
              key: const ValueKey('field-email'),
              controller: email,
              decoration: const InputDecoration(labelText: 'Email'),
              validator: (v) => (v == null || !v.contains('@')) ? 'Некоректний email' : null,
            ),
          ]),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Скасувати')),
          FilledButton(
            key: const ValueKey('save-profile'),
            onPressed: () {
              if (formKey.currentState!.validate()) Navigator.pop(ctx, true);
            },
            child: const Text('Зберегти'),
          ),
        ],
      ),
    );
    if (saved == true) state.updateUser(user.copyWith(name: name.text.trim(), email: email.text.trim()));
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final user = state.currentUser!;
    return Scaffold(
      appBar: AppBar(title: const Text('Профіль')),
      body: ListView(
        padding: const EdgeInsets.all(kPadding),
        children: [
          Text('Expanded', style: Theme.of(context).textTheme.titleSmall),
          const SizedBox(height: 8),
          ProfileWidget(user: user, onEditPressed: () => _edit(context, state, user)),
          const SizedBox(height: kPadding * 1.5),
          Text('Compact', style: Theme.of(context).textTheme.titleSmall),
          const SizedBox(height: 8),
          ProfileWidget(user: user, isCompact: true),
          const SizedBox(height: kPadding * 1.5),
          Text('Вузький контейнер (280 px) — перебудова в колонку', style: Theme.of(context).textTheme.titleSmall),
          const SizedBox(height: 8),
          Align(alignment: Alignment.centerLeft, child: SizedBox(width: 280, child: ProfileWidget(user: user, onEditPressed: () {}))),
        ],
      ),
    );
  }
}
