import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:intl/intl.dart';
import 'package:o2click/colors.dart';
import 'package:o2click/transactionModule/providers/transaction_provider.dart';
import 'package:provider/provider.dart';

import '../../authModule/providers/authProvider.dart';
import '../../commonFunctions.dart';
import '../../commonWidgets/custom_appbar.dart';
import '../models/transaction_model.dart';

class TransactionDetailScreen extends StatefulWidget {
  final String t_id;

  const TransactionDetailScreen({Key? key, required this.t_id})
      : super(key: key);

  @override
  _TransactionDetailScreenState createState() =>
      _TransactionDetailScreenState();
}

class _TransactionDetailScreenState extends State<TransactionDetailScreen> {
  double dH = 0.0;
  double dW = 0.0;
  double textScale = 0.0;
  Map language = {};

  TextStyle headerStyle([Color? color]) =>
      Theme.of(context).textTheme.headline1!.copyWith(
            fontWeight: FontWeight.w500,
            fontSize: textScale * 15,
            color: color == null ? greyTextColor : color,
          );

  TextStyle fadedHeaderStyle() =>
      Theme.of(context).textTheme.headline1!.copyWith(
            fontWeight: FontWeight.w500,
            fontSize: textScale * 12,
            color: Color(0xFFACACB4),
          );

  svgIcon(String asset) => Container(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: Color(0xFFFFF0E5),
        ),
        padding: EdgeInsets.all(dW * 0.02),
        child: Center(
          child: SvgPicture.asset(
            'assets/svgIcons/transactionScreen/${asset}.svg',
            height: dW * 0.05,
          ),
        ),
      );

  paidByRow(String paidBy, String svg, num amount) => Padding(
        padding: EdgeInsets.only(top: dW * 0.03),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                svgIcon(svg
                    // transaction.transactionMedium == 'Wallet'
                    //   ? 'wallet'
                    //   : 'bank'
                    ),
                SizedBox(width: dW * 0.03),
                Text(
                  paidBy,
                  // transaction.transactionMedium == 'Wallet'
                  //     ? 'Wallet'
                  //     : 'Bank Account',
                  style: headerStyle(Color(0xFF5E5E5E)),
                )
              ],
            ),
            Spacer(),
            Text(
              '\u20B9 ' + convertAmountString(amount.toDouble()),
              style: Theme.of(context).textTheme.headline1!.copyWith(
                    fontSize: textScale * 15,
                    fontWeight: FontWeight.w500,
                    color: greyTextColor,
                  ),
            )
          ],
        ),
      );

  @override
  Widget build(BuildContext context) {
    dH = MediaQuery.of(context).size.height;
    dW = MediaQuery.of(context).size.width;
    textScale = MediaQuery.of(context).textScaleFactor;
    language = Provider.of<AuthProvider>(context).selectedLanguage;

    final Transaction transaction = Provider.of<TransactionProvider>(context)
        .transactions
        .firstWhere((t) => t.id == widget.t_id);

    return Scaffold(
      appBar: CustomAppBar(
        title: '',
        deviceWidth: dW,
        elevation: 1.0,
      ),
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Container(
          child: SingleChildScrollView(
            padding: EdgeInsets.symmetric(horizontal: dW * 0.04),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Card(
                  margin: EdgeInsets.only(top: dW * 0.07),
                  child: Container(
                      width: dW,
                      padding: EdgeInsets.only(
                        top: dW * 0.04,
                        bottom: dW * 0.04,
                        left: dW * 0.035,
                        right: dW * 0.035,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Container(
                                alignment: Alignment.centerLeft,
                                width: dW * 0.5,
                                child: FittedBox(
                                  fit: BoxFit.scaleDown,
                                  child: Text(
                                    getTransactionTitle(context, transaction),
                                    style: headerStyle(),
                                  ),
                                ),
                              ),
                              Container(
                                alignment: Alignment.centerRight,
                                width: dW * 0.3,
                                child: FittedBox(
                                  fit: BoxFit.scaleDown,
                                  child: Text(
                                    // (transaction.transactionType == 'Credit'
                                    //         ? '+ '
                                    //         : '- ') +
                                    '\u20B9 ' +
                                        convertAmountString(
                                            transaction.totalAmount.toDouble()),
                                    textAlign: TextAlign.right,
                                    style: Theme.of(context)
                                        .textTheme
                                        .headline1!
                                        .copyWith(
                                            fontWeight: FontWeight.w600,
                                            fontSize: textScale * 18,
                                            color:
                                                transaction.transactionType ==
                                                        'Credit'
                                                    ? creditColor
                                                    : greyTextColor),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          Padding(
                            padding: EdgeInsets.only(top: dW * 0.025),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.start,
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                Text(
                                  DateFormat('dd-MM-yyyy')
                                      .format(transaction.createdAt),
                                  style: Theme.of(context)
                                      .textTheme
                                      .headline1!
                                      .copyWith(
                                        fontSize: textScale * 12,
                                        fontWeight: FontWeight.w400,
                                        color: greyTextColor,
                                      ),
                                ),
                                Padding(
                                  padding: EdgeInsets.symmetric(
                                      horizontal: dW * 0.025),
                                  child: Icon(
                                    Icons.circle,
                                    size: dW * 0.013,
                                    color: Color(0xFFACACB4),
                                  ),
                                ),
                                Text(
                                  DateFormat('hh : mm a')
                                      .format(transaction.createdAt),
                                  style: Theme.of(context)
                                      .textTheme
                                      .headline1!
                                      .copyWith(
                                        fontSize: textScale * 10,
                                        fontWeight: FontWeight.w400,
                                        color: greyTextColor,
                                      ),
                                ),
                              ],
                            ),
                          ),
                          Padding(
                            padding: EdgeInsets.only(
                              top: dW * 0.03,
                              bottom: dW * 0.027,
                            ),
                            child: Divider(
                              thickness: 1.2,
                              color: Color(0xFFD9D9D9),
                            ),
                          ),
                          Text(
                            language['paymentDetails'],
                            style: headerStyle(),
                          ),
                          Padding(
                            padding: EdgeInsets.only(
                              top: dW * 0.03,
                              bottom: dW * 0.01,
                            ),
                            child: Text(
                              language['transaction'] + ' ID',
                              style: fadedHeaderStyle(),
                            ),
                          ),
                          Text(
                            '#' +
                                transaction.id
                                    .substring(transaction.id.length - 7,
                                        transaction.id.length)
                                    .toUpperCase(),
                            style: headerStyle(Color(0xFF5E5E5E)),
                          ),
                          Padding(
                            padding: EdgeInsets.only(
                              top: dW * 0.04,
                              // bottom: dW * 0.02,
                            ),
                            child: Text(
                                transaction.transactionType == 'Debit'
                                    ? language['debitedFrom']
                                    : language['creditedTo'],
                                style: fadedHeaderStyle()),
                          ),
                          if (transaction.transactionMedium == 'Hybrid' ||
                              transaction.transactionMedium == 'Wallet')
                            paidByRow(language['wallet'], 'wallet',
                                transaction.walletAmount),
                          if (transaction.transactionMedium == 'Hybrid' ||
                              transaction.transactionMedium == 'Cash')
                            paidByRow(language['bankAccount'], 'bank',
                                transaction.cashAmount),
                        ],
                      )),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
