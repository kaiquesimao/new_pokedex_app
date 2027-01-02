import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pokedex_app/core/locale/game_text_resolver_provider.dart';
import 'package:pokedex_app/core/theme/skeleton_shimmer_colors.dart';
import 'package:pokedex_app/features/reference_dex/presentation/providers/reference_dex_providers.dart';
import 'package:pokedex_app/l10n/generated/app_localizations.dart';
import 'package:shimmer/shimmer.dart';

/// Sleek rounded shimmer placeholder for inline localized reference labels.
///
/// Renders a static subtle rounded box when animations are disabled via
/// [MediaQuery.disableAnimationsOf] so reduced-motion users and widget tests
/// behave cleanly.
class const LocalizedTextShimmerBar({
  final double width = 120,
  final double height = 16,
  final double borderRadius = 6,
  final String? semanticsLabel,
  super.key,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final base = SkeletonShimmerColors.base(context);
    final highlight = SkeletonShimmerColors.highlight(context);
    final box = Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: base,
        borderRadius: BorderRadius.circular(borderRadius),
      ),
    );
    final placeholder = MediaQuery.disableAnimationsOf(context)
        ? box
        : Shimmer.fromColors(
            baseColor: base,
            highlightColor: highlight,
            child: box,
          );
    final aligned = Align(
      alignment: Alignment.centerLeft,
      widthFactor: 1,
      child: placeholder,
    );
    if (semanticsLabel == null || semanticsLabel!.isEmpty) {
      return aligned;
    }
    return Semantics(
      label: semanticsLabel,
      child: ExcludeSemantics(child: aligned),
    );
  }
}

/// Renders a reference-dex label (move, item, or ability) in [targetLang]
/// without flashing the raw English fallback while machine translation loads.
///
/// Checks [cachedTranslations] and the synchronous L1 RAM cache on frame 0; if
/// neither contains a hit, shows [LocalizedTextShimmerBar] until
/// [referenceLocalizedLabelProvider] resolves.
class const LocalizedReferenceText({
  required final String fallbackName,
  required final String targetLang,
  final Map<String, String> cachedTranslations = const {},
  final TextStyle? style,
  final int maxLines = 1,
  final TextOverflow overflow = TextOverflow.ellipsis,
  final double shimmerWidth = 120,
  final double shimmerHeight = 16,
  super.key,
}) extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final trimmed = fallbackName.trim();
    if (targetLang == 'en' || trimmed.isEmpty) {
      return Text(
        fallbackName,
        style: style,
        maxLines: maxLines,
        overflow: overflow,
      );
    }

    final mapHit =
        cachedTranslations[fallbackName] ?? cachedTranslations[trimmed];
    if (mapHit != null && mapHit.trim().isNotEmpty) {
      return Text(
        mapHit.trim(),
        style: style,
        maxLines: maxLines,
        overflow: overflow,
      );
    }

    final mtHit = ref
        .read(machineTranslationBackendProvider)
        .getCachedSync(
          text: trimmed,
          fromLang: 'en',
          toLang: targetLang,
        );
    if (mtHit != null && mtHit.trim().isNotEmpty) {
      return Text(
        mtHit.trim(),
        style: style,
        maxLines: maxLines,
        overflow: overflow,
      );
    }

    final labelAsync = ref.watch(
      referenceLocalizedLabelProvider((
        fallbackName: fallbackName,
        targetLang: targetLang,
      )),
    );

    final translatingLabel = Localizations.of<AppLocalizations>(
      context,
      AppLocalizations,
    )?.flavorTextTranslating;

    return labelAsync.when(
      loading: () => LocalizedTextShimmerBar(
        width: shimmerWidth,
        height: shimmerHeight,
        semanticsLabel: translatingLabel,
      ),
      data: (translated) => Text(
        translated,
        style: style,
        maxLines: maxLines,
        overflow: overflow,
      ),
      error: (_, _) => Text(
        fallbackName,
        style: style,
        maxLines: maxLines,
        overflow: overflow,
      ),
    );
  }
}
