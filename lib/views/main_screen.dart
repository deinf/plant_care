import 'package:flutter/material.dart';
import 'package:plant_care_tracker/viemodels/bottom_nav_viewmodel.dart';
import 'package:plant_care_tracker/views/recognition_screen.dart';
import 'package:plant_care_tracker/views/watering_screen.dart';
import 'package:provider/provider.dart';

class MainScreen extends StatelessWidget {
  const MainScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => BottomNavViewModel(),
      child: Consumer<BottomNavViewModel>(
        builder: (context, navVM, _) {
          return Scaffold(
            body: IndexedStack(
              index: navVM.currentIndex,
              children: const [
                WateringScreen(),
                RecognitionScreen(),
              ],
            ),
            bottomNavigationBar: Theme(
              data: Theme.of(context).copyWith(
                splashColor: Colors.transparent, 
                highlightColor: Colors.transparent,
              ),
              child: BottomNavigationBar(
                currentIndex: navVM.currentIndex,
                onTap: navVM.setIndex,
                selectedItemColor: Colors.green, 
                unselectedItemColor: Colors.grey, 
                type: BottomNavigationBarType.fixed, 
                items: const [
                  BottomNavigationBarItem(
                    icon: Icon(Icons.local_florist),
                    label: 'Watering',
                  ),
                  BottomNavigationBarItem(
                    icon: Icon(Icons.camera),
                    label: 'Recognition',
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
