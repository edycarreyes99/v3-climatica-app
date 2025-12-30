import 'package:flutter/material.dart';
import 'package:v3_climatica_app/l10n/app_localizations.dart';
import 'package:v3_climatica_app/locator.dart';
import 'package:v3_climatica_app/presentation/library/library_provider.dart';
import 'package:v3_climatica_app/presentation/main/main_provider.dart';
import 'package:v3_climatica_app/presentation/shared/widgets/library_card_widget.dart';
import 'package:v3_climatica_app/theme/app_spacing.dart';

class CropDiseaseScreen extends StatefulWidget {
  const CropDiseaseScreen({super.key});

  @override
  State<CropDiseaseScreen> createState() => _CropDiseaseScreenState();
}

class _CropDiseaseScreenState extends State<CropDiseaseScreen> {
  late final LibraryProvider provider;
  late final MainProvider mainProvider;
  bool _isInit = true;

  @override
  void initState() {
    super.initState();
    provider = locator<LibraryProvider>();
    mainProvider = locator<MainProvider>();
    provider.addListener(_providerListener);

    _setupSearchCallback();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      provider.fetchInitialData();
    });
  }

  void _setupSearchCallback() {
    mainProvider.searchBarController.addListener(_onSearchChanged);
  }

  void _onSearchChanged() {
    provider.setSearchQuery(mainProvider.searchBarController.text);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_isInit) {
      final l10n = AppLocalizations.of(context)!;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          provider.setSearchBarHintText(l10n.libraryLivestockSearchLivestockDiseasesHintText);
        }
      });
      _isInit = false;
    }
  }

  @override
  void dispose() {
    mainProvider.searchBarController.removeListener(_onSearchChanged);
    provider.removeListener(_providerListener);
    super.dispose();
  }

  void _providerListener() {
    if (mounted) {
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;
    final l10n = AppLocalizations.of(context)!;

    if (provider.status == LibraryStateEnum.loadingInitialData ||
        provider.status == LibraryStateEnum.loading) {
      return const SizedBox(height: 200, child: Center(child: CircularProgressIndicator()));
    }

    final isProcessing = provider.status == LibraryStateEnum.processing;

    if (provider.diseases.isEmpty && !isProcessing) {
      return Padding(
        padding: const EdgeInsets.only(top: AppSpacing.md),
        child: Center(
          child: Text(l10n.itemsNotFound, style: textTheme.titleLarge, textAlign: TextAlign.center),
        ),
      );
    }

    final cards = provider.buildDiseaseCards(context);

    return Stack(
      children: [
        if (!isProcessing)
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            childAspectRatio: 0.75,
            children: cards.map((model) {
              return LibraryCardWidget(
                title: model.title,
                description: Text(model.description),
                imageUrl: model.imageUrl,
                isFavorite: model.isFavorite,
                onFavoriteToggle: () => model.upsertFavorite(model.id),
              );
            }).toList(),
          ),
        if (isProcessing)
          Container(
            color: Colors.white.withOpacity(0.5),
            child: const Center(child: CircularProgressIndicator()),
          ),
      ],
    );
  }
}
