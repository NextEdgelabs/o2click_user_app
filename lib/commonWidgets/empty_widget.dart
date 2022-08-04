import 'package:flutter/material.dart';

class EmptyWidget extends StatelessWidget {
  EmptyWidget({required this.imageAsset, required this.text});
  final String imageAsset;
  final String text;

  @override
  Widget build(BuildContext context) {
    final dW = MediaQuery.of(context).size.width;
    return Container(
      child: Column(children: [
        Image.asset(imageAsset, height: dW * 0.5),
        Padding(
          padding: EdgeInsets.only(
              left: dW * 0.06, right: dW * 0.06, top: dW * 0.04),
          child: Text(text,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.headline2!.copyWith(
                    color: Colors.black.withOpacity(0.7),
                    fontWeight: FontWeight.w400,
                    fontSize: MediaQuery.of(context).textScaleFactor * 16,
                  )),
        )
      ]),
    );
  }
}
