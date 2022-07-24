import 'package:flutter/material.dart';

class BottomSheetHolder extends StatelessWidget {
  const BottomSheetHolder({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final dW = MediaQuery.of(context).size.width;
    return Column(
      children: [
        SizedBox(height: dW * 0.03),
        Container(
          width: dW * 0.15,
          height: 5,
          decoration: BoxDecoration(
              color: Theme.of(context).primaryColor,
              borderRadius: BorderRadius.circular(5)),
        ),
        SizedBox(height: dW * 0.05),
      ],
    );
  }
}
