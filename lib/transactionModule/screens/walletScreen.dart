import 'package:flutter/material.dart';
import 'package:o2click/authModule/model/userModel.dart';
import 'package:o2click/commonFunctions.dart';
import 'package:o2click/commonWidgets/circular_loader.dart';
import 'package:provider/provider.dart';
import '../../authModule/providers/authProvider.dart';
import '../../commonWidgets/custom_appbar.dart';
import '../models/transaction_model.dart';
import '../providers/transaction_provider.dart';
import '../widgets/transaction_list_tile.dart';

class WalletScreen extends StatefulWidget {
  const WalletScreen({Key? key}) : super(key: key);

  @override
  _WalletScreenState createState() => _WalletScreenState();
}

class _WalletScreenState extends State<WalletScreen> {
  double dH = 0.0;
  double dW = 0.0;
  double textScale = 0.0;
  bool isLoading = false;
  late UserModal user;
  Map language = {};

  init() async {
    setState(() {
      isLoading = true;
    });
    final AuthProvider authProvider =
        Provider.of<AuthProvider>(context, listen: false);
    user = authProvider.user;
    await authProvider.isUserExists(phone: user.phone);
    final response =
        await Provider.of<TransactionProvider>(context, listen: false)
            .fetchTransactionsByUserId(user.accessToken);
    if (!response['success']) {
      showSnackbar('Failed to fetch transactions', Colors.red);
    }
    setState(() {
      isLoading = false;
    });
  }

  @override
  void initState() {
    super.initState();
    init();
  }

  @override
  Widget build(BuildContext context) {
    dH = MediaQuery.of(context).size.height;
    dW = MediaQuery.of(context).size.width;
    textScale = MediaQuery.of(context).textScaleFactor;
    language = Provider.of<AuthProvider>(context).selectedLanguage;

    user = Provider.of<AuthProvider>(context).user;
    final List<Transaction> transactions =
        Provider.of<TransactionProvider>(context).transactions;

    return Scaffold(
      appBar: CustomAppBar(
        title: language['wallet'],
        deviceWidth: dW,
        elevation: 1.0,
      ),
      backgroundColor: Colors.white,
      body: SafeArea(
        child: isLoading
            ? Center(child: CircularLoader(android: dW * 0.07, iOS: 12))
            : Container(
                height: dH,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(height: dW * 0.05),
                    Card(
                      margin: EdgeInsets.symmetric(horizontal: dW * 0.04),
                      elevation: 1.7,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12)),
                      child: Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: dW * 0.05,
                          vertical: dW * 0.04,
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            SizedBox(
                              width: dW * 0.4,
                              child: Text(language['availableBalance'],
                                  style: Theme.of(context)
                                      .textTheme
                                      .headline3!
                                      .copyWith(
                                        fontWeight: FontWeight.w500,
                                        fontSize: textScale * 16,
                                        color: Color(0xFF3E3E3E),
                                      )),
                            ),
                            Container(
                              alignment: Alignment.centerRight,
                              width: dW * 0.3,
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Text(
                                    '\u20B9 ' +
                                        convertAmountString(
                                            user.walletBalance.toDouble()),
                                    textAlign: TextAlign.right,
                                    style: Theme.of(context)
                                        .textTheme
                                        .headline4!
                                        .copyWith(
                                          fontWeight: FontWeight.w600,
                                          fontSize: textScale * 24,
                                          color: Theme.of(context).primaryColor,
                                        )),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    // Card(
                    //   margin: EdgeInsets.only(top: dW * 0.05),
                    //   elevation: 1.7,
                    //   shape: RoundedRectangleBorder(
                    //       borderRadius: BorderRadius.circular(12)),
                    //   child: Padding(
                    //     padding: EdgeInsets.symmetric(
                    //       horizontal: dW * 0.05,
                    //       vertical: dW * 0.04,
                    //     ),
                    //     child: Column(
                    //       children: [
                    //         Text('Add money to wallet'),
                    //       ],
                    //     ),
                    // ),
                    // ),
                    if (transactions.isNotEmpty)
                      Padding(
                        padding: EdgeInsets.only(
                          top: dW * 0.075,
                          bottom: dW * 0.04,
                          left: dW * 0.04,
                          right: dW * 0.04,
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(language['transactionHistory'],
                                style: Theme.of(context)
                                    .textTheme
                                    .headline2!
                                    .copyWith(
                                      fontSize: textScale * 20,
                                      fontWeight: FontWeight.w500,
                                      color: Color(0xFF5E5E5E),
                                    )),
                          ],
                        ),
                      ),
                    if (transactions.isEmpty)
                      Padding(
                        padding: EdgeInsets.only(top: dW * 0.2),
                        child: Center(
                          child: Text(language['noTransactions'],
                              style: Theme.of(context)
                                  .textTheme
                                  .headline2!
                                  .copyWith(
                                    fontSize: textScale * 20,
                                    fontWeight: FontWeight.w500,
                                    color: Color(0xFF5E5E5E),
                                  )),
                        ),
                      ),
                    Expanded(
                        child: ListView.builder(
                      padding: EdgeInsets.symmetric(horizontal: dW * 0.04),
                      physics: BouncingScrollPhysics(),
                      itemCount: transactions.length,
                      itemBuilder: (context, i) => TransactionListTile(
                        transaction: transactions[i],
                        dW: dW,
                        tS: textScale,
                      ),
                    )),
                  ],
                ),
              ),
      ),
    );
  }
}
