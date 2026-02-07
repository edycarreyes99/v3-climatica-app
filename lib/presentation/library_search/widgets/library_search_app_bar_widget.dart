import 'package:flutter/material.dart';
import 'package:v3_climatica_app/theme/app_colors.dart';
import 'package:v3_climatica_app/theme/app_dimens.dart';
import 'package:v3_climatica_app/theme/app_text_styles.dart';

class LibrarySearchAppBarWidget extends StatelessWidget
    implements PreferredSizeWidget {
  final String hintText;
  final TextEditingController controller;
  final FocusNode focusNode;
  final ValueChanged<String> onChanged;
  final VoidCallback onBackAction;

  const LibrarySearchAppBarWidget({
    super.key,
    required this.hintText,
    required this.controller,
    required this.focusNode,
    required this.onChanged,
    required this.onBackAction,
  });

  @override
  Size get preferredSize => const Size.fromHeight(64);

  @override
  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: Container(
        padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
        color: Theme.of(context).scaffoldBackgroundColor,
        child: Container(
          height: 46,
          padding: const EdgeInsets.symmetric(horizontal: 0),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(AppDimens.radius),
            border: Border.all(color: Colors.black12, width: 1),
          ),
          child: Row(
            children: [
              IconButton(
                icon: const Icon(Icons.arrow_back, size: AppDimens.iconSize),
                onPressed: onBackAction,
                color: AppColors.primary,
              ),
              Expanded(
                child: TextField(
                  controller: controller,
                  focusNode: focusNode,
                  onChanged: onChanged,
                  textAlignVertical: TextAlignVertical.center,
                  decoration: InputDecoration(
                    hintText: hintText,
                    hintStyle: AppTextStyles.bodyMedium(),
                    fillColor: Colors.white,
                    border: InputBorder.none,
                    isDense: true,
                    contentPadding: EdgeInsets.zero,
                  ),
                ),
              ),

              if (controller.text.isNotEmpty)
                InkWell(
                  onTap: () {
                    controller.clear();
                    onChanged('');
                    FocusScope.of(context).unfocus();
                  },
                  borderRadius: BorderRadius.circular(AppDimens.radius),
                  child: const Padding(
                    padding: EdgeInsets.only(right: AppDimens.paddingBody),
                    child: Icon(
                      Icons.close,
                      size: AppDimens.iconSize,
                      color: AppColors.primary,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
