import 'package:flutter_test/flutter_test.dart';
import 'package:pokedex_app/core/locale/pokemon_filters_l10n.dart';

void main() {
  const expected = <String, ({String en, String pt})>{
    'monster': (en: 'Monster', pt: 'Monstro'),
    'water1': (en: 'Water 1', pt: 'Água 1'),
    'bug': (en: 'Bug', pt: 'Inseto'),
    'flying': (en: 'Flying', pt: 'Voador'),
    'ground': (en: 'Field', pt: 'Campo'),
    'fairy': (en: 'Fairy', pt: 'Fada'),
    'plant': (en: 'Grass', pt: 'Planta'),
    'humanshape': (en: 'Human-Like', pt: 'Humanoide'),
    'water3': (en: 'Water 3', pt: 'Água 3'),
    'mineral': (en: 'Mineral', pt: 'Mineral'),
    'indeterminate': (en: 'Amorphous', pt: 'Amorfo'),
    'water2': (en: 'Water 2', pt: 'Água 2'),
    'ditto': (en: 'Ditto', pt: 'Ditto'),
    'dragon': (en: 'Dragon', pt: 'Dragão'),
    'no-eggs': (en: 'No Eggs Discovered', pt: 'Sem Ovos'),
  };

  test('localizes all 15 egg groups in EN and PT-BR', () {
    expect(expected.length, 15);
    for (final entry in expected.entries) {
      expect(
        localizeEggGroupLabel(entry.key, localeCode: 'en'),
        entry.value.en,
        reason: 'EN mismatch for ${entry.key}',
      );
      expect(
        localizeEggGroupLabel(entry.key, localeCode: 'pt'),
        entry.value.pt,
        reason: 'PT mismatch for ${entry.key}',
      );
      expect(
        localizeEggGroupLabel(entry.key, localeCode: 'pt-br'),
        entry.value.pt,
        reason: 'PT-BR mismatch for ${entry.key}',
      );
    }
  });

  test('falls back to capitalized space-separated slug for unknown values', () {
    expect(
      localizeEggGroupLabel('super-rare_group', localeCode: 'pt-br'),
      'Super Rare Group',
    );
    expect(
      localizeEggGroupLabel('mystery-egg', localeCode: 'en'),
      'Mystery Egg',
    );
  });
}
