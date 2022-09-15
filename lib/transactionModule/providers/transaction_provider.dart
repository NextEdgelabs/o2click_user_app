import 'package:flutter/material.dart';
import '../../api.dart';
import '../../http_helper.dart';
import '../models/transaction_model.dart';

class TransactionProvider with ChangeNotifier {
//
  List<Transaction> _transactions = [];
  List<Transaction> get transactions => [..._transactions];

  fetchTransactionsByUserId(String accessToken) async {
    try {
      List<Transaction> fetchedTransactions = [];

      final url = '${webApi['domain']}${endPoint['fetchTransactionsByUserId']}';
      final response = await RemoteServices.httpRequest(
          method: 'POST', url: url, accessToken: accessToken);

      if (response['success'] && response['result'] != null) {
        fetchedTransactions = response['result']
            .map<Transaction>((t) => Transaction.jsonToTransaction(t))
            .toList();
      }

      _transactions = fetchedTransactions;
      notifyListeners();

      return response;
    } catch (e) {
      return {'success': false, 'message': 'Failed to fetch transactions'};
    }
  }
}
