import 'package:flutter/material.dart';

const _items = [
  (Icons.grid_view_rounded, 'Dashboard'),
  (Icons.inventory_2_outlined, 'Products'),
  (Icons.receipt_long_outlined, 'Orders'),
  (Icons.people_alt_outlined, 'Customers'),
  (Icons.menu_rounded, 'More'),
];

class AppSidebar extends StatelessWidget {
  const AppSidebar({required this.selectedIndex, required this.onSelected, super.key});
  final int selectedIndex;
  final ValueChanged<int> onSelected;
  @override
  Widget build(BuildContext context) => Container(
    width: 224,
    color: Colors.white,
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Padding(padding: const EdgeInsets.fromLTRB(22, 24, 16, 30), child: Row(children: [
        Container(width: 40, height: 40, decoration: BoxDecoration(color: const Color(0xFF18866B), borderRadius: BorderRadius.circular(12)), child: const Icon(Icons.remove_red_eye_outlined, color: Colors.white)),
        const SizedBox(width: 10), const Text('opticart', style: TextStyle(fontSize: 21, fontWeight: FontWeight.w800)),
      ])),
      const Padding(padding: EdgeInsets.fromLTRB(22, 0, 10, 12), child: Text('STORE MENU', style: TextStyle(fontSize: 10, color: Color(0xFF9AA49E), letterSpacing: 1, fontWeight: FontWeight.w700))),
      for (var i = 0; i < _items.length; i++) _SidebarItem(icon: _items[i].$1, label: _items[i].$2, selected: selectedIndex == i, onTap: () => onSelected(i)),
      const Spacer(),
      const Divider(indent: 18, endIndent: 18),
      ListTile(leading: const Icon(Icons.settings_outlined), title: const Text('Settings'), onTap: () => onSelected(4)),
      const SizedBox(height: 12),
    ]),
  );
}

class _SidebarItem extends StatelessWidget {
  const _SidebarItem({required this.icon, required this.label, required this.selected, required this.onTap});
  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 3),
    child: ListTile(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(11)),
      selected: selected,
      selectedTileColor: const Color(0xFFEAF5EF),
      leading: Icon(icon, color: selected ? const Color(0xFF18866B) : const Color(0xFF7A867F)),
      title: Text(label, style: TextStyle(fontSize: 13, color: selected ? const Color(0xFF176F59) : const Color(0xFF65736C), fontWeight: selected ? FontWeight.w700 : FontWeight.w500)),
      onTap: onTap,
    ),
  );
}

class AppBottomNavigation extends StatelessWidget {
  const AppBottomNavigation({required this.selectedIndex, required this.onSelected, super.key});
  final int selectedIndex;
  final ValueChanged<int> onSelected;
  @override
  Widget build(BuildContext context) => NavigationBar(
    selectedIndex: selectedIndex,
    onDestinationSelected: onSelected,
    destinations: [for (final item in _items) NavigationDestination(icon: Icon(item.$1), label: item.$2)],
  );
}
