import 'package:flutter/material.dart';
import 'package:plant_care_tracker/viemodels/plant_viewmodel.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../models/plant_model.dart';

class AddPlantView extends StatefulWidget {
  const AddPlantView({super.key});

  @override
  State<AddPlantView> createState() => _AddPlantViewState();
}

class _AddPlantViewState extends State<AddPlantView> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _notesController = TextEditingController();
  DateTime _lastWatered = DateTime.now();

  @override
  Widget build(BuildContext context) {
    final plantVM = Provider.of<PlantViewModel>(context, listen: false);

    return Scaffold(
      appBar: AppBar(title: const Text('Add Plant')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(labelText: 'Plant Name'),
                validator: (value) => value!.isEmpty ? 'Enter plant name' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _notesController,
                decoration: const InputDecoration(labelText: 'Notes'),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Text(
                    "Last watered: ${DateFormat('yyyy-MM-dd').format(_lastWatered)}",
                  ),
                  const Spacer(),
                  TextButton(
                    onPressed: () async {
                      DateTime? picked = await showDatePicker(
                        context: context,
                        initialDate: _lastWatered,
                        firstDate: DateTime(2000),
                        lastDate: DateTime(2100),
                      );
                      if (picked != null) {
                        setState(() => _lastWatered = picked);
                      }
                    },
                    child: const Text('Pick Date'),
                  )
                ],
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: () async {
                  if (_formKey.currentState!.validate()) {
                    await plantVM.addPlant(
                      PlantModel(
                        plantName: _nameController.text,
                        lastWatered:
                            DateFormat('yyyy-MM-dd').format(_lastWatered),
                        notes: _notesController.text,
                      ),
                    );
                    if (mounted) Navigator.pop(context);
                  }
                },
                child: const Text('Save'),
              )
            ],
          ),
        ),
      ),
    );
  }
}
