import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/plant_model.dart';
import '../services/auth_manager.dart';
import '../widgets/onboarding_guide_dialog.dart';
import 'ai_assistant_tab.dart';
import 'kebun_tab.dart';
import 'plant_form_screen.dart';
import 'profil_tab.dart';
import 'tentang_tab.dart';

class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _currentIndex = 0;
  PlantModel? _aiFocusPlant;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _maybeShowOnboarding());
  }

  Future<void> _maybeShowOnboarding() async {
    final authManager = context.read<AuthManager>();
    final seen = await authManager.hasSeenOnboarding();
    if (!seen && mounted) {
      await authManager.setOnboardingSeen();
      if (!mounted) return;
      await OnboardingGuideDialog.show(context);
    }
  }

  void _openAiForPlant(PlantModel plant) {
    setState(() {
      _aiFocusPlant = plant;
      _currentIndex = 1;
    });
  }

  Future<void> _openAddPlant() async {
    await Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const PlantFormScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      KebunTab(onAskAiForPlant: _openAiForPlant),
      AIAssistantTab(initialFocusPlant: _aiFocusPlant),
      const ProfilTab(),
      const TentangTab(),
    ];

    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: pages,
      ),
      floatingActionButton: _currentIndex == 0
          ? FloatingActionButton.extended(
              onPressed: _openAddPlant,
              backgroundColor: const Color(0xFF2F6649),
              foregroundColor: Colors.white,
              icon: const Icon(Icons.add_rounded),
              label: const Text(
                'Tambah',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
            )
          : null,
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: (index) => setState(() => _currentIndex = index),
        backgroundColor: Colors.white,
        indicatorColor: const Color(0xFFE7F0EA),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.yard_outlined),
            selectedIcon: Icon(Icons.yard_rounded, color: Color(0xFF2F6649)),
            label: 'Kebun',
          ),
          NavigationDestination(
            icon: Icon(Icons.auto_awesome_outlined),
            selectedIcon:
                Icon(Icons.auto_awesome_rounded, color: Color(0xFF2F6649)),
            label: 'Asisten AI',
          ),
          NavigationDestination(
            icon: Icon(Icons.people_outline_rounded),
            selectedIcon: Icon(Icons.people_rounded, color: Color(0xFF2F6649)),
            label: 'Profil',
          ),
          NavigationDestination(
            icon: Icon(Icons.info_outline_rounded),
            selectedIcon: Icon(Icons.info_rounded, color: Color(0xFF2F6649)),
            label: 'Tentang',
          ),
        ],
      ),
    );
  }
}
