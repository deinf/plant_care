import 'package:flutter/material.dart';
import 'package:plant_care_tracker/viemodels/recognition_view_model.dart';
import 'package:plant_care_tracker/views/add_plant_view.dart';
import 'package:provider/provider.dart';

class RecognitionScreen extends StatelessWidget {
  const RecognitionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => RecognitionViewModel(),
      child: Scaffold(
        backgroundColor: Colors.grey.shade100,
        appBar: AppBar(
          elevation: 4,
          backgroundColor: Colors.green.shade700,
          foregroundColor: Colors.white,
          title: const Text(
            'Plant Recognition',
          ),
          shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.vertical(bottom: Radius.circular(20)),
          ),
          actions: [
            Consumer<RecognitionViewModel>(
              builder: (context, model, _) => IconButton(
                icon: const Icon(Icons.delete_sweep_rounded),
                tooltip: 'Clear All',
                onPressed: model.clearAll,
              ),
            ),
          ],
        ),
        body: Consumer<RecognitionViewModel>(
          builder: (context, model, _) {
            return Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  GestureDetector(
                    onTap: () => _showImageSourceDialog(context, model),
                    child: Container(
                      width: double.infinity,
                      height: 220,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.05),
                            blurRadius: 8,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: model.selectedImage != null
                          ? ClipRRect(
                              borderRadius: BorderRadius.circular(16),
                              child: Stack(
                                fit: StackFit.expand,
                                children: [
                                  Image.file(model.selectedImage!,
                                      fit: BoxFit.cover),
                                  Positioned(
                                    bottom: 0,
                                    left: 0,
                                    right: 0,
                                    child: Container(
                                      padding: const EdgeInsets.all(8),
                                      decoration: BoxDecoration(
                                        gradient: LinearGradient(
                                          colors: [
                                            Colors.black.withOpacity(0.6),
                                            Colors.transparent
                                          ],
                                          begin: Alignment.bottomCenter,
                                          end: Alignment.topCenter,
                                        ),
                                      ),
                                      child: const Text(
                                        "Tap to change image",
                                        style: TextStyle(
                                            color: Colors.white, fontSize: 14),
                                        textAlign: TextAlign.center,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            )
                          : Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.add_a_photo_rounded,
                                    size: 48, color: Colors.grey.shade500),
                                const SizedBox(height: 8),
                                Text(
                                  'Tap to select an image',
                                  style: TextStyle(
                                    color: Colors.grey.shade600,
                                    fontSize: 16,
                                  ),
                                ),
                              ],
                            ),
                    ),
                  ),

                  const SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: model.isLoading
                            ? Colors.redAccent
                            : Colors.green.shade700,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      onPressed: model.isLoading
                          ? model.cancelRecognition
                          : model.recognizePlant,
                      icon: Icon(
                        model.isLoading ? Icons.close_rounded : Icons.search_rounded,
                        size: 26,
                        color: Colors.white,
                      ),
                      label: Text(
                        model.isLoading ? 'Cancel' : 'Identify',
                        style: const TextStyle(fontSize: 16, color: Colors.white),
                      ),
                    ),
                  ),

                  const SizedBox(height: 20),

                  Expanded(
                    child: model.errorMessage != null
                        ? Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.error_outline_rounded,
                                    size: 64, color: Colors.red.shade400),
                                const SizedBox(height: 10),
                                Text(
                                  model.errorMessage!,
                                  style: TextStyle(
                                    color: Colors.red.shade600,
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                          )
                        : model.resultDetails != null &&
                                model.resultDetails!.isNotEmpty
                            ? Column(
                                children: [
                                  Expanded(
                                    child: ListView(
                                      children: model.resultDetails!.entries.map(
                                        (e) {
                                          return Card(
                                            elevation: 2,
                                            margin: const EdgeInsets.symmetric(
                                                vertical: 6),
                                            shape: RoundedRectangleBorder(
                                              borderRadius:
                                                  BorderRadius.circular(12),
                                            ),
                                            child: ListTile(
                                              leading: CircleAvatar(
                                                backgroundColor:
                                                    Colors.green.shade100,
                                                child: const Icon(Icons.eco_rounded,
                                                    color: Colors.green),
                                              ),
                                              title: Text(
                                                e.key,
                                                style: const TextStyle(
                                                  fontWeight: FontWeight.bold,
                                                  fontSize: 16,
                                                ),
                                              ),
                                              subtitle: Text(
                                                e.value,
                                                style:
                                                    const TextStyle(fontSize: 14),
                                              ),
                                            ),
                                          );
                                        },
                                      ).toList(),
                                    ),
                                  ),

                                  Padding(
                                    padding:
                                        const EdgeInsets.symmetric(vertical: 16),
                                    child: SizedBox(
                                      width: double.infinity,
                                      child: ElevatedButton(
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: Colors.green.shade700,
                                          padding: const EdgeInsets.symmetric(
                                              vertical: 16),
                                          shape: RoundedRectangleBorder(
                                            borderRadius:
                                                BorderRadius.circular(12),
                                          ),
                                        ),
                                        onPressed: () {
                                          String recognizedName = model.resultDetails?["Common Name"] ?? "Unknown";
                                          Navigator.push(
                                            context,
                                            MaterialPageRoute(
                                              builder: (context) => AddPlantView(
                                                prefillName: recognizedName,
                                              ),
                                            ),
                                          );
                                        },
                                        child: const Text(
                                          'Add to My Plants',
                                          style: TextStyle(
                                              fontSize: 16,
                                              fontWeight: FontWeight.bold, color: Colors.white),
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              )
                            : Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(Icons.search_off_rounded,
                                      size: 64, color: Colors.grey.shade400),
                                  const SizedBox(height: 10),
                                  Text(
                                    'No result yet',
                                    style: TextStyle(
                                      color: Colors.grey.shade600,
                                      fontSize: 16,
                                    ),
                                  ),
                                ],
                              ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  void _showImageSourceDialog(
      BuildContext context, RecognitionViewModel model) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Select Image Source'),
        content: const Text('Choose where to get the image from.'),
        actions: [
          TextButton.icon(
            icon: const Icon(Icons.camera_alt_rounded),
            onPressed: () {
              Navigator.pop(context);
              model.pickImageCamera();
            },
            label: const Text('Camera'),
          ),
          TextButton.icon(
            icon: const Icon(Icons.photo_library_rounded),
            onPressed: () {
              Navigator.pop(context);
              model.pickImageGallery();
            },
            label: const Text('Gallery'),
          ),
        ],
      ),
    );
  }
}
