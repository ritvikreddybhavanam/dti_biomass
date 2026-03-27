import 'package:flutter/material.dart';

class MyDropdownButton extends StatelessWidget {
  final String? value;
  final ValueChanged<String?> onChanged;

  const MyDropdownButton({super.key, required this.value, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade400),
        color: Colors.white,
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: value,
          hint: const Text("Select Role", style: TextStyle(fontSize: 16)),
          items: const [
            DropdownMenuItem(
              value: "Buyer",
              child: Text("Buyer", style: TextStyle(fontSize: 16)),
            ),
            DropdownMenuItem(
              value: "Seller",
              child: Text("Seller", style: TextStyle(fontSize: 16)),
            ),
          ],
          onChanged: onChanged,
          icon: const Icon(Icons.arrow_drop_down),
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    );
  }
}
