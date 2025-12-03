import 'package:flutter/material.dart';
import 'package:v3_climatica_app/l10n/app_localizations.dart';
import 'package:v3_climatica_app/locator.dart';
import 'package:v3_climatica_app/presentation/main/main_provider.dart';
import 'package:v3_climatica_app/presentation/meteoblue/climatica_map_screen.dart';
import 'package:v3_climatica_app/presentation/meteoblue/precipitacion_screen.dart';
import 'package:v3_climatica_app/presentation/shared/models/item_horizontal_model.dart';
import 'package:v3_climatica_app/presentation/shared/widgets/list_horizontal_widget.dart';
import 'package:v3_climatica_app/presentation/shared/widgets/tools_grid_widget.dart';
import 'package:v3_climatica_app/theme/app_spacing.dart';

class StartScreen extends StatefulWidget {
  const StartScreen({super.key});

  @override
  StartScreenState createState() => StartScreenState();
}

class StartScreenState extends State<StartScreen> {
  late final MainProvider mainProvider;

  @override
  void initState() {
    super.initState();
    mainProvider = locator<MainProvider>();
  }

  List<ItemHorizontalModel> buildInterestList(MainProvider provider) {
    final List<ItemHorizontalModel> items = [];

    items.addAll(
      provider.userCrop.map(
        (e) => ItemHorizontalModel(name: e.name, imageUrl: e.imageUrl),
      ),
    );
    items.addAll(
      provider.userPasture.map(
        (e) => ItemHorizontalModel(name: e.name, imageUrl: e.imageUrl),
      ),
    );
    items.addAll(
      provider.userLivestock.map(
        (e) => ItemHorizontalModel(name: e.name, imageUrl: e.imageUrl),
      ),
    );

    return items;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      body: SafeArea(
        child: AnimatedBuilder(
          animation: mainProvider,
          builder: (context, _) {
            final items = buildInterestList(mainProvider);

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: AppSpacing.sm),

                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.sm,
                  ),
                  child: Text(
                    l10n.startScreenMyCropsLiveStockPastureTitle,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),

                const SizedBox(height: 12),
                ListHorizontalWidget(items: items, onTap: (item) {}),

                const SizedBox(height: AppSpacing.sm),
                ToolsGridWidget(
                  services: mainProvider.serviceList,
                  onTap: (service) {


                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => MeteoblueScreen(lat: 12.102311103496753, lng: -86.25695127370912,),
                      ),
                    );
                  },
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
