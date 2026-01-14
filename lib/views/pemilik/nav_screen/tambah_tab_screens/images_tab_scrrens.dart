import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:image_picker/image_picker.dart';
import 'package:infokos/provider/kos_provider.dart';
import 'package:http/http.dart' as http;
import 'package:path/path.dart' as path;
import 'package:provider/provider.dart';
import '../../../../services/api_services.dart';

class ImagesTabScreen extends StatefulWidget {
  const ImagesTabScreen({Key? key}) : super(key: key);

  @override
  State<ImagesTabScreen> createState() => _ImagesTabScreenState();
}

class _ImagesTabScreenState extends State<ImagesTabScreen>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;
  final ImagePicker picker = ImagePicker();

  final List<File> _image = [];
  final List<String> gambarKos = [];

  Future<void> chooseImage() async {
    final pickedFile = await picker.pickImage(source: ImageSource.gallery);

    if (pickedFile == null) {
      print('tidak ada gambar dipilih');
    } else {
      setState(() {
        _image.add(File(pickedFile.path));
        String fileName = path.basename(pickedFile.path);
        gambarKos.add(fileName);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final KosProvider kosProvider = Provider.of<KosProvider>(context);
    return Padding(
      padding: const EdgeInsets.all(20.0),
      child: Column(
        children: [
          GridView.builder(
            shrinkWrap: true,
            itemCount: _image.length + 1,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              mainAxisSpacing: 8,
              childAspectRatio: 3 / 3,
            ),
            itemBuilder: ((context, index) {
              return index == 0
                  ? Center(
                      child: IconButton(
                        onPressed: () {
                          chooseImage();
                        },
                        icon: const Icon(Icons.add_a_photo_sharp),
                      ),
                    )
                  : Container(
                      decoration: BoxDecoration(
                        image: DecorationImage(
                          image: FileImage(_image[index - 1]),
                        ),
                      ),
                    );
            }),
          ),
          const SizedBox(
            height: 30,
          ),
          TextButton(
            onPressed: () async {
              EasyLoading.show(status: 'Menyimpan Gambar');
              if (_image.isNotEmpty) {
                var apiUrl =
                    Uri.parse('https://adithyainfokos.online/api/uploadimage');

                List<String> fileNames = [];

                for (var img in _image) {
                  var request = http.MultipartRequest('POST', apiUrl);

                  request.headers.addAll({
                    "Accept": "application/json",
                    "Authorization": "Bearer ${APIService.token}",
                  });

                  request.files.add(await http.MultipartFile.fromPath(
                    'filename',
                    img.path,
                    filename: path.basename(img.path),
                  ));

                  try {
                    final response = await request.send();

                    if (response.statusCode == 200) {
                      final responseData =
                          await response.stream.bytesToString();
                      try {
                        String downloadUrl = jsonDecode(responseData)['path'];
                        String filename = downloadUrl.split('/').last;
                        fileNames.add(filename);
                      } catch (e) {
                        print('Error decoding response JSON: $e');
                      }
                    } else {
                      print('Error uploading image: ${response.statusCode}');
                    }
                  } catch (e) {
                    print('Error uploading image: $e');
                  }
                }

                await kosProvider.getFormData(gambarKosPaths: fileNames);

                EasyLoading.dismiss();
              }
            },
            child: _image.isNotEmpty
                ? const Text('SIMPAN GAMBAR')
                : const Text(''),
          ),
        ],
      ),
    );
  }
}
