import 'package:cryptoinsightaflutter/presentation/mercato/mercato_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter/src/widgets/framework.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/asset_repository.dart';
import '../../theme/app_colors.dart';
import '../struttura_app/bottom_nav_bar.dart';
import 'explore_assets_list.dart';
import 'mercato_controller.dart';


class MercatoPage extends ConsumerWidget{
  const MercatoPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {

    final state = ref.watch(mercatoProvider);
    ref.listen(navigationIndexProvider, (previous, next) {
      if (next == 1 && previous != 1) {
        ref.invalidate(mercatoProvider);
      }
    });


    return Scaffold(
      backgroundColor: AppColors.backgroundPrimaryColor,
      //const dice a flutter: non ricostruire graficamente il componente, tanto non cambia
      // però volendo può cambiare i dati all'interno
      body: SafeArea(
        child: state.isLoading
            ? const Center(
          child: CircularProgressIndicator(color: AppColors.positiveTrend),
        )
            : SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ExploreAssetsList(listaAssetNonPosseduti: state.assetNonPosseduti, mappaPrezzoAsset: state.prezziAssets, mappaPnlPercentualiAssets: state.pnlPercentualeAssets),
            ],
          ),
        ),
      ),
    );
  }
}