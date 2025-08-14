import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:http/http.dart' as http;
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:permission_handler/permission_handler.dart';

class RecognitionViewModel extends ChangeNotifier {
  File? _selectedImage;
  File? get selectedImage => _selectedImage;

  Map<String, String>? _resultDetails;
  Map<String, String>? get resultDetails => _resultDetails;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  bool _isCancelled = false;
  final ImagePicker _picker = ImagePicker();

  Future<bool> _requestPermissions() async {
    List<Permission> permissions;

    if (Platform.isAndroid) {
      permissions = [
        Permission.camera,
        Permission.photos,
        Permission.storage,
        Permission.mediaLibrary,
        Permission.manageExternalStorage,
      ];
    } else {
      permissions = [
        Permission.camera,
        Permission.photos,
        Permission.photosAddOnly,
        Permission.storage,
        Permission.manageExternalStorage,
      ];
    }

    Map<Permission, PermissionStatus> statuses = await permissions.request();

    return statuses.values.every((status) => status.isGranted);
  }


  Future<void> pickImageCamera() async {
    // bool granted = await _requestPermissions();
    // if (!granted) return;

    final XFile? image = await _picker.pickImage(source: ImageSource.camera);
    if (image != null) {
      _selectedImage = File(image.path);
      _resultDetails = null;
      _errorMessage = null;
      notifyListeners();
    }
  }

  Future<void> pickImageGallery() async {
    // bool granted = await _requestPermissions();
    
    // if (!granted) return;
    final XFile? image = await _picker.pickImage(source: ImageSource.gallery);
    if (image != null) {
      _selectedImage = File(image.path);
      _resultDetails = null;
      _errorMessage = null;
      notifyListeners();
    }
  }

  void cancelRecognition() {
    _isCancelled = true;
    _isLoading = false;
    notifyListeners();
  }

  void clearAll() {
    _selectedImage = null;
    _resultDetails = null;
    _errorMessage = null;
    _isLoading = false;
    _isCancelled = false;
    notifyListeners();
  }

  Future<void> recognizePlant() async {
    if (_selectedImage == null) return;

    _isLoading = true;
    _isCancelled = false;
    _resultDetails = null;
    _errorMessage = null;
    notifyListeners();

    try {
      var request = http.MultipartRequest(
        'POST',
        Uri.parse(
          "https://my-api.plantnet.org/v2/identify/all?api-key=${dotenv.env['API_KEY']}",
        ),
      );

      request.files.add(await http.MultipartFile.fromPath(
        'images',
        _selectedImage!.path,
      ));

      request.fields['organs'] = 'leaf';

      var responseFuture = request.send();

      final response =
          await responseFuture.timeout(const Duration(seconds: 30));

      if (_isCancelled) return;

      var respStr = await response.stream.bytesToString();

      if (_isCancelled) return;

      if (response.statusCode == 200) {
        var data = json.decode(respStr);

        if (data['results'] != null && data['results'].isNotEmpty) {
          var species = data['results'][0]['species'];

          _resultDetails = {
            "Scientific Name":
                species['scientificNameWithoutAuthor'] ?? "Unknown",
            "Common Name": (species['commonNames'] != null &&
                    species['commonNames'].isNotEmpty)
                ? species['commonNames'][0]
                : "Unknown",
            "Genus":
                species['genus']?['scientificNameWithoutAuthor'] ?? "Unknown",
            "Family":
                species['family']?['scientificNameWithoutAuthor'] ?? "Unknown",
          };
        } else {
          _errorMessage = "No plant identified. Please try again.";
        }
      } else {
        _errorMessage = "Error ${response.statusCode}. Please try again.";
      }
    } catch (e) {
      if (!_isCancelled) {
        debugPrint("Recognition error: $e");
        _errorMessage = "Recognition failed. Please try again.";
      }
    }

    _isLoading = false;
    notifyListeners();
  }
}
