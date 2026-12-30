import 'package:flutter/foundation.dart';
import '../models/plant_model.dart';
import '../services/api_service.dart';
import '../services/auth_manager.dart';
import '../services/notification_service.dart';

class PlantProvider extends ChangeNotifier {
  PlantProvider({
    required this._apiService,
    required this._authManager,
  });

  final ApiService _apiService;
  final AuthManager _authManager;

  List<PlantModel> _plants = [];
  List<PlantCatalogItem> _catalog = [];
  bool _isLoading = false;
  bool _isSubmitting = false;
  String? _errorMessage;
  String _searchQuery = '';
  String _selectedJenis = 'Semua';
  String _selectedKondisi = 'Semua';
  bool _isGridView = false;
  final Set<int> _wateringIds = <int>{};
  final Set<int> _deletingIds = <int>{};
  final Map<int, Set<int>> _careChecklists = {};

  List<PlantModel> get plants => _plants;
  List<PlantCatalogItem> get catalog => _catalog;
  bool get isLoading => _isLoading;
  bool get isSubmitting => _isSubmitting;
  String? get errorMessage => _errorMessage;
  String get searchQuery => _searchQuery;
  String get selectedJenis => _selectedJenis;
  String get selectedKondisi => _selectedKondisi;
  bool get isGridView => _isGridView;

  bool isWatering(int id) => _wateringIds.contains(id);
  bool isDeleting(int id) => _deletingIds.contains(id);

  bool get hasActiveFilters =>
      _searchQuery.trim().isNotEmpty ||
      _selectedJenis != 'Semua' ||
      _selectedKondisi != 'Semua';

  int get dueTodayOrLateCount =>
      _plants.where((p) => p.selisihHari <= 0).length;

  int get attentionCount =>
      _plants.where((p) => p.kondisiTanaman != 'Sehat').length;

  int get healthyCount =>
      _plants.where((p) => p.kondisiTanaman == 'Sehat').length;

  void clearState() {
    _plants = [];
    _isLoading = false;
    _isSubmitting = false;
    _errorMessage = null;
    _searchQuery = '';
    _selectedJenis = 'Semua';
    _selectedKondisi = 'Semua';
    _wateringIds.clear();
    _deletingIds.clear();
    notifyListeners();
  }

  void toggleViewMode() {
    _isGridView = !_isGridView;
    notifyListeners();
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  void setJenisFilter(String jenis) {
    _selectedJenis = jenis;
    notifyListeners();
  }

  void setKondisiFilter(String kondisi) {
    _selectedKondisi = kondisi;
    notifyListeners();
  }

  void resetFilters() {
    _searchQuery = '';
    _selectedJenis = 'Semua';
    _selectedKondisi = 'Semua';
    notifyListeners();
  }

  Future<void> fetchPlants({bool useServerFilters = true}) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final params = <String, dynamic>{};
      if (useServerFilters) {
        if (_searchQuery.trim().isNotEmpty) {
          params['q'] = _searchQuery.trim();
        }
        if (_selectedJenis != 'Semua') {
          params['jenis'] = _selectedJenis;
        }
        if (_selectedKondisi != 'Semua') {
          params['kondisi'] = _selectedKondisi;
        }
      }

      final resp = await _apiService.get(
        '/api/plants',
        queryParameters: params.isEmpty ? null : params,
      );
      final rawList = resp['data'];
      if (rawList is List) {
        _plants = rawList
            .whereType<Map<String, dynamic>>()
            .map(PlantModel.fromJson)
            .toList();
      } else {
        _plants = [];
      }

      // Jadwalkan notifikasi lokal untuk seluruh tanaman bila tidak sedang difilter
      if (!hasActiveFilters) {
        for (final p in _plants) {
          await NotificationService.instance.scheduleForPlant(p);
        }
      }
    } on ApiException catch (e) {
      _errorMessage = e.message;
    } catch (_) {
      _errorMessage = 'Gagal memuat data kebun. Coba lagi.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> fetchCatalog() async {
    if (_catalog.isNotEmpty) return;
    try {
      final resp = await _apiService.get('/api/recommendations/catalog');
      final rawList = resp['data'];
      if (rawList is List) {
        _catalog = rawList
            .whereType<Map<String, dynamic>>()
            .map(PlantCatalogItem.fromJson)
            .toList();
        notifyListeners();
      }
    } catch (_) {
      // Katalog bersifat opsional sebagai helper cepat
    }
  }

  Future<PlantModel?> fetchPlantDetail(int id) async {
    try {
      final resp = await _apiService.get('/api/plants/$id');
      final data = resp['data'];
      if (data is Map<String, dynamic>) {
        final updated = PlantModel.fromJson(data);
        _upsertLocalPlant(updated);
        notifyListeners();
        return updated;
      }
    } catch (_) {}
    return null;
  }

  Future<ApiException?> createPlant(Map<String, dynamic> payload) async {
    _isSubmitting = true;
    notifyListeners();
    try {
      final resp = await _apiService.post('/api/plants', data: payload);
      final data = resp['data'];
      if (data is Map<String, dynamic>) {
        final created = PlantModel.fromJson(data);
        await NotificationService.instance.scheduleForPlant(created);
      }
      await fetchPlants();
      return null;
    } on ApiException catch (e) {
      return e;
    } catch (_) {
      return ApiException(message: 'Gagal menambahkan tanaman.');
    } finally {
      _isSubmitting = false;
      notifyListeners();
    }
  }

  Future<ApiException?> updatePlant(int id, Map<String, dynamic> payload) async {
    _isSubmitting = true;
    notifyListeners();
    try {
      final resp = await _apiService.put('/api/plants/$id', data: payload);
      final data = resp['data'];
      if (data is Map<String, dynamic>) {
        final updated = PlantModel.fromJson(data);
        await NotificationService.instance.scheduleForPlant(updated);
      }
      await fetchPlants();
      return null;
    } on ApiException catch (e) {
      return e;
    } catch (_) {
      return ApiException(message: 'Gagal memperbarui data tanaman.');
    } finally {
      _isSubmitting = false;
      notifyListeners();
    }
  }

  Future<PlantModel?> waterPlant(int id) async {
    if (_wateringIds.contains(id)) return null;
    _wateringIds.add(id);
    notifyListeners();

    try {
      final resp = await _apiService.patch('/api/plants/$id/water');
      final data = resp['data'];
      if (data is Map<String, dynamic>) {
        final updated = PlantModel.fromJson(data);
        _upsertLocalPlant(updated);
        await NotificationService.instance.scheduleForPlant(updated);
        await fetchPlants();
        return updated;
      }
      return null;
    } finally {
      _wateringIds.remove(id);
      notifyListeners();
    }
  }

  Future<PlantModel?> saveCalendarEventId(int id, String? eventId) async {
    try {
      final resp = await _apiService.patch(
        '/api/plants/$id/calendar',
        data: {'event_id': eventId},
      );
      final data = resp['data'];
      if (data is Map<String, dynamic>) {
        final updated = PlantModel.fromJson(data);
        _upsertLocalPlant(updated);
        notifyListeners();
        return updated;
      }
    } catch (_) {}
    return null;
  }

  Future<String?> deletePlant(int id) async {
    if (_deletingIds.contains(id)) return null;
    _deletingIds.add(id);
    notifyListeners();

    try {
      await _apiService.delete('/api/plants/$id');
      await NotificationService.instance.cancelForPlant(id);
      await fetchPlants();
      return null;
    } on ApiException catch (e) {
      return e.message;
    } catch (_) {
      return 'Gagal menghapus tanaman.';
    } finally {
      _deletingIds.remove(id);
      notifyListeners();
    }
  }

  Future<Set<int>> getChecklistForPlant(int plantId) async {
    if (_careChecklists.containsKey(plantId)) {
      return _careChecklists[plantId]!;
    }
    final saved = await _authManager.getCheckedCareSteps(plantId);
    _careChecklists[plantId] = saved;
    return saved;
  }

  Future<void> toggleCareChecklistStep(int plantId, int stepIndex) async {
    final current = Set<int>.from(await getChecklistForPlant(plantId));
    if (current.contains(stepIndex)) {
      current.remove(stepIndex);
    } else {
      current.add(stepIndex);
    }
    _careChecklists[plantId] = current;
    await _authManager.saveCheckedCareSteps(plantId, current);
    notifyListeners();
  }

  Future<void> clearCareChecklist(int plantId) async {
    _careChecklists[plantId] = <int>{};
    await _authManager.saveCheckedCareSteps(plantId, <int>{});
    notifyListeners();
  }

  PlantModel? findById(int id) {
    for (final p in _plants) {
      if (p.id == id) return p;
    }
    return null;
  }

  void _upsertLocalPlant(PlantModel plant) {
    final index = _plants.indexWhere((p) => p.id == plant.id);
    if (index >= 0) {
      _plants[index] = plant;
    }
  }
}
