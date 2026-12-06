import 'package:flutter/material.dart';

import '../../core/theme.dart';
import '../home/home_screen.dart';
import '../settings/settings_screen.dart';
import '../widgets/illustrations.dart';

/// Coquille principale style Mon Aventure : barre de navigation persistante en bas
/// avec Accueil et Réglages (pastille active + point jaune, libellés explicites).
class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => MainShellState();
}

class MainShellState extends State<MainShell> {
  int _index = 0;

  void openSettings() => setState(() => _index = 1);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _index,
        children: [
          HomeScreen(onOpenSettings: openSettings),
          const SettingsScreen(),
        ],
      ),
      bottomNavigationBar: _ShellNavBar(
        current: _index,
        onTap: (i) => setState(() => _index = i),
      ),
    );
  }
}

class _ShellNavBar extends StatelessWidget {
  final int current;
  final void Function(int) onTap;

  const _ShellNavBar({required this.current, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final items = [
      (Art.home, 'Accueil'),
      (Art.gear, 'Réglages'),
    ];
    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        boxShadow: [
          BoxShadow(color: const Color.fromRGBO(0, 50, 100, 0.16), blurRadius: 12, offset: const Offset(0, -4)),
        ],
      ),
      padding: EdgeInsets.fromLTRB(8, 8, 8, MediaQuery.of(context).padding.bottom + 8),
      child: Row(
        children: List.generate(items.length, (i) {
          final active = i == current;
          return Expanded(
            child: GestureDetector(
              onTap: () => onTap(i),
              behavior: HitTestBehavior.opaque,
              child: Container(
                constraints: const BoxConstraints(minHeight: 56),
                padding: const EdgeInsets.symmetric(vertical: 2),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 52,
                      height: 34,
                      decoration: BoxDecoration(
                        color: active ? skyColor : Colors.transparent,
                        borderRadius: BorderRadius.circular(17),
                      ),
                      child: Center(child: ArtIcon(items[i].$1, size: 26, color: active ? primaryDark : gray)),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      items[i].$2,
                      style: TextStyle(
                        fontFamily: 'Nunito',
                        fontSize: 12.5,
                        fontWeight: active ? FontWeight.w900 : FontWeight.w600,
                        color: active ? primaryDark : gray,
                      ),
                    ),
                    if (active)
                      Container(
                        width: 6,
                        height: 6,
                        margin: const EdgeInsets.only(top: 1),
                        decoration: const BoxDecoration(color: energyYellow, shape: BoxShape.circle),
                      ),
                  ],
                ),
              ),
            ),
          );
        }),
      ),
    );
  }
}
