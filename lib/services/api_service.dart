import 'package:http/http.dart' as http;
import 'dart:convert';
import 'dart:math';

class ApiService {
  //========================= Get Search Suggestion ===============================
  static Future<List<String>> GetSerchSuggestions(String title) async {
    bool isArabic(String text) {
      final arabicRegExp = RegExp(r'[\u0600-\u06FF]');
      return arabicRegExp.hasMatch(text);
    }

    final String language = isArabic(title) ? "ar" : "en";

    if (title.isEmpty) return [];
    final urlSearchSuggestions =
        'https://$language.wikipedia.org/w/api.php?action=query&list=search&format=json&utf8=&srlimit=10&srsearch=$title';

    final response = await http.get(Uri.parse(urlSearchSuggestions));

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      final List results = data['query']['search'] as List;
      return results.map((item) => item['title'] as String).toList();
    } else {
      throw Exception('Failed to load suggestions');
    }
  }

  //============================= Get Article ======================================
  static Future<String> GetArticle(String title) async {
    bool isArabic(String text) {
      final arabicRegExp = RegExp(r'[\u0600-\u06FF]');
      return arabicRegExp.hasMatch(text);
    }

    final String language = isArabic(title) ? "ar" : "en";
    final urlArticle =
        'https://$language.wikipedia.org/w/api.php?action=query&titles=$title&prop=extracts%7Cpageimages%7Cinfo&pithumbsize=400&inprop=url&redirects=&format=json&origin=*';
    final response = await http.get(Uri.parse(urlArticle));
    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      final data2 = data['query']['pages'] as Map;
      final data3 = data2.values.first;
      final article = data3['extract'];
      return article;
    } else {
      throw Exception('Failed to load all images');
    }
  }

  //=========================== Get All Images =====================================
  static Future<List<String>> GetAllImages(String stitle) async {
    bool isArabic(String text) {
      final arabicRegExp = RegExp(r'[\u0600-\u06FF]');
      return arabicRegExp.hasMatch(text);
    }

    final String language = isArabic(stitle) ? "ar" : "en";
    final urlAllImages =
        'https://$language.wikipedia.org/w/api.php?action=query&titles=$stitle&prop=images&format=json';
    final response = await http.get(Uri.parse(urlAllImages));
    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      final data2 = data['query']['pages'] as Map<String, dynamic>;

      // print(data2);
      final data3 = data2.values.first;
      // print(data3);
      if (data3['images'] == null) return [];
      final images = data3['images'] as List<dynamic>;
      List<String> imageurl = [];
      for (var image in images) {
        final title = image['title'];
        final url = await _getImageUrlFromFileTitle(title, language);
        if (url != null) {
          imageurl.add(url);
          print(url);
        }
        print(url);
      }
      print(imageurl);
      return imageurl;
    } else {
      throw Exception('Failed to load all images');
    }
  }

  //Get image Url
  static Future<String?> _getImageUrlFromFileTitle(
    String fileTitle,
    String language,
  ) async {
    final encodedTitle = Uri.encodeComponent(fileTitle);
    print(fileTitle);
    print(encodedTitle);
    final url =
        'https://$language.wikipedia.org/w/api.php?action=query&titles=$encodedTitle&prop=imageinfo&iiprop=url&format=json&origin=*';

    final response = await http.get(Uri.parse(url));

    if (response.statusCode != 200) return null;

    final data = json.decode(response.body);
    final pages = data['query']['pages'];
    final page = pages.values.first;

    if (page['imageinfo'] != null) {
      return page['imageinfo'][0]['url'];
    }

    return null;
  }

  //============================= Get Quote ========================================
  //Get Page Id
  static Future<int> GetPageId() async {
    const urlGetpageID =
        'https://en.wikiquote.org/w/api.php?action=query&titles=mahatma&format=json';
    final response = await http.get(Uri.parse(urlGetpageID));
    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      final pages = data['query']['pages'] as Map<String, dynamic>;
      final firstpage = pages.values.first;
      final pageId = firstpage['pageid'] as int;
      return pageId;
    } else {
      throw Exception('Failed to load page ID');
    }
  }

  //Get Quote
  static Future<String> GetQuote() async {
    final pageId = await GetPageId();
    final urlGetQuote =
        'https://en.wikiquote.org/w/api.php?action=parse&pageid=$pageId&prop=wikitext&format=json';
    final response = await http.get(Uri.parse(urlGetQuote));
    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      final wikitext = data['parse']['wikitext']['*'] as String;
      final lines = wikitext.split('\n');
      final quotes = lines
          .where((line) => line.trim().startsWith('*'))
          .map((line) => line.replaceAll("''", '').substring(2).trim())
          .toList();
      if (quotes.isNotEmpty) {
        final quotesfirst = quotes.first;
        final listquotes = quotesfirst.split('.');
        print(listquotes);
        final randomindex = Random();
        int index = randomindex.nextInt(listquotes.length - 1);
        return listquotes[index];
      } else {
        throw Exception('No quotes found');
      }
    } else {
      throw Exception('Failed to load Quote');
    }
  }
}
