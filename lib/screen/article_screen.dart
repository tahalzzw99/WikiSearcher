import 'package:flutter/material.dart';
import 'package:flutter_html/flutter_html.dart';

class ArticleScreen extends StatelessWidget {
  const ArticleScreen({super.key, required this.article, required this.title});
  final String article;
  final String title;

  //==================== Check if text is arabic ======================
  bool isArabic(String text) {
    final arabic = RegExp(r'[\u0600-\u06FF]');
    return arabic.hasMatch(text);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.blue,
        title: Text(
          title,
          style: TextStyle(
            fontSize: 25,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
          textAlign: TextAlign.center,
        ),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Directionality(
            textDirection: isArabic(title)
                ? TextDirection.rtl
                : TextDirection.ltr,
            child: Html(
              data: article,
              style: {
                "body": Style(
                  textAlign: TextAlign.justify, // لضبط المحاذاة
                  fontSize: FontSize(16.0),
                  lineHeight: LineHeight(1.5),
                  color: Colors.black87,
                  fontWeight: FontWeight.w400,
                ),
                "p": Style(
                  textAlign: TextAlign.justify, // لكل فقرة
                  // margin: EdgeInsets.only(bottom: 12),
                ),
                "h1": Style(
                  fontSize: FontSize.xxLarge,
                  fontWeight: FontWeight.bold,
                  textAlign: TextAlign.center,
                ),
                "img": Style(
                  // margin: EdgeInsets.symmetric(vertical: 10),
                  alignment: Alignment.center,
                ),
              },
            ),
          ),
        ),
      ),
    );
  }
}
