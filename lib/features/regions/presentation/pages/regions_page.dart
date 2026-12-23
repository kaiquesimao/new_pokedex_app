import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pokedex_app/core/analytics/app_analytics.dart';
import 'package:pokedex_app/core/constants/region_card_assets.dart';
import 'package:pokedex_app/features/home_tutorial/domain/home_tutorial_step.dart';
import 'package:pokedex_app/features/home_tutorial/presentation/widgets/home_tutorial_target.dart';
import 'package:pokedex_app/shared/widgets/app_bottom_nav_bar.dart';
import 'package:pokedex_app/shared/widgets/region_generation_card.dart';
import 'package:pokedex_app/shared/widgets/safe_page_body.dart';

class const RegionsPage({super.key}) extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      body: SafePageBody(
        bottom: false,
        child: ListView.separated(
          padding: EdgeInsets.fromLTRB(
            16,
            8,
            16,
            AppBottomNavBar.overlayHeight(context),
          ),
          itemCount: RegionCardAssets.curated.length,
          separatorBuilder: (_, _) => const SizedBox(height: 12),
          itemBuilder: (context, index) {
            final cardData = RegionCardAssets.curated[index];
            final card = RegionGenerationCard(
              data: cardData,
              onTap: () {
                ref
                    .read(appAnalyticsProvider)
                    .regionOpened(regionName: cardData.displayName);
                unawaited(context.push('/regions/${cardData.apiName}'));
              },
            );
            if (index == 0) {
              return HomeTutorialTarget(
                step: HomeTutorialStepId.regions,
                child: card,
              );
            }
            return card;
          },
        ),
      ),
    );
  }
}
