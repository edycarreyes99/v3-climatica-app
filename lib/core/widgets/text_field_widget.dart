import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/svg.dart';
import 'package:v3_climatica_app/core/constants/app_assets.dart';

class ClimaticaTextFieldWidget extends FormField<String> {
  final String labelText;
  final String? hintText;
  final FocusNode? focusNode;
  final bool obscureText;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final VoidCallback? onEditingComplete;
  final ValueChanged<String>? onSubmitted;
  final int? maxLength;
  final int maxLines;
  final int? minLines;
  final bool readOnly;
  final VoidCallback? onTap;
  final TextStyle? textLabelStyle;
  final double spacing;
  final List<TextInputFormatter>? inputFormatters;
  final bool showMaxString;

  ClimaticaTextFieldWidget({
    super.key,
    super.initialValue,
    super.validator,
    super.enabled,
    required TextEditingController controller,
    ValueChanged<String>? onChanged,
    required this.labelText,
    this.hintText,
    this.focusNode,
    this.obscureText = false,
    this.keyboardType,
    this.textInputAction,
    this.onEditingComplete,
    this.onSubmitted,
    this.maxLength,
    this.maxLines = 1,
    this.minLines,
    this.readOnly = false,
    this.onTap,
    this.textLabelStyle,
    this.spacing = 6,
    this.inputFormatters,
    this.showMaxString = true,
  }) : super(
         autovalidateMode: AutovalidateMode.onUserInteraction,
         builder: (FormFieldState<String> state) {
           return Builder(
             builder: (context) {
               final theme = Theme.of(context);
               return Column(
                 mainAxisAlignment: MainAxisAlignment.center,
                 crossAxisAlignment: CrossAxisAlignment.start,
                 children: [
                   Text(
                     labelText,
                     style:
                         textLabelStyle ??
                         theme.textTheme.titleMedium?.copyWith(
                           color: theme.primaryColor,
                         ),
                   ),
                   SizedBox(height: spacing),
                   TextField(
                     controller: controller,
                     focusNode: focusNode,
                     keyboardType: keyboardType,
                     textInputAction: textInputAction,
                     obscureText: obscureText,
                     onEditingComplete: onEditingComplete,
                     onSubmitted: onSubmitted,
                     maxLength: maxLength,
                     maxLines: maxLines,
                     minLines: minLines,
                     readOnly: readOnly,
                     inputFormatters: inputFormatters,
                     onTap: onTap,
                     enabled: enabled,
                     decoration: InputDecoration(
                       hintText: hintText,
                       errorText: state.errorText,
                       contentPadding: const EdgeInsets.symmetric(
                         horizontal: 10,
                         vertical: 10,
                       ),
                       enabledBorder: OutlineInputBorder(
                         borderRadius: BorderRadius.circular(15),
                         borderSide: BorderSide(
                           color: theme.primaryColor,
                           width: 1,
                         ),
                       ),
                       border: OutlineInputBorder(
                         borderRadius: BorderRadius.circular(15),
                         borderSide: BorderSide(color: theme.primaryColor),
                       ),
                       suffixIcon: controller.text.isNotEmpty
                           ? IconButton(
                               icon: const Icon(
                                 Icons.clear,
                                 color: Colors.grey,
                               ),
                               onPressed: () {
                                 controller.clear();
                                 state.didChange('');
                                 onChanged?.call('');
                               },
                             )
                           : Padding(
                               padding: const EdgeInsets.all(10),
                               child: SvgPicture.asset(
                                 AppSvg.edit,
                                 color: theme.primaryColor,
                               ),
                             ),
                       counterText: '',
                     ),
                     onChanged: (value) {
                       state.didChange(value);
                       onChanged?.call(value);
                     },
                   ),
                   if (maxLength != null && showMaxString)
                     Padding(
                       padding: const EdgeInsets.only(left: 15, top: 5),
                       child: Text(
                         'Max: $maxLength',
                         style: theme.textTheme.bodySmall?.copyWith(
                           color: Colors.grey[600],
                         ),
                       ),
                     ),
                 ],
               );
             },
           );
         },
       );
}
