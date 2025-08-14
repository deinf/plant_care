import 'package:flutter/material.dart';
import 'package:plant_care_tracker/components/sync_button.dart';
import 'package:plant_care_tracker/services/report_services.dart';
import 'package:plant_care_tracker/viemodels/plant_viewmodel.dart';
import 'package:plant_care_tracker/views/add_plant_view.dart';
import 'package:provider/provider.dart';

class WateringScreen extends StatelessWidget {
  const WateringScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final plantVM = Provider.of<PlantViewModel>(context);

    return Scaffold(
      
      appBar: AppBar(
        backgroundColor: Colors.green.shade700,
        foregroundColor: Colors.white,
        title: const Text('Watering Plants'),
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            bottom: Radius.circular(16),
          ),
        ),
        actions: [
          SyncButton(
            isSyncing: plantVM.isSyncing,
            onPressed: () => plantVM.syncPlants(),
          ),

          PopupMenuButton<String>(
            icon: const Icon(Icons.filter_list, color: Colors.white),
            onSelected: (value) {
              if (value.startsWith("filter_")) {
                switch (value) {
                  case "filter_all":
                    plantVM.setFilter(PlantFilter.all);
                    break;
                  case "filter_synced":
                    plantVM.setFilter(PlantFilter.synced);
                    break;
                  case "filter_not":
                    plantVM.setFilter(PlantFilter.notSynced);
                    break;
                }
              } else if (value.startsWith("sort_")) {
                switch (value) {
                  case "sort_newest":
                    plantVM.setSort(PlantSort.newestFirst);
                    break;
                  case "sort_oldest":
                    plantVM.setSort(PlantSort.oldestFirst);
                    break;
                  case "sort_nameaz":
                    plantVM.setSort(PlantSort.nameAZ);
                    break;
                  case "sort_nameza":
                    plantVM.setSort(PlantSort.nameZA);
                    break;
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
          ),

          PopupMenuButton<String>(
            icon: const Icon(Icons.more_vert, color: Colors.white),
            onSelected: (value) async {
              if (value == "export_pdf") {
                await ReportService.exportPlantsToPdf(plantVM.displayedPlants);
              } 
          }, itemBuilder: (context) => [
              const PopupMenuItem(
                value: "export_pdf",
                child: Row(
                  children: [
                    Icon(Icons.picture_as_pdf, color: Colors.red),
                    SizedBox(width: 8),
                    Text("Export as PDF"),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),

      body: RefreshIndicator(
        onRefresh: () => plantVM.loadPlants(),
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(12.0),
              child: TextField(
                decoration: InputDecoration(
                  hintText: 'Search plants...',
                  prefixIcon: const Icon(Icons.search, color: Colors.green),
                  filled: true,
                  fillColor: Colors.grey.shade200,
                  contentPadding:
                      const EdgeInsets.symmetric(vertical: 10, horizontal: 16),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(25),
                    borderSide: BorderSide.none,
                  ),
                ),
                onChanged: (value) => plantVM.setSearchQuery(value),
              ),
            ),

            Expanded(
              child: plantVM.isLoading
                  ? ListView.builder(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 6),
                      itemCount: 10,
                      itemBuilder: (context, index) {
                        return Card(
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16)),
                          elevation: 3,
                          child: ListTile(
                            leading: Container(
                              width: 40,
                              height: 40,
                              decoration: BoxDecoration(
                                color: Colors.grey.shade300,
                                borderRadius: BorderRadius.circular(20),
                              ),
                            ),
                            title: Container(
                              height: 14,
                              margin:
                                  const EdgeInsets.symmetric(vertical: 4),
                              decoration: BoxDecoration(
                                color: Colors.grey.shade300,
                                borderRadius: BorderRadius.circular(4),
                              ),
                            ),
                            subtitle: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Container(
                                  height: 12,
                                  margin:
                                      const EdgeInsets.symmetric(vertical: 4),
                                  decoration: BoxDecoration(
                                    color: Colors.grey.shade200,
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                ),
                                Container(
                                  height: 12,
                                  margin:
                                      const EdgeInsets.symmetric(vertical: 4),
                                  decoration: BoxDecoration(
                                    color: Colors.grey.shade200,
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    )
                  : plantVM.displayedPlants.isEmpty
                      ? Center(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.local_florist,
                                size: 100,
                                color: Colors.green.shade400,
                              ),
                              const SizedBox(height: 10),
                              const Text(
                                "No plants found",
                                style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w500),
                              ),
                            ],
                          ),
                        )
                      : ListView.builder(
                          itemCount: plantVM.displayedPlants.length,
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 6),
                          itemBuilder: (context, index) {
                            final plant = plantVM.displayedPlants[index];
                            final isPlantSyncing =
                                plantVM.syncingPlantIds.contains(plant.id);

                            return Card(
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(16)),
                              elevation: 3,
                              child: ListTile(
                                leading: CircleAvatar(
                                  backgroundColor: Colors.green.shade100,
                                  child: const Icon(Icons.local_florist,
                                      color: Colors.green),
                                ),
                                title: Text(
                                  plant.plantName,
                                  style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 16),
                                ),
                                subtitle: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                        "🌱 Last watered: ${plant.lastWatered}"),
                                    Text("📝 Notes: ${plant.notes}"),
                                  ],
                                ),
                                trailing: isPlantSyncing
                                    ? const SizedBox(
                                        width: 20,
                                        height: 20,
                                        child: CircularProgressIndicator(
                                            strokeWidth: 2),
                                      )
                                    : Container(
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 8, vertical: 4),
                                        decoration: BoxDecoration(
                                          color: plant.isSynced
                                              ? Colors.green.shade50
                                              : Colors.red.shade50,
                                          borderRadius:
                                              BorderRadius.circular(12),
                                        ),
                                        child: Text(
                                          plant.isSynced
                                              ? "Synced"
                                              : "Not Synced",
                                          style: TextStyle(
                                            color: plant.isSynced
                                                ? Colors.green
                                                : Colors.red,
                                            fontWeight: FontWeight.bold,
                                            fontSize: 12,
                                          ),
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

      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: Colors.green.shade700,
        icon: const Icon(Icons.add, color: Colors.white),
        label: const Text(
          "Add Plant",
          style: TextStyle(color: Colors.white),
        ),
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const AddPlantView()),
        ),
      ),
    );
  }
}
