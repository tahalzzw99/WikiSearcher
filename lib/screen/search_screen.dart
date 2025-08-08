import 'package:flutter/material.dart';
import 'package:flutter_typeahead/flutter_typeahead.dart';
import 'package:wikipedia_app/screen/article_screen.dart';
import 'package:wikipedia_app/screen/images_screen.dart';
import 'package:wikipedia_app/services/api_service.dart';
import 'package:wikipedia_app/widget/button.dart';

class SearchScreen extends StatefulWidget {
  SearchScreen({super.key});
  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  String Quote = '';
  final TextEditingController titlecontroller = TextEditingController();
  final TextEditingController shortinfocontroller = TextEditingController();
  final TextEditingController quotecontroller = TextEditingController();
  final TextEditingController searchcontroller = TextEditingController();
  final List searcharticle = [];

  // ==================== show Circular progress Intdicator ====================
  void _showLoading(BuildContext context) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return const Center(child: CircularProgressIndicator());
      },
    );
  }

  // ==================== Hide Circular progress Intdicator ====================
  void _hideLoading(BuildContext context) {
    Navigator.of(context).pop();
  }

  // =================================== Get Quote =============================
  void GetQ() async {
    final quotes = await ApiService.GetQuote();
    setState(() {
      Quote = quotes.isNotEmpty ? quotes : "No quote found.";
      quotecontroller.text = Quote;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.blue,
      appBar: AppBar(
        backgroundColor: Colors.blue,
        title: Text(
          "WikiSearcher",
          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
        ),
      ),
      body: Container(
        margin: EdgeInsets.only(top: 20),
        padding: EdgeInsets.all(20),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(50),
          color: const Color.fromARGB(255, 231, 231, 231),
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              SizedBox(
                height: 240,
                width: double.infinity,
                child: Card(
                  elevation: 8,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(10),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        Text(
                          "Articles",
                          textAlign: TextAlign.start,
                          style: TextStyle(
                            fontWeight: FontWeight.w800,
                            fontSize: 20,
                          ),
                        ),
                        TypeAheadField(
                          builder: (context, controller, focusNode) {
                            return TextField(
                              controller: controller,
                              focusNode: focusNode,
                              decoration: InputDecoration(
                                hintText: 'Enter article title',
                                filled: true,
                                fillColor: Colors.white70,
                                prefixIcon: const Icon(Icons.search),
                                enabledBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  borderSide: BorderSide(color: Colors.grey),
                                ),
                                focusedBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  borderSide: BorderSide(color: Colors.blue),
                                ),
                                suffixIcon: controller.text.isEmpty
                                    ? IconButton(
                                        onPressed: () {
                                          controller.clear();
                                        },
                                        icon: Icon(Icons.clear),
                                      )
                                    : null,
                              ),
                            );
                          },

                          itemBuilder:
                              (BuildContext context, String suggestion) {
                                return ListTile(title: Text(suggestion));
                              },
                          controller: searchcontroller,
                          onSelected: (String value) {
                            searchcontroller.text = value;
                            FocusScope.of(context).unfocus();
                          },
                          suggestionsCallback: ApiService.GetSerchSuggestions,
                        ),
                        Button(
                          text: "Get Article",
                          ontap: () async {
                            if (searchcontroller.text.trim().isEmpty) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text(
                                    'The research topic must be entered.',
                                  ),
                                ),
                              );
                              return;
                            }
                            _showLoading(context);
                            final article = await ApiService.GetArticle(
                              searchcontroller.text,
                            );
                            _hideLoading(context);
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => ArticleScreen(
                                  article: article,
                                  title: searchcontroller.text,
                                ),
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              SizedBox(
                height: 150,
                width: double.infinity,
                child: Card(
                  elevation: 8,

                  child: Padding(
                    padding: const EdgeInsets.all(10),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        Text(
                          "Images",
                          textAlign: TextAlign.right,
                          style: TextStyle(
                            fontWeight: FontWeight.w800,
                            fontSize: 20,
                          ),
                        ),
                        Button(
                          text: "Get All Image",
                          ontap: () async {
                            if (searchcontroller.text.trim().isEmpty) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text(
                                    'The research topic must be entered.',
                                  ),
                                ),
                              );
                              return;
                            }
                            _showLoading(context);
                            final imageurl = await ApiService.GetAllImages(
                              searchcontroller.text,
                            );
                            _hideLoading(context);
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) =>
                                    ImagesScreen(imageurl: imageurl),
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              SizedBox(
                height: 240,
                width: double.infinity,
                child: Card(
                  elevation: 8,

                  child: Padding(
                    padding: const EdgeInsets.all(10),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceAround,
                          children: [
                            Text(
                              "Quotes",
                              textAlign: TextAlign.right,
                              style: TextStyle(
                                fontWeight: FontWeight.w800,
                                fontSize: 20,
                              ),
                            ),
                            Button(
                              text: "Get Random Quote",
                              ontap: () {
                                GetQ();
                              },
                            ),
                          ],
                        ),
                        Container(
                          padding: EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            border: Border.all(color: Colors.grey, width: 1.5),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(Quote, style: TextStyle(fontSize: 15)),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
