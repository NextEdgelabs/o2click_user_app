import 'package:flutter/material.dart';

class NotificationTile extends StatefulWidget {
  final String title;
  bool isViewed;
  final DateTime createdAt;

  NotificationTile({
    required this.title,
    required this.isViewed,
    required this.createdAt,
  });

  @override
  State<NotificationTile> createState() => _NotificationTileState();
}

class _NotificationTileState extends State<NotificationTile> {
  double dW = 0.0;

  @override
  Widget build(BuildContext context) {
    dW = MediaQuery.of(context).size.width;
    return Container(
      child: Row(),
    );
  }
}
