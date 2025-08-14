
import 'package:flutter/foundation.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:plant_care_tracker/services/api_services.dart';
import 'package:plant_care_tracker/services/db_services.dart';
import '../models/plant_model.dart';


enum PlantFilter { all, synced, notSynced }
enum PlantSort { newestFirst, oldestFirst, nameAZ, nameZA }


class PlantViewModel extends ChangeNotifier {
  List<PlantModel> _plants = [];
  bool _isSyncing = false;                 
  final Set<int?> _syncingPlantIds = {};   

  
  bool get isSyncing => _isSyncing;       
  Set<int?> get syncingPlantIds => _syncingPlantIds;
  
  PlantFilter _currentFilter = PlantFilter.all;
  PlantSort _currentSort = PlantSort.newestFirst;

  String _searchQuery = '';
  String get searchQuery => _searchQuery;

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }
  
  // List<PlantModel> get plants => _plants;
  List<PlantModel> get displayedPlants {
    List<PlantModel> filtered = _applyFilter(_plants);
    if (_searchQuery.isNotEmpty) {
      filtered = filtered
          .where((p) =>
              p.plantName.toLowerCase().contains(_searchQuery.toLowerCase()) ||
              p.notes.toLowerCase().contains(_searchQuery.toLowerCase()))
          .toList();
    }
    filtered = _applySort(filtered);

    return filtered;
  }


  List<PlantModel> get plants {
    List<PlantModel> filtered = _applyFilter(_plants);
    return _applySort(filtered);
  }

  PlantFilter get currentFilter => _currentFilter;
  PlantSort get currentSort => _currentSort;

  

  void setFilter(PlantFilter filter) {
    _currentFilter = filter;
    notifyListeners();
  }

  void setSort(PlantSort sort) {
    _currentSort = sort;
    notifyListeners();
  }

  List<PlantModel> _applyFilter(List<PlantModel> list) {
    switch (_currentFilter) {
      case PlantFilter.synced:
        return list.where((p) => p.isSynced).toList();
      case PlantFilter.notSynced:
        return list.where((p) => !p.isSynced).toList();
      case PlantFilter.all:
      default:
        return list;
    }
  }

  List<PlantModel> _applySort(List<PlantModel> list) {
    switch (_currentSort) {
      case PlantSort.nameAZ:
        list.sort((a, b) => a.plantName.compareTo(b.plantName));
        break;
      case PlantSort.nameZA:
        list.sort((a, b) => b.plantName.compareTo(a.plantName));
        break;
      case PlantSort.oldestFirst:
        list.sort((a, b) => a.lastWatered.compareTo(b.lastWatered));
        break;
      case PlantSort.newestFirst:
      default:
        list.sort((a, b) => b.lastWatered.compareTo(a.lastWatered));
        break;
    }
    return list;
  }

  Future<void> loadPlants() async {
    await DBService.init();
    final hasInternet = await _checkInternet();

    if (hasInternet) {
      await _syncFromLocalToApi();
      await _syncFromApiToLocal();
    }

    _plants = await DBService.getPlants();
    notifyListeners();
  }

  Future<void> addPlant(PlantModel plant) async {
    final hasInternet = await _checkInternet();
    if (hasInternet) {
      try {
        final response = await APIService.postPlant(plant);
        if (response != null) {
          plant.isSynced = true;
          plant.remoteId = response['id']?.toString();
        }
      } catch (e) {
        plant.isSynced = false;
        debugPrint("Failed to sync: $e");
      }
    } else {
      plant.isSynced = false;
    }
    await DBService.insertPlant(plant);
    await loadPlants();
  }

  Future<void> syncPlant(PlantModel plant) async {
    _syncingPlantIds.add(plant.id);
    notifyListeners();

    final hasInternet = await _checkInternet();
    if (hasInternet) {
      try {
        final response = await APIService.postPlant(plant);
        if (response != null) {
          plant.isSynced = true;
          plant.remoteId = response['id']?.toString();
          await DBService.updatePlant(plant);
        }
      } catch (e) {
        debugPrint("Failed to sync plant: $e");
      }
    }

    _syncingPlantIds.remove(plant.id);
    await loadPlants();
  }

  Future<void> syncPlants() async {
    _isSyncing = true;                    
    notifyListeners();

    final hasInternet = await _checkInternet();
    if (hasInternet) {
    
      final local = await DBService.getPlants();
      final unsynced = local.where((p) => !p.isSynced).toList();

      for (final plant in unsynced) {
        _syncingPlantIds.add(plant.id);
        notifyListeners();

        try {
          final response = await APIService.postPlant(plant);
          if (response != null) {
            plant.isSynced = true;
            plant.remoteId = response['id']?.toString();
            await DBService.updatePlant(plant);
          }
        } catch (e) {
          debugPrint("Failed to sync plant: $e");
        } finally {
          _syncingPlantIds.remove(plant.id);
          notifyListeners();
        }
      }

      await _syncFromApiToLocal();
    }

    _plants = await DBService.getPlants();
    _isSyncing = false;                   
    notifyListeners();
  }

  Future<void> _syncFromLocalToApi() async {
    final local = await DBService.getPlants();
    for (final plant in local.where((p) => !p.isSynced)) {
      try {
        final response = await APIService.postPlant(plant);
        if (response != null) {
          plant.isSynced = true;
          plant.remoteId = response['id']?.toString();
          await DBService.updatePlant(plant);
        }
      } catch (e) {
        debugPrint("Background push failed: $e");
      }
    }
  }

  Future<void> _syncFromApiToLocal() async {
    try {
      final apiPlants = await APIService.getPlants();
      for (final plant in apiPlants) {
        plant.isSynced = true;
        await DBService.insertPlant(plant);
      }
    } catch (e) {
      debugPrint("Error fetching from API: $e");
    }
  }

  Future<bool> _checkInternet() async {

    final List<ConnectivityResult> connectivityResult = await (Connectivity().checkConnectivity());

    if (connectivityResult.contains(ConnectivityResult.mobile)) {
        return true;
    } else if (connectivityResult.contains(ConnectivityResult.wifi)) {
        return true;
    } else if (connectivityResult.contains(ConnectivityResult.ethernet)) {
        return true;
    } else if (connectivityResult.contains(ConnectivityResult.vpn)) {
        return true;
    } else if (connectivityResult.contains(ConnectivityResult.bluetooth)) {
        return true;
    } else if (connectivityResult.contains(ConnectivityResult.other)) {
        return true;
    } else if (connectivityResult.contains(ConnectivityResult.none)) {
        return false;
    }
    return false;
  }
}
