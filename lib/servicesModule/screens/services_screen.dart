import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:o2click/authModule/providers/authProvider.dart';
import 'package:o2click/commonFunctions.dart';
import 'package:o2click/commonWidgets/circular_loader.dart';
import 'package:o2click/navigation/arguments.dart';
import 'package:o2click/navigation/routes.dart';
import 'package:o2click/servicesModule/models/service_model.dart';
import 'package:provider/provider.dart';

import '../../fontSizes.dart';
import '../../navigation/navigators.dart';
import '../providers/service_provider.dart';

class ServicesScreen extends StatefulWidget {
  const ServicesScreen({Key? key}) : super(key: key);

  @override
  State<ServicesScreen> createState() => _ServicesScreenState();
}

class _ServicesScreenState extends State<ServicesScreen> {
  double dH = 0.0;
  double dW = 0.0;
  double tS = 0.0;
  bool isFetching = false;
  List<Service> services = [];

  customServiceTile(Service service) {
    return GestureDetector(
      onTap: () => push(context, NamedRoute.createServiceRequestScreen,
          arguments: CreateWorkOrderScreenArguments(service: service)),
      child: Container(
        width: dW,
        margin: EdgeInsets.only(bottom: dW * 0.04),
        padding:
            EdgeInsets.symmetric(horizontal: dW * 0.04, vertical: dW * 0.03),
        decoration: BoxDecoration(
            color: Colors.white,
            border: Border.all(width: 1, color: Colors.grey.withOpacity(0.12)),
            borderRadius: BorderRadius.circular(10),
            boxShadow: [
              BoxShadow(
                  offset: Offset(0, 6),
                  color: Colors.grey.withOpacity(0.25),
                  spreadRadius: 2,
                  blurRadius: 5)
            ]),
        child: Row(
          children: [
            Container(
                height: dW * 0.14,
                width: dW * 0.14,
                decoration: BoxDecoration(shape: BoxShape.circle),
                child: service.imageUrl != ''
                    ? ClipRRect(
                        borderRadius: BorderRadius.circular(100),
                        child:
                            Image.network(service.imageUrl, fit: BoxFit.cover),
                      )
                    : ClipRRect(
                        borderRadius: BorderRadius.circular(100),
                        child: Image.asset(
                            'assets/placeholders/placeholder.jpg',
                            fit: BoxFit.cover),
                      )),
            Padding(
              padding: EdgeInsets.only(left: dW * 0.04),
              child: Text(service.name,
                  style: Theme.of(context).textTheme.headline2!.copyWith(
                        color: Colors.black,
                        fontWeight: FontWeight.w500,
                        fontSize: tS * 17,
                      )),
            ),
            Spacer(),
            SvgPicture.asset(
              'assets/svgIcons/forward_arrow_long.svg',
              color: Theme.of(context).primaryColor,
              height: dW * 0.025,
            )
          ],
        ),
      ),
    );
  }

  fetchAllServices() async {
    setState(() {
      isFetching = true;
    });
    final user = Provider.of<AuthProvider>(context, listen: false).user;
    final serviceBody = {};
    final response = await Provider.of<ServiceProvider>(context, listen: false)
        .fetchAllServices(
            serviceBody: serviceBody, accessToken: user.accessToken);
    if (response['success']) {
    } else {
      showSnackbar(response['message'], Colors.red);
    }
    setState(() {
      isFetching = false;
    });
  }

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    fetchAllServices();
  }

  @override
  Widget build(BuildContext context) {
    dH = MediaQuery.of(context).size.height;
    dW = MediaQuery.of(context).size.width;
    tS = MediaQuery.of(context).textScaleFactor;
    final language = Provider.of<AuthProvider>(context).selectedLanguage;
    services = Provider.of<ServiceProvider>(context).services;

    return Scaffold(
        backgroundColor: Colors.white,
        appBar: AppBar(
          elevation: 0.2,
          title: Text(language['services'],
              style: Theme.of(context).textTheme.headline2!.copyWith(
                    color: Colors.black,
                    fontWeight: FontWeight.w600,
                    fontSize: tS * 17,
                  )),
          backgroundColor: Colors.white,
          foregroundColor: Colors.black,
        ),
        body: isFetching
            ? Center(child: CircularLoader(android: dW * 0.07, iOS: dW * 0.03))
            : services.isEmpty
                ? Center(
                    child: Text('No services available',
                        style: Theme.of(context).textTheme.headline2!.copyWith(
                              color: Colors.grey,
                              fontWeight: FontWeight.w500,
                              fontSize: tS * 15,
                            )),
                  )
                : SingleChildScrollView(
                    child: Padding(
                      padding: EdgeInsets.symmetric(horizontal: dW * 0.03),
                      child: Column(children: [
                        SizedBox(height: dW * 0.07),
                        ...services.map((service) => customServiceTile(service))
                      ]),
                    ),
                  ));
  }
}
