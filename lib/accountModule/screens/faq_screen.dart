import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:o2click/common_widgets.dart';
import 'package:o2click/fontSizes.dart';
import 'package:o2click/navigation/navigators.dart';
import 'package:o2click/navigation/routes.dart';
import 'package:provider/provider.dart';

import '../../authModule/providers/authProvider.dart';

class FAQQuestion {
  final String question;
  final String answer;

  FAQQuestion({
    required this.question,
    required this.answer,
  });
}

class FAQScreen extends StatefulWidget {
  const FAQScreen({Key? key}) : super(key: key);

  @override
  State<FAQScreen> createState() => _FAQScreenState();
}

class _FAQScreenState extends State<FAQScreen> {
  double dW = 0.0;
  double dH = 0.0;
  double tS = 0.0;
  Map language = {};

  List<FAQQuestion> aboutUsQuestions = [
    FAQQuestion(
        question: 'What is O2 Clicks?',
        answer:
            "O2 click app is where user can book any services like consultation, follow up, Task, File RTI, Document Submission and from there you’ll get answer to your query."),
    FAQQuestion(
        question: 'What are the services offered by O2 Clicks?',
        answer:
            "O2 click app offers services like Consultation, Follow up, Task, File RTI and Document submission These type of services we offered."),
  ];
  List<FAQQuestion> accountQuestions = [
    FAQQuestion(
        question: 'How can I change my phone number?',
        answer:
            "On O2 click app go to more section and from there go to edit profile where you can change your phone number easily."),
    FAQQuestion(
        question: 'How can I change my email address?',
        answer:
            "On O2 click app go to more section and from there go to edit profile where you can change your email address easily."),
    FAQQuestion(
        question: 'From where can I change my address?',
        answer:
            "On O2 click app go to more section and from there go to manage address and there from you can set your address."),
  ];
  List<FAQQuestion> serviceQuestions = [
    FAQQuestion(
        question: 'How to book a service on O2 Click?',
        answer:
            "On O2 click app from home section you can dirrectly book service or you can tap on button section book service and from there you can book your service."),
    FAQQuestion(
        question: 'How to check status of ongoing service on O2 Click?',
        answer:
            "Generally you can see the status of ongoing service on home page form your service status or you can go to more section and from there go to service status where you can check status of ongoing and past service status."),
    FAQQuestion(
        question: 'Are my documents safe if I share with you?',
        answer:
            "Yes, your all documents are safe with us the employee who is working on your query is verified and professionals."),
    FAQQuestion(
        question: 'How would I recieve the final documents or receipt?',
        answer:
            "You will get the final documents or receipt once we complete your query or solve your query it will generally be delivered to your email address or you can download it from the complete section."),
    FAQQuestion(
        question: 'How can I provide feedback for any service availed?',
        answer:
            "You can provide feedback and ratings to any service after the completion of your service and in the more section go to the service status section and then go to the completed section from there you can give feedback and ratings."),
    FAQQuestion(
        question:
            'How can I contact the employee if I face any issue or have a query?',
        answer:
            "You can reach out to the employee if you have any doubt you can ask them from chat support section which is added below at the end of every service status section."),
  ];
  List<FAQQuestion> paymentQuestions = [
    FAQQuestion(
        question: 'What are the available payment options?',
        answer:
            "There are payment options availbale like upi, net banking, wallets, Cards and more"),
    FAQQuestion(
        question: 'Can I get refund if I cancel my service?',
        answer:
            "Yes, you can cancel service within 24 hours but you have to pay cancellation charges and the remaining amount will get refunded within 4-5 working days."),
  ];

  customQuestionTile({required FAQQuestion question, bool showDivider = true}) {
    return Column(
      children: [
        GestureDetector(
          onTap: () =>
              push(context, NamedRoute.faqAnswerScreen, arguments: question),
          child: Container(
            color: Colors.transparent,
            child: Padding(
              padding: EdgeInsets.symmetric(vertical: dW * 0.03),
              child: Row(children: [
                Expanded(
                  child: Container(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(question.question,
                            style: Theme.of(context)
                                .textTheme
                                .headline2!
                                .copyWith(
                                    color: Colors.black,
                                    fontWeight: FontWeight.w400,
                                    fontSize: tS * headline14,
                                    height: 2)),
                      ],
                    ),
                  ),
                ),
                SizedBox(width: dW * 0.02),
                SvgPicture.asset('assets/svgIcons/arrow_right.svg'),
              ]),
            ),
          ),
        ),
        if (showDivider)
          Divider(thickness: 1, color: Colors.grey.withOpacity(0.3))
      ],
    );
  }

  customFAQSection(
      {required String title, required List<FAQQuestion> questions}) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(title,
          style: Theme.of(context).textTheme.headline2!.copyWith(
                color: Colors.black,
                fontWeight: FontWeight.w600,
                fontSize: tS * headline16,
              )),
      Container(
        margin: EdgeInsets.only(top: dW * 0.02),
        padding:
            EdgeInsets.symmetric(horizontal: dW * 0.04, vertical: dW * 0.03),
        decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                offset: Offset(0, 2),
                spreadRadius: 0,
                blurRadius: 2,
                color: Colors.black12,
              )
            ]),
        child: Column(
          children: [
            ...questions.map((q) => customQuestionTile(
                question: q, showDivider: questions.last != q))
          ],
        ),
      ),
      SizedBox(height: dW * 0.12)
    ]);
  }

  @override
  Widget build(BuildContext context) {
    dH = MediaQuery.of(context).size.height;
    dW = MediaQuery.of(context).size.width;
    tS = MediaQuery.of(context).textScaleFactor;
    language = Provider.of<AuthProvider>(context).selectedLanguage;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: customAppBar(context: context, text: 'FAQs'),
      body: SingleChildScrollView(
          physics:
              BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics()),
          padding: EdgeInsets.symmetric(horizontal: dW * 0.04),
          child: Column(
            children: [
              Image.asset('assets/images/faq_screen_image.png',
                  width: dW * 0.7),
              Padding(
                padding: EdgeInsets.only(top: dW * 0.03, bottom: dW * 0.06),
                child: Text('How can we help you ?',
                    style: Theme.of(context).textTheme.headline2!.copyWith(
                          color: Colors.black,
                          fontWeight: FontWeight.w500,
                          fontSize: tS * headline18,
                        )),
              ),
              Row(
                children: [
                  Text(language['faqs'],
                      style: Theme.of(context).textTheme.headline2!.copyWith(
                            color: Colors.black,
                            fontWeight: FontWeight.w600,
                            fontSize: tS * headline18,
                          ))
                ],
              ),
              SizedBox(height: dW * 0.05),
              customFAQSection(
                  title: language['aboutUs'], questions: aboutUsQuestions),
              customFAQSection(
                  title: language['account'], questions: accountQuestions),
              customFAQSection(
                  title: 'serviceBooking', questions: serviceQuestions),
              customFAQSection(
                  title: language['payment'], questions: paymentQuestions),
            ],
          )),
    );
  }
}
