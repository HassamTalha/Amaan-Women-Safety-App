import 'package:material_ui/material_ui.dart';

import '../app.dart';
import '../theme.dart';
import '../widgets/sos_flow.dart';
import 'contacts_screen.dart';
import 'home_screen.dart';

/// Home and contacts, with the SOS button always in reach between them.
class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _page = 0;

  void _show(int page) => setState(() => _page = page);

  @override
  Widget build(BuildContext context) {
    final active = AppScope.of(context).sosActive;
    return PopScope(
      canPop: _page == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _show(0);
      },
      child: Scaffold(
        body: SafeArea(
          bottom: false,
          child: IndexedStack(
            index: _page,
            children: [
              HomeScreen(onOpenContacts: () => _show(1)),
              const ContactsScreen(),
            ],
          ),
        ),
        floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
        floatingActionButton: SizedBox.square(
          dimension: 76,
          child: FloatingActionButton(
            backgroundColor: active ? AmaanColors.alarm : AmaanColors.coral,
            foregroundColor: Colors.white,
            shape: const CircleBorder(),
            tooltip: active ? 'I am safe' : 'Send SOS',
            onPressed: () => active ? endSosFlow(context) : sosFlow(context),
            child: active
                ? const Text(
                    'I am\nsafe',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontWeight: FontWeight.w700, height: 1.15),
                  )
                : Image.asset('assets/alert.png', height: 42),
          ),
        ),
        bottomNavigationBar: BottomAppBar(
          color: Colors.white,
          surfaceTintColor: Colors.transparent,
          shape: const CircularNotchedRectangle(),
          notchMargin: 10,
          height: 68,
          padding: EdgeInsets.zero,
          child: Row(
            children: [
              _Tab(
                image: 'assets/home.png',
                label: 'Home',
                selected: _page == 0,
                onTap: () => _show(0),
              ),
              const SizedBox(width: 96),
              _Tab(
                image: 'assets/phone_red.png',
                label: 'Contacts',
                selected: _page == 1,
                onTap: () => _show(1),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Tab extends StatelessWidget {
  const _Tab({
    required this.image,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String image;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Semantics(
        selected: selected,
        button: true,
        child: InkWell(
          onTap: onTap,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Image.asset(image, height: 26, excludeFromSemantics: true),
              const SizedBox(height: 2),
              Text(
                label,
                // The bar has a fixed height, so its labels only grow a little.
                textScaler: MediaQuery.textScalerOf(context)
                    .clamp(maxScaleFactor: 1.3),
                style: TextStyle(
                  fontSize: 12,
                  color: selected ? AmaanColors.alarm : AmaanColors.quiet,
                  fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
