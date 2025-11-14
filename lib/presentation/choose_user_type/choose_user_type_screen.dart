import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/svg.dart';
import 'package:provider/provider.dart';
import 'package:v3_climatica_app/core/constants/app_assets.dart';
import 'package:v3_climatica_app/l10n/app_localizations.dart';
import 'package:v3_climatica_app/locator.dart';
import 'package:v3_climatica_app/presentation/choose_user_type/choose_user_type_provider.dart';
import 'package:v3_climatica_app/presentation/main_screen.dart';
import 'package:v3_climatica_app/theme/app_colors.dart';

class ChooseUserTypeScreen extends StatefulWidget {
  const ChooseUserTypeScreen({super.key});

  @override
  State<ChooseUserTypeScreen> createState() => _ChooseUserTypeScreenState();
}

class _ChooseUserTypeScreenState extends State<ChooseUserTypeScreen> {
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final textTheme = theme.textTheme;
    final provider = locator<ChooseUserTypeProvider>();

    return Scaffold(
      body: ListView(
        padding: EdgeInsets.fromLTRB(15, 60, 15, 0),
        children: [
          SvgPicture.asset(AppSvg.bannerApp, width: 240),

          SizedBox(height: 20),

          Padding(
            padding: EdgeInsets.symmetric(horizontal: 45.0),
            child: Text(
              '¡Mantén tus cultivos seguros y saludables con nuestra aplicación!',
              textAlign: TextAlign.center,
              style: textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
                color: colorScheme.primary,
              ),
            ),
          ),
          Padding(
            padding: EdgeInsets.only(top: 25, bottom: 8),
            child: Text(
              'Selecciona la opcion con la cual te identificas:',
              textAlign: TextAlign.start,
              style: textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.bold,
                color: colorScheme.primary,
              ),
            ),
          ),

          for (var userType in provider.userTypes) ...{
            InkWell(
              onTap: () {
                Navigator.of(context).pushAndRemoveUntil(
                  MaterialPageRoute(builder: (context) => MainScreen()),
                  (Route<dynamic> route) => false,
                );
              },
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.grey[100],
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: colorScheme.primary, width: 2),
                ),
                padding: EdgeInsets.all(15),
                child: Row(
                  children: [
                    Expanded(
                      child: Image.asset(
                        userType.imageUrl,
                        fit: BoxFit.fitWidth,
                        height: 160,
                      ),
                    ),

                    Expanded(
                      child: Padding(
                        padding: EdgeInsets.only(left: 8.0),
                        child: Container(
                          padding: EdgeInsets.only(
                            left: 8,
                            top: 10,
                            bottom: 20,
                          ),
                          decoration: BoxDecoration(
                            border: Border(
                              left: BorderSide(
                                color: colorScheme.primary,
                                width: 5,
                              ),
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                userType.type,
                                textAlign: TextAlign.start,
                                style: textTheme.titleLarge?.copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: colorScheme.primary,
                                ),
                              ),

                              Text(
                                userType.description,
                                textAlign: TextAlign.start,
                                style: textTheme.bodySmall?.copyWith(
                                  fontWeight: FontWeight.w600,
                                  color: Colors.grey[500],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            SizedBox(height: 10),
          },

          SizedBox(height: 20),

          Text(
            'Si tienes algún problema o necesitas ayuda, ponte en contacto con nosotros a través de la sección de ayuda dentro del perfil de la aplicación despues de registrarte.',
            textAlign: TextAlign.center,
            style: textTheme.bodySmall?.copyWith(
              fontWeight: FontWeight.bold,
              color: Colors.blueGrey,
            ),
          ),

          Padding(
            padding: const EdgeInsets.only(top: 100),
            child: RichText(
              textAlign: TextAlign.center,
              text: TextSpan(
                style: textTheme.bodySmall?.copyWith(
                  fontWeight: FontWeight.normal,
                  color: AppColors.muted,
                ),
                children: [
                  TextSpan(text: 'Al ingresar o registrarte aceptas las '),
                  TextSpan(
                    text: 'políticas y condiciones de uso y legal.',
                    style: TextStyle(
                      color: Colors.orange,
                      fontWeight: FontWeight.bold,
                      decoration: TextDecoration.underline,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
