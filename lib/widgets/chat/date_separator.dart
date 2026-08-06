import 'package:flutter/material.dart';

class DateSeparator extends StatelessWidget {
  const DateSeparator({
    super.key,
    required this.date,
  });

  final DateTime date;

  String _formatDate() {
    const months = [
      "JAN",
      "FEB",
      "MAR",
      "APR",
      "MAY",
      "JUN",
      "JUL",
      "AUG",
      "SEP",
      "OCT",
      "NOV",
      "DEC",
    ];

    final String day = date.day.toString().padLeft(2, '0');

    return "$day ${months[date.month - 1]}";
  }

  String _formatTime() {
    final int hour = date.hour;
    final int minute = date.minute;

    final String period = hour >= 12 ? "PM" : "AM";

    final int displayHour =
        hour % 12 == 0 ? 12 : hour % 12;

    return "$displayHour:${minute.toString().padLeft(2, '0')} $period";
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 18),
      child: Center(
        child: Container(
          padding: const EdgeInsets.symmetric(
            horizontal: 12,
            vertical: 6,
          ),
          decoration: BoxDecoration(
            color: Theme.of(context)
                .colorScheme
                .secondary,
            borderRadius: BorderRadius.circular(50),
          ),
          child: Text(
            "${_formatDate()} AT ${_formatTime()}",
            style: TextStyle(
              color: Theme.of(context)
                  .colorScheme
                  .inversePrimary,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }
}