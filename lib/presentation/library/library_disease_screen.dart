import 'package:flutter/material.dart';
import 'package:v3_climatica_app/presentation/shared/widgets/app_page_widget.dart';

class LibraryDiseaseScreen extends StatefulWidget {
  const LibraryDiseaseScreen({super.key});

  @override
  LibraryDiseaseScreenState createState() => LibraryDiseaseScreenState();
}

class LibraryDiseaseScreenState extends State<LibraryDiseaseScreen> {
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
      appBarTitle: 'Disease Screen',
      padding: EdgeInsets.zero,
      scroll: false,
      child: Center(child: Text('Library Disease Screen Content')),
    );
  }
}
