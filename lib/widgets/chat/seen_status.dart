import 'package:flutter/material.dart';

class SeenStatus extends StatelessWidget {
  const SeenStatus({
    super.key,
    required this.isSeen,
  });

  final bool isSeen;

  @override
  Widget build(BuildContext context) {
    if (!isSeen) {
      return const SizedBox.shrink();
    }

    return Padding(
      padding: const EdgeInsets.only(top: 4),
      child: Text(
        "Seen",
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: Theme.of(context).colorScheme.primary,
        ),
      ),
    );
  }
}