import 'package:dio/dio.dart' show DioException, DioExceptionType;
import 'package:firebase_auth/firebase_auth.dart' show User;

import '../../core/constants/app_constants.dart';
import '../../core/errors/error_mapper.dart';
import '../../core/errors/failures.dart';
import '../model/app_user.dart';
import '../model/species.dart';
import '../source/auth_service.dart';
import '../source/firestore_source.dart';
import '../source/gbif_api.dart';
import '../source/photo_store.dart';
import '../source/prefs_source.dart';
import '../source/species_cache_db.dart';




class SpeciesRepo {
  SpeciesRepo({GbifApi? api, SpeciesCacheDb? cache})
      : _api = api ?? GbifApi(),
        _cache = cache ?? SpeciesCacheDb();

  final GbifApi _api;
  final SpeciesCacheDb _cache;

  Future<SpeciesSearchResult> search(String query) async {
    final q = query.trim().toLowerCase();
    if (q.length < AppConstants.speciesMinChars) {
      return const SpeciesSearchResult(species: []);
    }

    final fresh = await _safeRead(
      q,
      maxAge: const Duration(days: AppConstants.speciesCacheDays),
    );
    if (fresh.isNotEmpty) {
      return SpeciesSearchResult(species: fresh, fromCache: true);
    }

    try {
      var results = await _api.suggest(q);
      if (results.isEmpty) results = await _api.search(q);
      if (results.isNotEmpty) await _safeWrite(q, results);
      return SpeciesSearchResult(species: results);
    } on DioException catch (e) {
      if (e.type == DioExceptionType.cancel) {
        return const SpeciesSearchResult(species: []);
      }
      return await _fallback(q, ErrorMapper.map(e));
    } catch (e) {
      return await _fallback(q, ErrorMapper.map(e));
    }
  }

  Future<Species?> verifyTypedName(String name) async {
    try {
      return await _api.match(name.trim());
    } catch (_) {
      return null;
    }
  }

  void cancelPending() => _api.cancelPending();

  Future<void> purgeExpired() async {
    try {
      await _cache.deleteExpired();
    } catch (_) {}
  }

  Future<SpeciesSearchResult> _fallback(String query, Failure failure) async {
    final stale = await _safeRead(query);
    if (stale.isNotEmpty) {
      return SpeciesSearchResult(species: stale, fromCache: true);
    }
    throw failure;
  }

  Future<List<Species>> _safeRead(String query, {Duration? maxAge}) async {
    try {
      return await _cache.read(query, maxAge: maxAge);
    } catch (_) {
      return const [];
    }
  }

  Future<void> _safeWrite(String query, List<Species> species) async {
    try {
      await _cache.replace(query, species);
    } catch (_) {}
  }
}