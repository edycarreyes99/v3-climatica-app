import 'package:flutter/material.dart';
import 'package:v3_climatica_app/locator.dart';
import 'package:v3_climatica_app/presentation/profile/profile_provider.dart';
import 'package:v3_climatica_app/presentation/profile/widgets/user_information.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  ProfileScreenState createState() => ProfileScreenState();
}

class ProfileScreenState extends State<ProfileScreen> {
  late final ProfileProvider provider;

  @override
  void initState() {
    super.initState();
    provider = locator<ProfileProvider>();
    provider.loadInitialData();
  }

  @override
  void dispose() {
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(body: ListView(children: const [UserInformation()]));
  }
}
