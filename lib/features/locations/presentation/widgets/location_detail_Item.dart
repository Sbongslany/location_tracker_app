import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

class LocationDetailItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final bool isUpdating;

  const LocationDetailItem({
    required this.icon,
    required this.label,
    required this.value,
    this.isUpdating = false,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Icon(icon, size: 20, color: isUpdating ? Colors.green : Colors.grey[600]),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: Colors.grey[600],
                  ),
                ),
                const SizedBox(height: 2),
                AnimatedDefaultTextStyle(
                  duration: const Duration(milliseconds: 300),
                  style: Theme.of(context).textTheme.bodyLarge!.copyWith(
                    color: isUpdating ? Colors.green : Colors.black,
                  ),
                  child: Text(value),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}