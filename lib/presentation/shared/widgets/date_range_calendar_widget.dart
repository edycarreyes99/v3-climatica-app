import 'package:calendar_date_picker2/calendar_date_picker2.dart';
import 'package:flutter/material.dart';
import 'package:v3_climatica_app/theme/app_colors.dart';
import 'package:v3_climatica_app/theme/app_dimens.dart';
import 'package:v3_climatica_app/theme/app_text_styles.dart';

class DateRangeCalendarWidget extends StatefulWidget {
  final DateTimeRange? initialRange;
  final ValueChanged<DateTimeRange?> onRangeChanged;
  final bool readOnly;

  const DateRangeCalendarWidget({
    super.key,
    this.initialRange,
    required this.onRangeChanged,
    this.readOnly = false,
  });

  @override
  State<DateRangeCalendarWidget> createState() => _DateRangeCalendarWidgetState();
}

class _DateRangeCalendarWidgetState extends State<DateRangeCalendarWidget> {
  List<DateTime?> _value = [];
  DateTime? _displayedMonth;

  @override
  void initState() {
    super.initState();
    if (widget.initialRange != null) {
      _value = [widget.initialRange!.start, widget.initialRange!.end];
      _displayedMonth = widget.initialRange!.start;
    }
  }

  @override
  void didUpdateWidget(covariant DateRangeCalendarWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.initialRange != oldWidget.initialRange) {
      if (widget.initialRange != null) {
        _value = [widget.initialRange!.start, widget.initialRange!.end];
        _displayedMonth = widget.initialRange!.start;
      } else {
        _value = [];
        _displayedMonth = null;
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppDimens.radius),
      ),
      child: IgnorePointer(
        ignoring: widget.readOnly,
        child: CalendarDatePicker2(
          config: CalendarDatePicker2Config(
            calendarType: CalendarDatePicker2Type.range,
            selectedDayHighlightColor: AppColors.primary,
            weekdayLabelTextStyle: AppTextStyles.bodyMediumBold(),
            controlsTextStyle: AppTextStyles.bodyMediumBold(),
            dayTextStyle: AppTextStyles.bodyMedium(),
            selectedDayTextStyle:
                AppTextStyles.bodyMediumBold(color: AppColors.background),
            dayBorderRadius: BorderRadius.circular(AppDimens.radius),
          ),
          value: _value,
          displayedMonthDate: _displayedMonth,
          onDisplayedMonthChanged: (month) {
            setState(() {
              _displayedMonth = month;
            });
          },
          onValueChanged: (dates) {
            setState(() {
              _value = dates;
            });
            if (dates.length == 2) {
              widget.onRangeChanged(
                  DateTimeRange(start: dates[0], end: dates[1]));
            } else {
              widget.onRangeChanged(null);
            }
          },
        ),
      ),
    );
  }
}
