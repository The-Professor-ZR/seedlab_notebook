import 'package:flutter/foundation.dart' show listEquals;

class Species {
  const Species({
    this.key,
    required this.scientificName,
    required this.canonicalName,
    this.family,
    this.rank,
    this.verified = false,
  });

  final int? key;
  final String scientificName;
  final String canonicalName;
  final String? family;
  final String? rank;
  final bool verified;

  factory Species.manual(String name) {
    final n = name.trim();
    return Species(scientificName: n, canonicalName: n);
  }

  factory Species.fromGbif(Map<String, dynamic> json) {
    final scientific = (json['scientificName'] as String?)?.trim() ?? '';
    final canonical = (json['canonicalName'] as String?)?.trim();
    final key = (json['key'] ?? json['usageKey']) as num?;
    return Species(
      key: key?.toInt(),
      scientificName: scientific,
      canonicalName:
      (canonical == null || canonical.isEmpty) ? scientific : canonical,
      family: json['family'] as String?,
      rank: json['rank'] as String?,
      verified: key != null,
    );
  }

  factory Species.fromCache(Map<String, Object?> row) {
    final key = row['speciesKey'] as int?;
    return Species(
      key: key,
      scientificName: (row['scientificName'] as String?) ?? '',
      canonicalName: (row['canonicalName'] as String?) ?? '',
      family: row['family'] as String?,
      rank: row['rank'] as String?,
      verified: key != null,
    );
  }

  Map<String, Object?> toCache(String query, int cachedAtMillis) {
    return {
      'query': query,
      'speciesKey': key,
      'scientificName': scientificName,
      'canonicalName': canonicalName,
      'family': family,
      'rank': rank,
      'cachedAt': cachedAtMillis,
    };
  }

  String get name => canonicalName.isNotEmpty ? canonicalName : scientificName;

  String? get rankLabel {
    final r = rank;
    if (r == null || r.isEmpty) return null;
    return r[0].toUpperCase() + r.substring(1).toLowerCase();
  }

  String get subtitle {
    final parts = <String>[
      if (family != null && family!.isNotEmpty) family!,
      if (rankLabel != null) rankLabel!,
    ];
    return parts.join(' · ');
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
          other is Species &&
              other.key == key &&
              other.scientificName == scientificName &&
              other.canonicalName == canonicalName &&
              other.family == family &&
              other.rank == rank &&
              other.verified == verified;

  @override
  int get hashCode => Object.hash(
    key,
    scientificName,
    canonicalName,
    family,
    rank,
    verified,
  );
}

class SpeciesSearchResult {
  const SpeciesSearchResult({
    required this.species,
    this.fromCache = false,
  });

  final List<Species> species;
  final bool fromCache;

  bool get isEmpty => species.isEmpty;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
          other is SpeciesSearchResult &&
              listEquals(other.species, species) &&
              other.fromCache == fromCache;

  @override
  int get hashCode => Object.hash(Object.hashAll(species), fromCache);
}