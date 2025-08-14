import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/plant_model.dart';

class APIService {
  static const String baseUrl = "https://689c426d58a27b18087d7682.mockapi.io/api/v1/plants";

  static Future<List<PlantModel>> getPlants() async {
    final response = await http.get(Uri.parse(baseUrl));
    if (response.statusCode == 200) {
      final List data = jsonDecode(response.body);
      return data.map((json) => PlantModel.fromMap(json)).toList();
    } else {
      throw Exception("Failed to fetch plants");
    }
  }

  static Future<Map<String, dynamic>?> postPlant(PlantModel plant) async {
    final response = await http.post(
      Uri.parse(baseUrl),
      body: jsonEncode(plant.toMap()),
      headers: {"Content-Type": "application/json"},
    );
    if (response.statusCode == 201) {
      return jsonDecode(response.body);
    }
    return null;
  }
}
