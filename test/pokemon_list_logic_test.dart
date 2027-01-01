import 'package:flutter_app/models/pokemon_filter.dart';
import 'package:flutter_app/models/pokemon_summary.dart';
import 'package:flutter_app/utils/pokemon_list.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const pikachu = PokemonSummary(id: 25, name: 'pikachu');
  const chikorita = PokemonSummary(id: 152, name: 'chikorita');
  const mew = PokemonSummary(id: 151, name: 'mew');
  const torchic = PokemonSummary(id: 255, name: 'torchic');
  const pool = [torchic, chikorita, mew, pikachu];

  test(
    'nama mengabaikan kapital, nomor memakai awalan setelah nol di depan',
    () {
      expect(filterPokemon(pool, query: '  PiKA  '), [pikachu]);
      expect(filterPokemon(pool, query: '#0025'), [pikachu, torchic]);
      expect(filterPokemon(pool, query: '25'), [pikachu, torchic]);
      expect(filterPokemon(pool, query: '#'), isEmpty);
    },
  );

  test('batas generasi tetap berlaku bersama pencarian dan urutan menurun', () {
    expect(
      filterPokemon(pool, query: '#015', generation: PokemonGeneration.gen1),
      [mew],
    );
    expect(
      filterPokemon(pool, query: '15', generation: PokemonGeneration.gen2),
      [chikorita],
    );
    expect(
      filterPokemon(
        pool,
        generation: PokemonGeneration.gen1,
        sortOption: PokemonSortOption.numberDesc,
      ),
      [mew, pikachu],
    );
  });

  test('gabungan halaman memakai entri terbaru tanpa mengubah sumber', () {
    const updated = PokemonSummary(
      id: 25,
      name: 'pikachu',
      primaryType: 'electric',
    );
    final input = [mew, pikachu, updated];
    final result = filterPokemon(input);
    expect(result, [updated, mew]);
    expect(result.first.primaryType, 'electric');
    expect(input, [mew, pikachu, updated]);
  });

  test('nama tampilan yang sama diurutkan berdasarkan nomor', () {
    const first = PokemonSummary(id: 1, name: 'mr-mime');
    const second = PokemonSummary(id: 2, name: 'mr-mime');
    expect(
      filterPokemon([
        second,
        first,
        mew,
      ], sortOption: PokemonSortOption.nameAsc),
      [mew, first, second],
    );
  });
}
