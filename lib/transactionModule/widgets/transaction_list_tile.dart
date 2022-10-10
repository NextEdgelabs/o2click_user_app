import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:intl/intl.dart';
import 'package:o2click/authModule/providers/authProvider.dart';
import 'package:o2click/commonFunctions.dart';
import 'package:o2click/navigation/navigators.dart';
import 'package:o2click/navigation/routes.dart';
import 'package:provider/provider.dart';

import '../../colors.dart';
import '../models/transaction_model.dart';

class TransactionListTile extends StatelessWidget {
  final Transaction transaction;
  final double dW;
  final double tS;
  const TransactionListTile({
    Key? key,
    required this.transaction,
    required this.dW,
    required this.tS,
  }) : super(key: key);

  metaStyle(BuildContext context) =>
      Theme.of(context).textTheme.headline1!.copyWith(
            fontSize: tS * 10,
            fontWeight: FontWeight.w400,
            color: greyTextColor,
          );

  svgIcon(String asset) => Container(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: Color(0xFFFFF0E5),
        ),
        margin: EdgeInsets.only(left: dW * 0.02),
        padding: EdgeInsets.all(dW * 0.01),
        child: Center(
          child: SvgPicture.asset(
              'assets/svgIcons/transactionScreen/${asset}.svg'),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final language = Provider.of<AuthProvider>(context).selectedLanguage;

    return GestureDetector(
      onTap: () => push(
        context,
        NamedRoute.transactionDetailScreen,
        arguments: transaction.id,
      ),
      child: Container(
          decoration: BoxDecoration(
              border: Border(
                  bottom: BorderSide(color: Color(0xFFD9D9D9), width: 1))),
          padding: EdgeInsets.only(
            top: dW * 0.035,
            bottom: dW * 0.025,
          ),
          child: Column(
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
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.headline1!.copyWith(
                              fontWeight: FontWeight.w400,
                              fontSize: tS * 14,
                              color: greyTextColor,
                            ),
                      ),
                    ),
                  ),
                  Container(
                    alignment: Alignment.centerRight,
                    width: dW * 0.3,
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        (transaction.transactionType == 'Credit'
                                ? '+ '
                                : '- ') +
                            '\u20B9 ' +
                            convertAmountString(
                                transaction.totalAmount.toDouble()),
                        textAlign: TextAlign.right,
                        style: Theme.of(context).textTheme.headline1!.copyWith(
                            fontWeight: FontWeight.w600,
                            fontSize: tS * 15,
                            color: transaction.transactionType == 'Credit'
                                ? creditColor
                                : greyTextColor),
                      ),
                    ),
                  ),
                ],
              ),
              Padding(
                padding: EdgeInsets.only(top: dW * 0.02),
                child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.start,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Text(
                            DateFormat('dd-MM-yyyy')
                                .format(transaction.createdAt),
                            style: metaStyle(context),
                          ),
                          Padding(
                            padding:
                                EdgeInsets.symmetric(horizontal: dW * 0.025),
                            child: Icon(
                              Icons.circle,
                              size: dW * 0.013,
                              color: Color(0xFFACACB4),
                            ),
                          ),
                          Text(
                            DateFormat('hh : mm a')
                                .format(transaction.createdAt),
                            style: metaStyle(context),
                          ),
                        ],
                      ),
                      Row(mainAxisAlignment: MainAxisAlignment.end, children: [
                        Text(
                          transaction.transactionType == 'Credit'
                              ? language['creditedTo']
                              : language['debitedFrom'],
                          style: metaStyle(context),
                        ),
                        if (transaction.transactionMedium == 'Wallet' ||
                            transaction.transactionMedium == 'Hybrid')
                          svgIcon('wallet'),
                        if (transaction.transactionMedium == 'Cash' ||
                            transaction.transactionMedium == 'Hybrid')
                          svgIcon('bank'),
                      ]),
                    ]),
              )
            ],
          )),
    );
  }
}
