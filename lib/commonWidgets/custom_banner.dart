import 'package:flutter/material.dart';
import 'package:o2click/commonFunctions.dart';
import 'package:o2click/commonWidgets/raised_button.dart';
import 'package:url_launcher/url_launcher.dart';

import '../homeModule/models/promotional_banner_model.dart';
import '../navigation/navigators.dart';
import '../navigation/routes.dart';

class Banners extends StatelessWidget {
  final PromotionalBanner banner;
  const Banners({Key? key, required this.banner}) : super(key: key);

  checkAndNavigateBanner(BuildContext context) async {
    if (banner.path != '') {
      switch (banner.path) {
        case '/bookServices':
          push(context, NamedRoute.servicesScreen);
          break;
        default:
          break;
      }
    } else if (banner.link != '') {
      bool launched = await launch(banner.link, forceSafariVC: false);
      if (!launched) {
        showSnackbar('Failed to open link', Colors.red);
      }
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
          borderRadius: BorderRadius.circular(10),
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
