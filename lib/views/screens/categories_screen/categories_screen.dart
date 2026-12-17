import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:lekra/controllers/home_controller.dart';
import 'package:lekra/data/models/home/category_model.dart';
import 'package:lekra/views/base/shimmer.dart';
import 'package:lekra/views/screens/dashboard/home_screen/components/explore_category_section.dart';
import 'package:lekra/views/screens/widget/custom_appbar/custom_appbar2.dart';

class CategoriesScreen extends StatelessWidget {
  const CategoriesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar2(
        title: "Categories",
      ),
      body: GetBuilder<HomeController>(
        builder: (homeController) {
          final bool isLoading = homeController.isLoading;

          final categories = homeController.categoryList;

          // Show 6 shimmer items while loading.
          final int itemCount = isLoading ? 6 : categories.length;

          if (!isLoading && categories.isEmpty) {
            return const Center(
              child: Text("No categories found"),
            );
          }

          return GridView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: itemCount,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
            ),
            itemBuilder: (context, index) {
              // Get category safely.
              final CategoryModel category =
                  isLoading ? CategoryModel() : categories[index];

              return CustomShimmer(
                isLoading: isLoading,
                child: CategoryCardWidget(
                  category: category,
                ),
              );
            },
          );
        },
      ),
    );
  }
}
