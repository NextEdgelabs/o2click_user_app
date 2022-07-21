import 'package:flutter/material.dart';

import '../homeModule/models/promotional_banner_model.dart';

class Banners extends StatelessWidget {
  final PromotionalBanner banner;
  const Banners({Key? key, required this.banner}) : super(key: key);

  checkAndNavigateBanner(BuildContext context) {
    switch (banner.route) {
      case 'Upload':
        break;
      default:
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => checkAndNavigateBanner(context),
      child: Container(
        // padding: EdgeInsets.symmetric(
        //     horizontal: MediaQuery.of(context).size.width * 0.03),
        margin: EdgeInsets.symmetric(horizontal: 1),
        width: double.infinity,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(6),
          child: banner.banner == ''
              ? Image.asset('assets/placeholders/placeholder.jpg',
                  fit: BoxFit.fill)
              : FadeInImage(
                  placeholder:
                      AssetImage('assets/placeholders/placeholder.jpg'),
                  image: NetworkImage(
                    banner.banner,
                  ),
                  fit: BoxFit.fill,
                ),
        ),
      ),
    );
  }
}
