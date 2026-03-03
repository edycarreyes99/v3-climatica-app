import 'package:flutter/material.dart';
import 'package:latlong2/latlong.dart';
import 'package:v3_climatica_app/theme/app_colors.dart';
import 'package:v3_climatica_app/theme/app_dimens.dart';
import 'package:v3_climatica_app/theme/app_spacing.dart';
import 'package:v3_climatica_app/theme/app_text_styles.dart';

class LocationFieldWidget extends FormField<LatLng> {
  LocationFieldWidget({
    super.key,
    required this.labelText,
    this.hintText,
    LatLng? value,
    required this.onPickLocation,
    this.onChanged,
    this.validator,
    this.enabled = true,
    this.decimals = 4,
  }) : super(
         initialValue: value,
         validator: validator,
         autovalidateMode: AutovalidateMode.onUserInteraction,
         builder: (FormFieldState<LatLng> state) {
           final hasValue = state.value != null;
           final text = hasValue
               ? '${state.value!.latitude.toStringAsFixed(decimals)}, '
                     '${state.value!.longitude.toStringAsFixed(decimals)}'
               : '';

           return Column(
             crossAxisAlignment: CrossAxisAlignment.start,
             children: [
               Text(labelText, style: AppTextStyles.bodyMediumBold()),
               const SizedBox(height: AppSpacing.textFieldLabelSpacing),

               InkWell(
                 onTap: enabled
                     ? () async {
                         final picked = await onPickLocation();
                         if (picked != null) {
                           state.didChange(picked);
                           onChanged?.call(picked);
                         }
                       }
                     : null,
                 borderRadius: BorderRadius.circular(AppDimens.radius),
                 child: InputDecorator(
                   isEmpty: !hasValue,
                   decoration: InputDecoration(
                     hintStyle: AppTextStyles.bodyMedium(),
                     hintText: hintText,
                     errorText: state.errorText,
                     counterText: '',
                     filled: true,
                     fillColor: AppColors.inputForeground,
                     contentPadding: const EdgeInsets.symmetric(
                       horizontal: 12,
                       vertical: 12,
                     ),
                     enabledBorder: OutlineInputBorder(
                       borderRadius: BorderRadius.circular(AppDimens.radius),
                       borderSide: BorderSide(
                         color: AppColors.primary.withValues(alpha: 0.5),
                         width: 1,
                       ),
                     ),
                     focusedBorder: OutlineInputBorder(
                       borderRadius: BorderRadius.circular(AppDimens.radius),
                       borderSide: const BorderSide(
                         color: AppColors.primary,
                         width: 2,
                       ),
                     ),
                     errorBorder: OutlineInputBorder(
                       borderRadius: BorderRadius.circular(AppDimens.radius),
                       borderSide: const BorderSide(
                         color: AppColors.error,
                         width: 1,
                       ),
                     ),
                     focusedErrorBorder: OutlineInputBorder(
                       borderRadius: BorderRadius.circular(AppDimens.radius),
                       borderSide: const BorderSide(
                         color: AppColors.error,
                         width: 2,
                       ),
                     ),
                   ),
                   child: !hasValue
                       ? const SizedBox.shrink()
                       : Row(
                           children: [
                             Expanded(
                               child: Text(
                                 text,
                                 style: AppTextStyles.bodyMedium(),
                                 overflow: TextOverflow.ellipsis,
                               ),
                             ),
                             const SizedBox(width: 8),
                             Icon(
                               Icons.location_on,
                               color: enabled
                                   ? AppColors.primary
                                   : AppColors.gray,
                             ),
                           ],
                         ),
                 ),
               ),

               if (state.hasError) const SizedBox(height: AppSpacing.xxs),
             ],
           );
         },
       );

  final String labelText;
  final String? hintText;
  final Future<LatLng?> Function() onPickLocation;
  final ValueChanged<LatLng?>? onChanged;
  final String? Function(LatLng?)? validator;
  final bool enabled;
  final int decimals;
}
