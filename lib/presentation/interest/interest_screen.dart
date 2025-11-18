import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:v3_climatica_app/core/constants/app_assets.dart';
import 'package:v3_climatica_app/core/widgets/grouped_selector_widget.dart';
import 'package:v3_climatica_app/core/widgets/cached_image_widget.dart';
import 'package:v3_climatica_app/domain/models/crop_model.dart';
import 'package:v3_climatica_app/l10n/app_localizations.dart';
import 'package:v3_climatica_app/presentation/home_screen.dart';
import 'package:v3_climatica_app/presentation/main_screen.dart';
import 'package:v3_climatica_app/theme/app_colors.dart';
import 'package:v3_climatica_app/theme/app_spacing.dart';

class InterestScreen extends StatefulWidget {
  const InterestScreen({super.key});

  @override
  State<InterestScreen> createState() => _InterestScreenState();
}

class _InterestScreenState extends State<InterestScreen> {
  int currentIndex = 0;

  String cropQuery = "";
  String breedQuery = "";
  String pastureQuery = "";

  List<CropModel> selectedCrops = [];
  List<CropModel> selectedBreeds = [];
  List<CropModel> selectedPastures = [];

  //Data Value for example
  final List<CropModel> crops = [
    CropModel(cropId: 8, name: "Arroz", imageUrl: "https://farm.agroclimatica.com/vectors/ARROZ.svg"),
    CropModel(cropId: 21, name: "Ajo", imageUrl: "https://farm.agroclimatica.com/vectors/AJO.svg"),
    CropModel(cropId: 28, name: "Aguacate", imageUrl: "https://farm.agroclimatica.com/vectors/AGUACATE.svg"),
    CropModel(cropId: 61, name: "Apio", imageUrl: "https://farm.agroclimatica.com/vectors/APIO.svg"),
    CropModel(cropId: 17, name: "Maracuyá", imageUrl: "https://farm.agroclimatica.com/vectors/MARACUYA.svg"),
    CropModel(cropId: 18, name: "Melón", imageUrl: "https://farm.agroclimatica.com/vectors/MELON.svg"),
    CropModel(cropId: 66, name: "Frijol rojo", imageUrl: "https://farm.agroclimatica.com/vectors/FRIJOL ROJO.svg"),
    CropModel(cropId: 6, name: "Tomate", imageUrl: "https://farm.agroclimatica.com/vectors/icons8-tomato.svg"),
    CropModel(cropId: 9, name: "Banano", imageUrl: "https://farm.agroclimatica.com/vectors/BANANO.svg"),
  ];

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: Colors.white,

      body: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: AppSpacing.xxl),
            SvgPicture.asset(
              AppSvg.bannerApp,
              width: MediaQuery.of(context).size.width * 0.6,
            ),
            const SizedBox(height: 12),
            Text(
              l10n.phoneRegistrationTitle,
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
                color: theme.colorScheme.primary,
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  _tabButton(l10n.interestScreenCrops, 0),
                  const SizedBox(width: 8),
                  _tabButton(l10n.interestScreenCattleBreed, 1),
                  const SizedBox(width: 8),
                  _tabButton(l10n.interestScreenPasture, 2),
                ],
              ),
            ),

            const SizedBox(height: AppSpacing.md),

            Expanded(
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 250),
                child: _buildSection(currentIndex, l10n),
              ),
            ),

            Padding(
              padding: const EdgeInsets.all(16),
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size(double.infinity, 55),
                  backgroundColor: AppColors.primary,
                ),
                onPressed: () {
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(builder: (_) => MainScreen()),
                  );
                },
                child: Text(l10n.btnContinue),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _tabButton(String title, int index) {
    final bool active = currentIndex == index;

    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => currentIndex = index),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: active ? AppColors.primary : Colors.grey.shade200,
            borderRadius: BorderRadius.circular(12),
          ),
          alignment: Alignment.center,
          child: Text(
            title,
            style: TextStyle(
              color: active ? Colors.white : AppColors.muted,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSection(int index, AppLocalizations l10n) {
    switch (index) {
      case 0:
        return _buildTab(
          key: const ValueKey("crops"),
          hint: l10n.interestScreenSearchCrops,
          query: cropQuery,
          onQueryChanged: (v) => setState(() => cropQuery = v),
          list: crops,
          selected: selectedCrops,
          onChanged: (v) => setState(() => selectedCrops = v),
        );

      case 1:
        return _buildTab(
          key: const ValueKey("breeds"),
          hint: l10n.interestScreenSearchBreeds,
          query: breedQuery,
          onQueryChanged: (v) => setState(() => breedQuery = v),
          list: crops,
          selected: selectedBreeds,
          onChanged: (v) => setState(() => selectedBreeds = v),
        );

      case 2:
      default:
        return _buildTab(
          key: const ValueKey("pastures"),
          hint: l10n.interestScreenSearchPastures,
          query: pastureQuery,
          onQueryChanged: (v) => setState(() => pastureQuery = v),
          list: crops,
          selected: selectedPastures,
          onChanged: (v) => setState(() => selectedPastures = v),
        );
    }
  }

  Widget _buildTab({
    required Key key,
    required String hint,
    required String query,
    required Function(String) onQueryChanged,
    required List<CropModel> list,
    required List<CropModel> selected,
    required Function(List<CropModel>) onChanged,
  }) {
    return Container(
      key: key,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              decoration: InputDecoration(
                hintText: hint,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                prefixIcon: const Icon(Icons.search),
              ),
              onChanged: onQueryChanged,
            ),
          ),

          Expanded(
            child: SingleChildScrollView(
              child: GroupedSelectorWidget<CropModel>(
                items: list,
                searchText: query,
                multiSelect: true,
                initialSelected: selected,
                getId: (i) => i.cropId.toString(),
                getName: (i) => i.name,
                getImage: (i) => CachedImageWidget(
                  path: i.imageUrl,
                  width: 60,
                  height: 60,
                  borderRadius: BorderRadius.circular(40),
                ),
                onSelectionChanged: onChanged,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
