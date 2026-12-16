import 'package:material_ui/material_ui.dart';

import '../utils/constants.dart';
import '../widgets/animated_counter.dart';
import '../widgets/custom_button.dart';
import '../widgets/profile_widget.dart';

/// Каталог усіх власних віджетів з інтерактивними параметрами.
class ShowcaseScreen extends StatefulWidget {
  const ShowcaseScreen({super.key});

  @override
  State<ShowcaseScreen> createState() => _ShowcaseScreenState();
}

class _ShowcaseScreenState extends State<ShowcaseScreen> {
  CustomButtonStyle _style = CustomButtonStyle.primary;
  bool _loading = false;
  bool _withIcon = true;
  bool _compact = false;
  double _max = 10;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(title: const Text('Showcase')),
      body: ListView(
        padding: const EdgeInsets.all(kPadding),
        children: [
          Text('CustomButton', style: t.titleMedium),
          const SizedBox(height: 8),
          Wrap(spacing: 8, runSpacing: 8, children: [
            for (final s in CustomButtonStyle.values)
              CustomButton(text: s.name, style: s, onPressed: () {}),
          ]),
          const SizedBox(height: 12),
          SegmentedButton<CustomButtonStyle>(
            key: const ValueKey('style-selector'),
            segments: [for (final s in CustomButtonStyle.values) ButtonSegment(value: s, label: Text(s.name))],
            selected: {_style},
            onSelectionChanged: (v) => setState(() => _style = v.first),
          ),
          SwitchListTile(title: const Text('Іконка'), value: _withIcon, onChanged: (v) => setState(() => _withIcon = v), contentPadding: EdgeInsets.zero),
          SwitchListTile(title: const Text('isLoading'), value: _loading, onChanged: (v) => setState(() => _loading = v), contentPadding: EdgeInsets.zero),
          Center(
            child: CustomButton(
              text: 'Зберегти',
              style: _style,
              isLoading: _loading,
              icon: _withIcon ? const Icon(Icons.save_outlined, size: 18) : null,
              onPressed: () {},
            ),
          ),
          const Divider(height: 32),
          Text('AnimatedCounter', style: t.titleMedium),
          Slider(value: _max, min: 3, max: 30, divisions: 27, label: '${_max.round()}', onChanged: (v) => setState(() => _max = v)),
          Center(child: AnimatedCounter(key: ValueKey(_max.round()), initialValue: 2, maxValue: _max.round())),
          const Divider(height: 32),
          Text('ProfileWidget', style: t.titleMedium),
          SwitchListTile(title: const Text('isCompact'), value: _compact, onChanged: (v) => setState(() => _compact = v), contentPadding: EdgeInsets.zero),
          ProfileWidget(user: demoUser, isCompact: _compact, onEditPressed: () {}),
        ],
      ),
    );
  }
}
