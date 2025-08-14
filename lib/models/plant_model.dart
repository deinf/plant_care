class PlantModel {
  final int? id;
  final String plantName;
  final String lastWatered;
  final String notes;
  bool isSynced;
  String? remoteId; 

  PlantModel({
    this.id,
    required this.plantName,
    required this.lastWatered,
    required this.notes,
    this.isSynced = false,
    this.remoteId,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'plantName': plantName,
      'lastWatered': lastWatered,
      'notes': notes,
      'isSynced': isSynced ? 1 : 0,
      'remoteId': remoteId,
    };
  }

  factory PlantModel.fromMap(Map<String, dynamic> map) {
    return PlantModel(
      id: map['id'] is int
          ? map['id']
          : int.tryParse(map['id']?.toString() ?? ''),
      plantName: map['plantName'] ?? '',
      lastWatered: map['lastWatered'] ?? '',
      notes: map['notes'] ?? '',
      isSynced: map['isSynced'] == 1 || map['isSynced'] == true,
      remoteId: map['remoteId']?.toString() ?? map['id']?.toString(),
    );
  }

  factory PlantModel.fromJson(Map<String, dynamic> json) {
    
    final map = Map<String, dynamic>.from(json);
    map['isSynced'] = true;
    return PlantModel.fromMap(map);
  }
}
