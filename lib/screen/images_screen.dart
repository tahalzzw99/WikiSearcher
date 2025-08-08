import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

class ImagesScreen extends StatelessWidget {
  const ImagesScreen({super.key, required this.imageurl});
  final List<String> imageurl;

  //======================== Check if the image is svg=========================
  bool isSvg(String url) {
    return url.toLowerCase().endsWith('.svg');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: GridView.builder(
          padding: const EdgeInsets.all(8),
          itemCount: imageurl.length,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 8,
            mainAxisSpacing: 8,
          ),
          itemBuilder: (context, index) {
            return InkWell(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => FullImageScreen(
                      imageUrl: imageurl[index],
                      isSvg: isSvg(imageurl[index]),
                    ),
                  ),
                );
              },
              child: Container(
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.blueAccent, width: 3),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: isSvg(imageurl[index])
                      ? SvgPicture.network(
                          imageurl[index],
                          placeholderBuilder: (context) =>
                              const Center(child: CircularProgressIndicator()),
                        )
                      : Image.network(
                          imageurl[index],
                          fit: BoxFit.cover,
                          loadingBuilder: (context, child, loadingProgress) {
                            if (loadingProgress == null) return child;
                            return const Center(
                              child: CircularProgressIndicator(),
                            );
                          },
                          errorBuilder: (context, error, stackTrace) =>
                              const Icon(Icons.error, color: Colors.red),
                        ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class FullImageScreen extends StatelessWidget {
  const FullImageScreen({
    super.key,
    required this.imageUrl,
    required this.isSvg,
  });
  final String imageUrl;
  final bool isSvg;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Center(
        child: isSvg
            ? SvgPicture.network(
                imageUrl,
                placeholderBuilder: (context) =>
                    const CircularProgressIndicator(color: Colors.white),
              )
            : InteractiveViewer(
                child: Image.network(
                  imageUrl,
                  loadingBuilder: (context, child, loadingProgress) {
                    if (loadingProgress == null) return child;
                    return const Center(
                      child: CircularProgressIndicator(color: Colors.white),
                    );
                  },
                ),
              ),
      ),
    );
  }
}
