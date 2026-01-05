import 'package:flutter/material.dart';
import 'package:v3_climatica_app/presentation/shared/widgets/app_page_widget.dart';

class LibraryPestScreen extends StatefulWidget {
  const LibraryPestScreen({super.key});

  @override
  LibraryPestScreenState createState() => LibraryPestScreenState();
}

class LibraryPestScreenState extends State<LibraryPestScreen> {
  @override
  void initState() {
    super.initState();
  }

  @override
  void dispose() {
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AppPageWidget(
      showAppBar: true,
      appBarTitle: 'Pest Screen',
      padding: EdgeInsets.zero,
      scroll: false,
      child: Center(child: Text('Library Pest Screen Content')),
    );
  }
}
