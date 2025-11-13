import 'package:flutter/material.dart';

enum UserType {
  producer,
  advisorOrPromoter
}

class ChooseUserTypeProvider extends ChangeNotifier {
  final formKey = GlobalKey<FormState>();
}