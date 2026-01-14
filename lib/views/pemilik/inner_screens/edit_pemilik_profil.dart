import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart' as path;
import '../../../services/api_services.dart';

class EditPemilikProfilScreen extends StatefulWidget {
  final dynamic pemilikData;
  final String? profilGambar;
  final int idUser;

  const EditPemilikProfilScreen({
    super.key,
    required this.pemilikData,
    this.profilGambar,
    required this.idUser,
  });

  @override
  State<EditPemilikProfilScreen> createState() =>
      _EditPemilikProfilScreenState();
}

class _EditPemilikProfilScreenState extends State<EditPemilikProfilScreen> {
  late final TextEditingController _namaController;
  late final TextEditingController _nomorhpController;

  final picker = ImagePicker();
  final List<File> _image = [];
  final List<String> gambarProfile = [];

  Future<void> getImage() async {
    final pickedFile = await picker.pickImage(source: ImageSource.gallery);

    if (pickedFile == null) {
      print('tidak ada gambar dipilih');
    } else {
      setState(() {
        _image.add(File(pickedFile.path));
        String fileName = path.basename(pickedFile.path);
        gambarProfile.add(fileName); // Store the name of the image
      });
    }
  }

  static Future<String?> uploadImage(File imageFile) async {
    final apiUrl = Uri.parse('https://adithyainfokos.online/api/uploadimage');

    var request = http.MultipartRequest('POST', apiUrl);

    request.headers.addAll({
      "Accept": "application/json",
      "Authorization": "Bearer ${APIService.token}",
    });

    request.files.add(await http.MultipartFile.fromPath(
      'filename',
      imageFile.path,
      filename: path.basename(imageFile.path),
    ));

    try {
      final response = await request.send();

      if (response.statusCode == 200) {
        final responseData = await response.stream.bytesToString();
        try {
          String downloadUrl = jsonDecode(responseData)['path'];
          String filename = downloadUrl.split('/').last;
          return filename;
        } catch (e) {
          print('Error decoding response JSON: $e');
          return null;
        }
      } else {
        print('Error uploading image: ${response.statusCode}');
        return null;
      }
    } catch (e) {
      print('Error uploading image: $e');
      return null;
    }
  }

  @override
  void initState() {
    super.initState();
    _namaController = TextEditingController(text: APIService.nama);
    _nomorhpController =
        TextEditingController(text: APIService.nomorHp.toString());
  }

  @override
  void dispose() {
    _namaController.dispose();
    _nomorhpController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        iconTheme: const IconThemeData(color: Colors.black),
        title: const Text(
          'Edit Profil',
          style: TextStyle(color: Colors.black, fontSize: 18),
        ),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(8.0),
          child: Column(
            children: [
              const SizedBox(height: 20),
              Stack(
                children: [
                  CircleAvatar(
                    radius: 60,
                    backgroundColor: Colors.yellow.shade800,
                    backgroundImage: _image.isNotEmpty
                        ? Image.file(_image.first).image
                        : widget.profilGambar != null
                            ? NetworkImage(
                                'https://adithyainfokos.online/storage/images/${widget.profilGambar!}')
                            : null,
                  ),
                  Positioned(
                    bottom: 0,
                    right: 0,
                    child: IconButton(
                      onPressed: () {
                        getImage();
                      },
                      icon: const Icon(
                        CupertinoIcons.photo_camera_solid,
                        color: Colors.grey,
                      ),
                    ),
                  )
                ],
              ),
              Padding(
                padding: const EdgeInsets.all(15.0),
                child: TextFormField(
                  controller: _namaController,
                  decoration: const InputDecoration(
                    labelText: 'Masukkan Nama',
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(15.0),
                child: TextFormField(
                  controller: _nomorhpController,
                  decoration: const InputDecoration(
                    labelText: 'Masukkan Nomor Handphone',
                  ),
                ),
              ),
              const SizedBox(height: 150),
            ],
          ),
        ),
      ),
      bottomSheet: Padding(
        padding: const EdgeInsets.all(13.0),
        child: InkWell(
          onTap: () async {
            EasyLoading.show(status: 'SEDANG MENGUPDATE');

            var apiUrl = Uri.parse(
                'https://adithyainfokos.online/api/updateprofilepemilik/${APIService.idUser}');
            var headers = {
              'Content-Type': 'application/json',
              'Authorization': 'Bearer ${APIService.token}',
            };

            var requestBody = {
              'nama': _namaController.text,
              'nomorHp': _nomorhpController.text,
            };

            if (_image.isNotEmpty) {
              var imageUrl = await uploadImage(_image.first);
              // Check if imageUrl is not null and remove any whitespace
              if (imageUrl != null) {
                imageUrl = imageUrl.trim();
              }
              requestBody['profilGambar'] =
                  imageUrl ?? widget.pemilikData['profilGambar'];
            } else {
              requestBody['profilGambar'] = widget.pemilikData['profilGambar'];
            }

            try {
              var response = await http.put(
                apiUrl,
                headers: headers,
                body: jsonEncode(requestBody),
              );

              if (response.statusCode == 200) {
                EasyLoading.dismiss();
                Navigator.pop(context);
              } else {
                print('Error updating profile: ${response.statusCode}');
                print('Response Data: ${response.body}');
                EasyLoading.showError('Gagal mengupdate profil');
              }
            } catch (e) {
              print('Error updating profile: $e');
              EasyLoading.showError('Gagal mengupdate profil');
            }
          },
          child: Container(
            height: 40,
            width: MediaQuery.of(context).size.width,
            decoration: BoxDecoration(
              color: Colors.yellow.shade800,
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Center(
              child: Text(
                'UPDATE',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  letterSpacing: 6,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
