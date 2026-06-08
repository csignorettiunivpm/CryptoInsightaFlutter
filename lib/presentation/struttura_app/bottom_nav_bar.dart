import 'package:cryptoinsightaflutter/presentation/mercato/mercato_controller.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';

import '../../theme/app_colors.dart';
import '../portafoglio/portafoglio_controller.dart';

final navigationIndexProvider = StateProvider<int>((ref) => 0);

//il consumerWidget è uno StatelessWidget ma ch emi sperve per comunicare con l'architettura Riverpod
// che mi permette di fare WidgetRef ref
class BottomNavBar extends ConsumerWidget {
  const BottomNavBar({
    super.key,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Ritorniamo direttamente il widget BottomNavigationBar come radice
    final selectedIndex = ref.watch(navigationIndexProvider);
    return BottomNavigationBar(
      currentIndex: selectedIndex,
      onTap: (index) {
        //ref.read(...).state = index, sta facendo una backpropagation diretta verso il padre globale di stato
        //read (Prendi e vai): Prende il valore corrente e basta, senza agganciare la pagina al provider
        ref.read(navigationIndexProvider.notifier).state = index;
      },
      backgroundColor: AppColors.backgroundMenuColor,
      selectedItemColor: AppColors.activeColor,
      unselectedItemColor: AppColors.textUnselected,
      type: BottomNavigationBarType.fixed,
      selectedLabelStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500),
      unselectedLabelStyle: const TextStyle(fontSize: 12),

      items: const [
        BottomNavigationBarItem(
          icon: Icon(Icons.account_balance_wallet),
          label: 'Portafoglio',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.trending_up),
          label: 'Mercato',
        ),
      ],
    );
  }
}