import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pokedex_app/core/locale/legal_assets.dart';
import 'package:pokedex_app/l10n/generated/app_localizations.dart';
import 'package:pokedex_app/shared/widgets/app_floating_header.dart';
import 'package:pokedex_app/shared/widgets/legal_document_view.dart';

class const AccountDeletionPage({super.key}) extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);

    return AppFloatingHeaderScaffold(
      title: l10n.profileAccountDeletionLabel,
      body: LegalDocumentView(
        document: LegalDocument.accountDeletion,
        loadErrorMessage: l10n.legalLoadAccountDeletionError,
      ),
    );
  }
}
