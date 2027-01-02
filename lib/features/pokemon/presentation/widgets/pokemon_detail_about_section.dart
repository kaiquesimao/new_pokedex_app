import 'dart:async' show unawaited;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pokedex_app/core/locale/app_locale.dart';
import 'package:pokedex_app/core/locale/app_locale_provider.dart';
import 'package:pokedex_app/core/locale/poke_api_localized_text.dart';
import 'package:pokedex_app/core/theme/app_colors.dart';
import 'package:pokedex_app/features/home_tutorial/domain/home_tutorial_step.dart';
import 'package:pokedex_app/features/home_tutorial/presentation/widgets/home_tutorial_target.dart';
import 'package:pokedex_app/features/pokemon/domain/entities/pokemon.dart';
import 'package:pokedex_app/features/pokemon/presentation/providers/localized_ability_provider.dart';
import 'package:pokedex_app/features/pokemon/presentation/providers/localized_category_provider.dart';
import 'package:pokedex_app/features/pokemon/presentation/providers/localized_flavor_text_provider.dart';
import 'package:pokedex_app/features/pokemon/presentation/providers/pokemon_description_tts_provider.dart';
import 'package:pokedex_app/features/pokemon/presentation/utils/pokemon_detail_formatters.dart';
import 'package:pokedex_app/l10n/generated/app_localizations.dart';
import 'package:pokedex_app/shared/widgets/detail_surface_card.dart';

class const PokemonDetailAboutSection({
  required final PokemonDetail pokemon,
  final List<dynamic> flavorTextEntries = const [],
  super.key,
}) extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final locale = ref.watch(appLocaleProvider);
    final primaryAbility = pokemon.abilities.isNotEmpty
        ? pokemon.abilities.firstWhere(
            (a) => !a.isHidden,
            orElse: () => pokemon.abilities.first,
          )
        : null;
    final l10n = AppLocalizations.of(context);
    final targetLang = locale.pokeApiCode;
    final generaEntries = pokemon.generaEntries;
    final flavorAsync = ref.watch(
      localizedFlavorTextProvider((
        flavorEntries: flavorTextEntries,
        targetLang: targetLang,
      )),
    );
    final categoryAsync = ref.watch(
      localizedCategoryProvider((
        generaEntries: generaEntries,
        targetLang: targetLang,
      )),
    );
    final abilityAsync = primaryAbility == null
        ? null
        : ref.watch(
            localizedAbilityProvider((
              slug: primaryAbility.slug,
              targetLang: targetLang,
            )),
          );
    final needsFlavorMt = _mayNeedMachineTranslation(
      flavorTextEntries,
      targetLang,
      'flavor_text',
    );
    final needsCategoryMt = _mayNeedMachineTranslation(
      generaEntries,
      targetLang,
      'genus',
    );
    final descriptionStyle = DetailSurfaceCard.bodyStyle(context);
    final description = flavorAsync.when<Widget?>(
      loading: () {
        if (needsFlavorMt) {
          return _loadingIndicator(theme, l10n.flavorTextTranslating);
        }
        final text =
            PokeApiLocalizedText.pickFlavorText(
              flavorTextEntries,
              targetLang,
            ) ??
            pokemon.flavorText ??
            '';
        if (text.isEmpty) return null;
        return _FlavorDescriptionCard(
          text: text,
          locale: locale,
          descriptionStyle: descriptionStyle,
        );
      },
      data: (resolved) {
        final text = resolved?.text ?? pokemon.flavorText ?? '';
        if (text.isEmpty) return null;
        return _FlavorDescriptionCard(
          text: text,
          locale: locale,
          descriptionStyle: descriptionStyle,
        );
      },
      error: (_, _) {
        final text = pokemon.flavorText ?? '';
        if (text.isEmpty) return null;
        return _FlavorDescriptionCard(
          text: text,
          locale: locale,
          descriptionStyle: descriptionStyle,
        );
      },
    );
    final categoryValue = categoryAsync.when(
      loading: () {
        if (needsCategoryMt) {
          return _loadingIndicator(theme, l10n.flavorTextTranslating);
        }
        return _tileText(
          _syncCategoryText(generaEntries, targetLang, pokemon.category),
          descriptionStyle,
        );
      },
      data: (resolved) => _tileText(
        resolved?.text ?? pokemon.category ?? '—',
        descriptionStyle,
      ),
      error: (_, _) => _tileText(
        _syncCategoryText(generaEntries, targetLang, pokemon.category),
        descriptionStyle,
      ),
    );
    final abilityValue = primaryAbility == null
        ? _tileText('—', descriptionStyle)
        : abilityAsync!.when(
            loading: () => _loadingIndicator(theme, l10n.flavorTextTranslating),
            data: (resolved) => _tileText(
              primaryAbility.isHidden
                  ? '${resolved.text}${l10n.abilityHiddenSuffix}'
                  : resolved.text,
              descriptionStyle,
            ),
            error: (_, _) => _tileText(
              primaryAbility.isHidden
                  ? '${_capitalize(primaryAbility.slug)}'
                        '${l10n.abilityHiddenSuffix}'
                  : _capitalize(primaryAbility.slug),
              descriptionStyle,
            ),
          );

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (description != null) ...[
            HomeTutorialTarget(
              step: HomeTutorialStepId.detailAudioAndInfo,
              child: DetailSurfaceCard(child: description),
            ),
            const SizedBox(height: 20),
          ],
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 16,
            crossAxisSpacing: 12,
            mainAxisExtent: 104,
            children: [
              _InfoTile(
                icon: Icons.monitor_weight_outlined,
                label: l10n.detailWeight,
                value: _tileText(
                  '${PokemonDetailFormatters.decimal(pokemon.weightKg, locale)} kg',
                  descriptionStyle,
                ),
              ),
              _InfoTile(
                icon: Icons.height,
                label: l10n.detailHeight,
                value: _tileText(
                  '${PokemonDetailFormatters.decimal(pokemon.heightMeters, locale)} m',
                  descriptionStyle,
                ),
              ),
              _InfoTile(
                icon: Icons.grid_view_rounded,
                label: l10n.detailCategory,
                value: categoryValue,
                wrapValue: true,
              ),
              _InfoTile(
                icon: Icons.catching_pokemon,
                label: l10n.detailAbility,
                value: abilityValue,
                wrapValue: true,
                onTap: primaryAbility == null
                    ? null
                    : () => unawaited(
                        context.push(
                          '/abilities/${Uri.encodeComponent(primaryAbility.slug.toLowerCase())}',
                        ),
                      ),
              ),
            ],
          ),
          if (pokemon.abilities.length > 1) ...[
            const SizedBox(height: 12),
            _AllAbilitiesRow(
              abilities: pokemon.abilities,
              targetLang: targetLang,
              l10n: l10n,
            ),
          ],
          const SizedBox(height: 20),
          DetailSurfaceCard(
            child: _GenderBar(
              genderRate: pokemon.genderRate,
              l10n: l10n,
              locale: locale,
            ),
          ),
        ],
      ),
    );
  }
}

class const _FlavorDescriptionCard({
  required final String text,
  required final AppLocale locale,
  required final TextStyle? descriptionStyle,
}) extends ConsumerWidget {

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final ttsState = ref.watch(pokemonDescriptionTtsProvider);
    final isSpeaking =
        ttsState.status == PokemonDescriptionTtsStatus.speaking;
    final semanticsLabel = isSpeaking
        ? l10n.pokemonDescriptionTtsStopSemantics
        : l10n.pokemonDescriptionTtsPlaySemantics;

    return Stack(
      alignment: Alignment.topRight,
      children: [
        Padding(
          padding: const EdgeInsets.only(right: 36),
          child: Text(text, style: descriptionStyle),
        ),
        Semantics(
          button: true,
          label: semanticsLabel,
          child: IconButton(
            key: const Key('pokemon_description_tts_button'),
            tooltip: semanticsLabel,
            visualDensity: VisualDensity.compact,
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
            onPressed: () {
              unawaited(
                ref.read(pokemonDescriptionTtsProvider.notifier).toggle(
                  text: text,
                  locale: locale,
                ),
              );
            },
            icon: Icon(
              isSpeaking
                  ? Icons.stop_circle_outlined
                  : Icons.volume_up_outlined,
              size: 22,
              color: isSpeaking
                  ? Theme.of(context).colorScheme.primary
                  : null,
            ),
          ),
        ),
      ],
    );
  }
}

bool _mayNeedMachineTranslation(
  List<dynamic> entries,
  String targetLang,
  String textKey,
) {
  if (targetLang == 'en' || entries.isEmpty) return false;
  if (PokeApiLocalizedText.hasEntry(entries, targetLang, textKey)) {
    return false;
  }
  return PokeApiLocalizedText.pickEnglish(entries, textKey) != null;
}

String _syncCategoryText(
  List<dynamic> generaEntries,
  String targetLang,
  String? fallback,
) {
  if (generaEntries.isEmpty) return fallback ?? '—';
  return PokeApiLocalizedText.pickOfficial(
        generaEntries,
        targetLang,
        'genus',
      ) ??
      PokeApiLocalizedText.pickEnglish(generaEntries, 'genus') ??
      fallback ??
      '—';
}

String _capitalize(String value) {
  if (value.isEmpty) return value;
  return value[0].toUpperCase() + value.substring(1);
}

Widget _tileText(String text, TextStyle? style) {
  return Text(
    text,
    style: style,
    textAlign: TextAlign.center,
  );
}

Widget _loadingIndicator(ThemeData theme, String semanticsLabel) {
  return Semantics(
    label: semanticsLabel,
    child: Center(
      child: SizedBox(
        width: 20,
        height: 20,
        child: CircularProgressIndicator(
          strokeWidth: 2,
          color: theme.colorScheme.primary.withValues(alpha: 0.7),
        ),
      ),
    ),
  );
}

class const _InfoTile({
  required final IconData icon,
  required final String label,
  required final Widget value,
  final bool wrapValue = false,
  final VoidCallback? onTap,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final titleStyle = DetailSurfaceCard.titleStyle(context);
    final bodyStyle = DetailSurfaceCard.bodyStyle(context);

    final content = wrapValue
        ? value
        : DefaultTextStyle(
            style: bodyStyle ?? Theme.of(context).textTheme.bodyLarge!,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            child: value,
          );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, size: 18, color: titleStyle?.color),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                label,
                style: titleStyle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        DetailSurfaceCard(
          padding: EdgeInsets.zero,
          child: onTap == null
              ? Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 10,
                  ),
                  child: content,
                )
              : InkWell(
                  onTap: onTap,
                  borderRadius: BorderRadius.circular(16),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 10,
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Flexible(child: content),
                        const SizedBox(width: 2),
                        Icon(
                          Icons.chevron_right_rounded,
                          size: 16,
                          color: Theme.of(context).colorScheme.primary,
                        ),
                      ],
                    ),
                  ),
                ),
        ),
      ],
    );
  }
}

class const _AllAbilitiesRow({
  required final List<PokemonAbility> abilities,
  required final String targetLang,
  required final AppLocalizations l10n,
}) extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: abilities.map((ability) {
        final abilityAsync = ref.watch(
          localizedAbilityProvider((
            slug: ability.slug,
            targetLang: targetLang,
          )),
        );
        final resolvedName = abilityAsync.when(
          data: (resolved) => resolved.text,
          loading: () => _capitalize(ability.slug.replaceAll('-', ' ')),
          error: (_, _) => _capitalize(ability.slug.replaceAll('-', ' ')),
        );
        final label = ability.isHidden
            ? '$resolvedName${l10n.abilityHiddenSuffix}'
            : resolvedName;

        return ActionChip(
          key: ValueKey('ability_chip_${ability.slug}'),
          avatar: Icon(
            ability.isHidden
                ? Icons.visibility_off_outlined
                : Icons.bolt_rounded,
            size: 16,
            color: theme.colorScheme.primary,
          ),
          label: Text(label),
          onPressed: () => unawaited(
            context.push(
              '/abilities/${Uri.encodeComponent(ability.slug.toLowerCase())}',
            ),
          ),
        );
      }).toList(),
    );
  }
}

class const _GenderBar({
  required final int genderRate,
  required final AppLocalizations l10n,
  required final AppLocale locale,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final maleColor = theme.colorScheme.primary;
    const femaleColor = AppColorsLight.genderFemale;
    final titleStyle = DetailSurfaceCard.titleStyle(context);

    if (genderRate < 0) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.detailGender, style: titleStyle),
          const SizedBox(height: 8),
          Text(
            l10n.genderNone,
            style: theme.textTheme.bodyMedium,
          ),
        ],
      );
    }

    final femalePercent = PokemonDetailFormatters.femalePercent(genderRate);
    final malePercent = PokemonDetailFormatters.malePercent(genderRate);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(l10n.detailGender, style: titleStyle),
        const SizedBox(height: 8),
        _GenderBarTrack(
          malePercent: malePercent,
          femalePercent: femalePercent,
          maleColor: maleColor,
          femaleColor: femaleColor,
        ),
        const SizedBox(height: 6),
        Row(
          children: [
            Text(
              '♂ ${PokemonDetailFormatters.decimal(malePercent, locale)}%',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: maleColor,
                fontWeight: FontWeight.w600,
              ),
            ),
            const Spacer(),
            Text(
              '♀ ${PokemonDetailFormatters.decimal(femalePercent, locale)}%',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: femaleColor,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class const _GenderBarTrack({
  required final double malePercent,
  required final double femalePercent,
  required final Color maleColor,
  required final Color femaleColor,
}) extends StatelessWidget {
  static const _height = 12.0;

  @override
  Widget build(BuildContext context) {
    final maleFraction = (malePercent / 100).clamp(0.0, 1.0);

    final BoxDecoration decoration;
    if (maleFraction <= 0) {
      decoration = BoxDecoration(
        color: femaleColor,
        borderRadius: BorderRadius.circular(999),
      );
    } else if (maleFraction >= 1) {
      decoration = BoxDecoration(
        color: maleColor,
        borderRadius: BorderRadius.circular(999),
      );
    } else {
      decoration = BoxDecoration(
        borderRadius: BorderRadius.circular(999),
        gradient: LinearGradient(
          colors: [maleColor, maleColor, femaleColor, femaleColor],
          stops: [0, maleFraction, maleFraction, 1],
        ),
      );
    }

    return Container(
      key: const Key('gender_bar_track'),
      height: _height,
      width: double.infinity,
      decoration: decoration,
    );
  }
}
