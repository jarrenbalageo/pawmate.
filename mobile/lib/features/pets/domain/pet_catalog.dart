import 'pet.dart';

typedef CatalogEntry = ({int id, String name});
typedef Species = ({int id, String name, List<CatalogEntry> breeds});

sealed class DetailField {
  const DetailField(this.key);
  final String key;
}

final class ChoiceField extends DetailField {
  const ChoiceField(super.key, this.choices, {this.multiple = false});
  final List<String> choices;
  final bool multiple;
}

final class TextFieldSpec extends DetailField {
  const TextFieldSpec(super.key);
}

final class NumberField extends DetailField {
  const NumberField(super.key);
}

/// Choices served by the API so the app and server validate the same values.
class PetCatalog {
  const PetCatalog({
    required this.species,
    required this.options,
    required this.details,
    required this.maxPhotos,
    this.filters = const {},
  });

  final List<Species> species;
  final Map<String, List<String>> options;
  final Map<PetMode, List<DetailField>> details;
  final int maxPhotos;

  /// Mode-specific discovery filters and their choices.
  final Map<PetMode, Map<String, List<String>>> filters;

  List<String> choices(String key) => options[key] ?? const [];

  List<CatalogEntry> breedsOf(int? speciesId) =>
      species.where((s) => s.id == speciesId).firstOrNull?.breeds ?? const [];
}
