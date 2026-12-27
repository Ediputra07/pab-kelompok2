/// Pengali serangan yang diterima satu Pokémon, termasuk kedua tipenya.
class TypeMatchup {
  TypeMatchup._(this._multipliers);

  final Map<String, double> _multipliers;

  double against(String attackType) => _multipliers[attackType] ?? 1;

  factory TypeMatchup.fromTypes(Iterable<Map<String, dynamic>> types) {
    final multipliers = <String, double>{};
    for (final type in types) {
      final relations = type['damage_relations'] as Map<String, dynamic>;
      void apply(String field, double factor) {
        for (final entry in relations[field] as List) {
          final name = entry['name'] as String;
          multipliers[name] = (multipliers[name] ?? 1) * factor;
        }
      }

      apply('double_damage_from', 2);
      apply('half_damage_from', 0.5);
      apply('no_damage_from', 0);
    }
    return TypeMatchup._(multipliers);
  }
}
