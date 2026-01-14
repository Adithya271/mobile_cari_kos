import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:shimmer_animation/shimmer_animation.dart';
import 'package:carousel_slider/carousel_slider.dart';

class BannerWidget extends StatefulWidget {
  const BannerWidget({super.key});

  @override
  State<BannerWidget> createState() => _BannerWidgetState();
}

class _BannerWidgetState extends State<BannerWidget> {
  final List<String> _bannerImage = [];
  int _currentIndex = 0;

  Future<void> getBanners() async {
    try {
      final apiUrl = Uri.parse('https://adithyainfokos.online/api/iklan');
      final headers = {
        "Content-Type": "application/json",
        "Accept": "application/json",
      };

      final response = await http.get(apiUrl, headers: headers);
      print('API Response Status Code: ${response.statusCode}');

      if (response.statusCode == 200) {
        final jsonData = json.decode(response.body);

        if (jsonData != null && jsonData['data']['records'] is List<dynamic>) {
          List<String> tempImages = [];
          for (var item in jsonData['data']['records']) {
            final gambar = item['gambar'];
            final imageUrl =
                'https://adithyainfokos.online/storage/images/$gambar';
            tempImages.add(imageUrl);
          }

          setState(() {
            _bannerImage.clear();
            _bannerImage.addAll(tempImages);
          });
        } else {
          print('Error: Invalid API response');
        }
      } else {
        print('Error: ${response.statusCode}');
      }
    } catch (e) {
      print('Error: $e');
    }
  }

  @override
  void initState() {
    super.initState();
    getBanners();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding:
          const EdgeInsets.only(top: 10.0, bottom: 20.0, left: 0.0, right: 0.0),
      child: Column(
        children: [
          Container(
            height: 160,
            decoration: BoxDecoration(borderRadius: BorderRadius.circular(8)),
            child: Stack(
              children: [
                CarouselSlider.builder(
                  itemCount: _bannerImage.length,
                  itemBuilder: (context, index, realIndex) {
                    return ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: SizedBox(
                        width: 380,
                        child: SizedBox(
                          width: 200,
                          child: Image.network(
                            _bannerImage[index],
                            fit: BoxFit.cover,
                            loadingBuilder: (context, child, loadingProgress) {
                              if (loadingProgress == null) return child;
                              return Shimmer(
                                color: Colors.white,
                                colorOpacity: 0,
                                enabled: true,
                                direction: const ShimmerDirection.fromLTRB(),
                                child: Container(
                                  color: Colors.white,
                                ),
                              );
                            },
                            errorBuilder: (context, error, stackTrace) {
                              print("Error loading image: $error");
                              return const Icon(Icons.error);
                            },
                          ),
                        ),
                      ),
                    );
                  },
                  options: CarouselOptions(
                    height: 160,
                    aspectRatio: 16 / 9,
                    viewportFraction: 0.9,
                    enableInfiniteScroll: false,
                    enlargeCenterPage: true,
                    enlargeStrategy: CenterPageEnlargeStrategy.height,
                    scrollDirection: Axis.horizontal,
                    onPageChanged: (index, reason) {
                      setState(() {
                        _currentIndex = index;
                      });
                    },
                  ),
                ),
                Positioned(
                  bottom: 20,
                  left: 0,
                  right: 0,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(
                      _bannerImage.length,
                      (index) => Container(
                        margin: const EdgeInsets.symmetric(horizontal: 4.0),
                        height: 8,
                        width: 8,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: _currentIndex == index
                              ? Colors.blue
                              : Colors.white.withOpacity(0.5),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
