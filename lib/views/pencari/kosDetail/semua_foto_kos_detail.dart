import 'package:flutter/material.dart';

class SemuaFotoKosDetail extends StatefulWidget {
  final dynamic kosData;
  const SemuaFotoKosDetail({Key? key, required this.kosData}) : super(key: key);

  @override
  State<SemuaFotoKosDetail> createState() => _SemuaFotoKosDetailState();
}

class _SemuaFotoKosDetailState extends State<SemuaFotoKosDetail> {
  List<String> imageUrlList = []; // Variable untuk store image URLs

  @override
  void initState() {
    super.initState();
    if (widget.kosData['gambarKos'] != null &&
        widget.kosData['gambarKos'].isNotEmpty) {
      // Split gambarKos kedalam image filenames dan build image URLs
      List<String> imageFileNames = widget.kosData['gambarKos'].split(',');
      imageUrlList = imageFileNames
          .map((filename) => 'https://adithyainfokos.online/api/images/$filename')
          .toList();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Gambar Kos'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(8.0),
        child: Container(
          child: GridView.builder(
            itemCount: imageUrlList.isNotEmpty ? imageUrlList.length : 1,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
            ),
            itemBuilder: (BuildContext context, int index) {
              if (imageUrlList.isNotEmpty) {
                return Image.network(
                  imageUrlList[index],
                  fit: BoxFit.cover,
                );
              } else {
                return const Center(
                  child: Text(
                    'Tidak ada gambar',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                );
              }
            },
          ),
        ),
      ),
    );
  }
}
