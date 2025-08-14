import 'package:flutter/material.dart';
import 'package:plant_care_tracker/viemodels/plant_viewmodel.dart';
import 'package:plant_care_tracker/views/add_plant_view.dart';
import 'package:provider/provider.dart';

class HomeView extends StatelessWidget {
  const HomeView({super.key});

  @override
  Widget build(BuildContext context) {
    final plantVM = Provider.of<PlantViewModel>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Plant Care Tracker'),
       actions: [
          IconButton(
            icon: plantVM.isSyncing
                ? const Padding(
                    padding: EdgeInsets.all(8.0),
                    child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                  )
                : const Icon(Icons.sync),
            onPressed: plantVM.isSyncing ? null : () => plantVM.syncPlants(),
          ),
         PopupMenuButton<String>(
            onSelected: (value) {
              if (value.startsWith("filter_")) {
                switch (value) {
                  case "filter_all": plantVM.setFilter(PlantFilter.all); break;
                  case "filter_synced": plantVM.setFilter(PlantFilter.synced); break;
                  case "filter_not": plantVM.setFilter(PlantFilter.notSynced); break;
                }
              } else if (value.startsWith("sort_")) {
                switch (value) {
                  case "sort_newest": plantVM.setSort(PlantSort.newestFirst); break;
                  case "sort_oldest": plantVM.setSort(PlantSort.oldestFirst); break;
                  case "sort_nameaz": plantVM.setSort(PlantSort.nameAZ); break;
                  case "sort_nameza": plantVM.setSort(PlantSort.nameZA); break;
                }
              }
            },
            itemBuilder: (context) => [
              PopupMenuItem(
                value: "filter_all",
                child: Row(
                  children: [
                    const Expanded(child: Text("Show All")),
                    if (plantVM.currentFilter == PlantFilter.all)
                      const Icon(Icons.check, color: Colors.blue),
                  ],
                ),
              ),
              PopupMenuItem(
                value: "filter_synced",
                child: Row(
                  children: [
                    const Expanded(child: Text("Show Synced")),
                    if (plantVM.currentFilter == PlantFilter.synced)
                      const Icon(Icons.check, color: Colors.blue),
                  ],
                ),
              ),
              PopupMenuItem(
                value: "filter_not",
                child: Row(
                  children: [
                    const Expanded(child: Text("Show Not Synced")),
                    if (plantVM.currentFilter == PlantFilter.notSynced)
                      const Icon(Icons.check, color: Colors.blue),
                  ],
                ),
              ),
              const PopupMenuDivider(),
              PopupMenuItem(
                value: "sort_newest",
                child: Row(
                  children: [
                    const Expanded(child: Text("Sort by Newest")),
                    if (plantVM.currentSort == PlantSort.newestFirst)
                      const Icon(Icons.check, color: Colors.blue),
                  ],
                ),
              ),
              PopupMenuItem(
                value: "sort_oldest",
                child: Row(
                  children: [
                    const Expanded(child: Text("Sort by Oldest")),
                    if (plantVM.currentSort == PlantSort.oldestFirst)
                      const Icon(Icons.check, color: Colors.blue),
                  ],
                ),
              ),
              PopupMenuItem(
                value: "sort_nameaz",
                child: Row(
                  children: [
                    const Expanded(child: Text("Sort Name A-Z")),
                    if (plantVM.currentSort == PlantSort.nameAZ)
                      const Icon(Icons.check, color: Colors.blue),
                  ],
                ),
              ),
              PopupMenuItem(
                value: "sort_nameza",
                child: Row(
                  children: [
                    const Expanded(child: Text("Sort Name Z-A")),
                    if (plantVM.currentSort == PlantSort.nameZA)
                      const Icon(Icons.check, color: Colors.blue),
                  ],
                ),
              ),
            ],
          )

        ],

      ),
      body: RefreshIndicator(
        onRefresh: () => plantVM.loadPlants(),
        child: SizedBox(
          height: MediaQuery.of(context).size.height,
          width: MediaQuery.of(context).size.width,
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: TextField(
                  decoration: InputDecoration(
                    hintText: 'Search plants...',
                    prefixIcon: const Icon(Icons.search),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                  onChanged: (value) => plantVM.setSearchQuery(value),
                ),
              ),

              Expanded(
                child: ListView.builder(
                  shrinkWrap: true,
                  itemCount: plantVM.displayedPlants.length,
                  itemBuilder: (context, index) {
                    final plant = plantVM.displayedPlants[index];
                    final isPlantSyncing = plantVM.syncingPlantIds.contains(plant.id);
                
                    return Card(
                      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      child: ListTile(
                        leading: Icon(
                          plant.isSynced ? Icons.check_circle : Icons.cloud_off,
                          color: plant.isSynced ? Colors.green : Colors.red,
                          size: 32,
                        ),
                        title: Text(
                          plant.plantName,
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                        ),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text("Last watered: ${plant.lastWatered}"),
                            Text("Notes: ${plant.notes}"),
                          ],
                        ),
                        trailing: isPlantSyncing
                            ? const SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(strokeWidth: 2),
                              )
                            : Text(
                                plant.isSynced ? "Synced" : "Not Synced",
                                style: TextStyle(
                                  color: plant.isSynced ? Colors.green : Colors.red,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const AddPlantView()),
        ),
        child: const Icon(Icons.add),
      ),
    );
  }
}
