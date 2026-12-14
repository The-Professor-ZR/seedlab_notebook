import 'package:dio/dio.dart';

import '../../core/constants/app_constants.dart';
import '../model/species.dart';

class GbifApi {
  GbifApi({Dio? dio})
      : _dio = dio ??
      Dio(
        BaseOptions(
          baseUrl: AppConstants.gbifBaseUrl,
          connectTimeout: AppConstants.requestTimeout,
          sendTimeout: AppConstants.requestTimeout,
          receiveTimeout: AppConstants.requestTimeout,
          responseType: ResponseType.json,
          headers: const {'Accept': 'application/json'},
        ),
      );

  final Dio _dio;
  CancelToken? _token;

  void cancelPending() {
    _token?.cancel('replaced by a new search');
    _token = null;
  }

  CancelToken _newToken() {
    cancelPending();
    final token = CancelToken();
    _token = token;
    return token;
  }

  Future<List<Species>> suggest(String query) async {
    final response = await _dio.get<dynamic>(
      AppConstants.gbifSuggestPath,
      queryParameters: {
        'q': query,
        'limit': AppConstants.speciesResultLimit,
        'rank': 'SPECIES',
      },
      cancelToken: _newToken(),
    );
    final data = response.data;
    final list = data is List ? data : const <dynamic>[];
    return _parse(list);
  }

  Future<List<Species>> search(String query) async {
    final response = await _dio.get<dynamic>(
      AppConstants.gbifSearchPath,
      queryParameters: {
        'q': query,
        'limit': AppConstants.speciesResultLimit,
        'rank': 'SPECIES',
        'highertaxonKey': 6,
      },
      cancelToken: _newToken(),
    );
    final data = response.data;
    final list = data is Map
        ? (data['results'] as List<dynamic>? ?? const [])
        : const <dynamic>[];
    return _parse(list);
  }

  Future<Species?> match(String name) async {
    final response = await _dio.get<dynamic>(
      AppConstants.gbifMatchPath,
      queryParameters: {'name': name, 'kingdom': 'Plantae'},
    );
    final data = response.data;
    if (data is! Map) return null;
    final json = Map<String, dynamic>.from(data);
    final type = json['matchType'] as String?;
    if (type != 'EXACT' && type != 'FUZZY') return null;
    return Species.fromGbif(json);
  }

  List<Species> _parse(List<dynamic> raw) {
    final seen = <int>{};
    final result = <Species>[];
    for (final item in raw) {
      if (item is! Map) continue;
      final json = Map<String, dynamic>.from(item);
      final kingdom = json['kingdom'] as String?;
      if (kingdom != null && kingdom != 'Plantae') continue;
      final species = Species.fromGbif(json);
      if (species.name.isEmpty) continue;
      final key = species.key;
      if (key != null && !seen.add(key)) continue;
      result.add(species);
    }
    return result;
  }
}