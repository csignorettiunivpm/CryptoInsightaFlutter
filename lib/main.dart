import 'package:cryptoinsightaflutter/presentation/mercato/mercato_page.dart';
import 'package:cryptoinsightaflutter/presentation/portafoglio/portafoglio_page.dart';
import 'package:cryptoinsightaflutter/presentation/struttura_app/bottom_nav_bar.dart';
import 'package:cryptoinsightaflutter/presentation/struttura_app/top_nav_bar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

void main() {
  runApp(
    // ProviderScope è obbligatorio: crea il contenitore invisibile
    // in cui Riverpod memorizza lo stato di tutti i provider dell'app
      const ProviderScope(
        child: MyApp(),
      ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false, // Rimuove il banner di debug
      home: MainScreen(), // Carica lo Scaffold dentro l'albero di MaterialApp
    );
  }

}

final List<Widget> schermate = [
  const Portafogliopage(),
  const MercatoPage(),
];

class MainScreen extends ConsumerWidget{
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    //quando cambia mi ricrea tutto
    final selectedIndex = ref.watch(navigationIndexProvider);


    return Scaffold(
      extendBody: true,
      appBar: const PreferredSize(
        preferredSize: Size.fromHeight(kToolbarHeight),
        child: TopNavBar(),
      ),

      //indexStack non distrugge le pagine quando cambio scheda, le tiene invisibili in memoria
      body: IndexedStack(
        index: selectedIndex,
        children: schermate,
      ),

      bottomNavigationBar: ClipRRect(

        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(16.0),
          topRight: Radius.circular(16.0),
        ),
        child: BottomNavBar(),
      ),
    );
  }
}