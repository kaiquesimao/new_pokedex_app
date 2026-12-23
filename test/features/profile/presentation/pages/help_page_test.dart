import 'package:flutter_test/flutter_test.dart';
import 'package:pokedex_app/features/profile/presentation/pages/help_page.dart';

import '../../../../helpers/l10n_test_helper.dart';

void main() {
  testWidgets('help page shows updated faq items and expands answers', (
    tester,
  ) async {
    await pumpLocalizedApp(tester, child: const HelpPage());

    expect(find.text('Ajuda'), findsOneWidget);
    expect(find.text('Perguntas frequentes'), findsOneWidget);
    expect(find.text('Suporte'), findsOneWidget);
    expect(find.text('pokedata.app@gmail.com'), findsNothing);
    expect(find.text('Como explorar sem criar conta?'), findsOneWidget);
    expect(
      find.text('Como funcionam o Pokémon do dia, Surpreenda-me e Recentes?'),
      findsOneWidget,
    );
    expect(
      find.text('Como ouvir o som e a descrição do Pokémon?'),
      findsOneWidget,
    );
    expect(find.text('Como filtrar a lista de Pokémon?'), findsOneWidget);
    expect(
      find.text('O que são mega evoluções e outras formas?'),
      findsOneWidget,
    );
    expect(
      find.text('Como funciona o jogo "Quem é esse Pokémon?" e o ranking?'),
      findsOneWidget,
    );
    expect(find.text('Como favoritar Pokémon?'), findsOneWidget);
    expect(find.text('Como alterar o idioma?'), findsOneWidget);
    expect(
      find.text('Onde vejo as novidades e o histórico de versões?'),
      findsOneWidget,
    );
    expect(find.text('O app funciona offline?'), findsOneWidget);
    expect(find.text('Ver tutorial do app de novo'), findsOneWidget);

    await tester.tap(
      find.text('Como funciona o jogo "Quem é esse Pokémon?" e o ranking?'),
    );
    await tester.pumpAndSettle();

    expect(find.textContaining('ranking global'), findsOneWidget);
  });
}
