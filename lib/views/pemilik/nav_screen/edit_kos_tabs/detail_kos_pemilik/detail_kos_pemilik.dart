import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:image_picker/image_picker.dart';
import 'package:infokos/provider/kos_provider.dart';
import 'package:provider/provider.dart';
import 'package:http/http.dart' as http;
import 'package:path/path.dart' as path;
import '../../../../../services/api_services.dart';
import '../../tambah_tab_screens/lokasi_screen.dart';

class DetailKosPemilik extends StatefulWidget {
  final dynamic kosData;
  final int kosId;

  const DetailKosPemilik(
      {super.key, required this.kosData, required this.kosId});

  @override
  State<DetailKosPemilik> createState() => _DetailKosPemilikState();
}

class _DetailKosPemilikState extends State<DetailKosPemilik> {
  List<String> _kecamatanList = [];
  bool _isLoading = false;
  String? _selectedKecamatan;
  final List<String> _jeniskosList = ['Campur', 'Putra', 'Putri'];

  Future<void> _getKecamatan() async {
    final apiUrl = Uri.parse('https://adithyainfokos.online/api/kecamatan');
    final headers = {
      "Content-Type": "application/json",
      "Accept": "application/json",
    };

    try {
      final response = await http.get(apiUrl, headers: headers);

      if (response.statusCode == 200) {
        final jsonData = json.decode(response.body);

        if (jsonData != null && jsonData['data']['records'] is List<dynamic>) {
          List<String> kecamatanList = [];
          for (var item in jsonData['data']['records']) {
            final namaKecamatan = item['namaKecamatan'];
            kecamatanList.add(namaKecamatan);
          }

          setState(() {
            _kecamatanList = kecamatanList;
            _selectedKecamatan = _kecamatanList.isNotEmpty
                ? widget.kosData['namaKecamatan']
                : _kecamatanList[0];
          });
        } else {
          print('Error: Invalid API response');
        }
      } else {
        print('Error: ${response.statusCode}');
      }
    } catch (e) {
      print('Error fetching kecamatan data: $e');
    }
  }

  Future<void> _fetchData() async {
    setState(() {
      _isLoading = true;
    });

    try {
      await _getKecamatan();
    } catch (e) {
      print('Error fetching kecamatan data: $e');
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  final TextEditingController _namaKosController = TextEditingController();
  final TextEditingController _alamatKosController = TextEditingController();
  final TextEditingController _ceritaKosController = TextEditingController();
  final TextEditingController _fasKamarKosController = TextEditingController();
  final TextEditingController _fasKamarmandiKosController =
      TextEditingController();
  final TextEditingController _fasParkirKosController = TextEditingController();
  final TextEditingController _isPromoController = TextEditingController();
  final TextEditingController _fasUmumKosController = TextEditingController();
  final TextEditingController _hargaKosController = TextEditingController();
  final TextEditingController _hargaPromoKosController =
      TextEditingController();
  final TextEditingController _jenisKosController = TextEditingController();
  final TextEditingController _jlhKamarKosController = TextEditingController();
  final TextEditingController _kecamatanKosController = TextEditingController();
  final TextEditingController _peraturanKosController = TextEditingController();
  final TextEditingController _spek_tipekamarKosController =
      TextEditingController();
  final TextEditingController _tipeKosController = TextEditingController();

  final ImagePicker picker = ImagePicker();

  final List<File> _image = [];

  final List<String> gambarKos = [];

  chooseImage() async {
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
  void initState() {
    setState(() {
      _fetchData();
      _getKecamatan();
      _namaKosController.text = widget.kosData['namaKos'];
      _jenisKosController.text = _jeniskosList.contains(widget.kosData['jenis'])
          ? widget.kosData['jenis']
          : _jeniskosList[0];
      _alamatKosController.text = widget.kosData['alamat'];
      _ceritaKosController.text = widget.kosData['cerita'];
      _fasKamarKosController.text = widget.kosData['fasKamar'];
      _fasKamarmandiKosController.text = widget.kosData['fasKamarmandi'];
      _fasParkirKosController.text = widget.kosData['fasParkir'];
      _fasUmumKosController.text = widget.kosData['fasUmum'];
      _kecamatanKosController.text =
          _kecamatanList.isNotEmpty ? _kecamatanList[0] : '';
      _isPromoController.text =
          widget.kosData['isPromo'].toString() == '0' ? 'ya' : 'tidak';
      _hargaKosController.text = widget.kosData['harga'];
      _hargaPromoKosController.text = widget.kosData['hargaPromo'];
      _jlhKamarKosController.text = widget.kosData['jlhKamar'].toString();
      _peraturanKosController.text = widget.kosData['peraturan'];
      _spek_tipekamarKosController.text = widget.kosData['spektipekamar'];
      _tipeKosController.text = widget.kosData['tipe'];
      final String gambarKosData = widget.kosData['gambarKos'];
      final List<String> imagePathList = gambarKosData.split(',');

      for (var imagePath in imagePathList) {
        gambarKos.add(imagePath.trim());
      }
    });
    super.initState();
  }

  void removeImage(int index) {
    setState(() {
      _image.removeAt(index);
      gambarKos.removeAt(index);
    });
  }

  @override
  Widget build(BuildContext context) {
    final KosProvider kosProvider = Provider.of<KosProvider>(context);
    if (_isLoading) {
      return Scaffold(
        appBar: AppBar(
          backgroundColor: Colors.yellow.shade900,
          elevation: 0,
          title: Text(widget.kosData['namaKos']),
        ),
        body: const Center(
          child: CircularProgressIndicator(), // Show a loading indicator
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.yellow.shade900,
        elevation: 0,
        title: Text(widget.kosData['namaKos']),
      ),
      body: SingleChildScrollView(
        controller: ScrollController(),
        child: Padding(
          padding: const EdgeInsets.all(10.0),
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
                itemBuilder: (context, index) {
                  return index == 0
                      ? Center(
                          child: IconButton(
                            onPressed: () {
                              chooseImage();
                            },
                            icon: const Icon(Icons.add_a_photo_sharp),
                          ),
                        )
                      : Stack(
                          children: [
                            Container(
                              decoration: BoxDecoration(
                                image: DecorationImage(
                                  image: FileImage(_image[index - 1]),
                                ),
                              ),
                            ),
                            Positioned(
                              top: 0,
                              right: 0,
                              child: InkWell(
                                onTap: () {
                                  removeImage(index - 1);
                                },
                                child:
                                    const Icon(Icons.close, color: Colors.red),
                              ),
                            ),
                          ],
                        );
                },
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
                            String downloadUrl =
                                jsonDecode(responseData)['path'];
                            String filename = downloadUrl.split('/').last;
                            fileNames.add(filename);
                          } catch (e) {
                            print('Error decoding response JSON: $e');
                          }
                        } else {
                          print(
                              'Error uploading image: ${response.statusCode}');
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
              const SizedBox(
                height: 30,
              ),
              TextFormField(
                controller: _namaKosController,
                decoration: const InputDecoration(
                  labelText: 'Nama Kos',
                ),
              ),
              const SizedBox(
                height: 30,
              ),
              TextFormField(
                controller: _tipeKosController,
                decoration: const InputDecoration(
                  labelText: 'Tipe Kamar Kos',
                ),
              ),
              const SizedBox(
                height: 30,
              ),
              DropdownButtonFormField(
                value: _jenisKosController.text,
                hint: const Text('Masukkan Jenis Kos'),
                items: _jeniskosList.map<DropdownMenuItem<String>>((e) {
                  return DropdownMenuItem(value: e, child: Text(e));
                }).toList(),
                onChanged: (value) {
                  setState(() {
                    _jenisKosController.text = value ??
                        _jeniskosList[
                            0]; // Use a default value if value is null
                  });
                },
              ),
              const SizedBox(
                height: 30,
              ),
              TextFormField(
                keyboardType: TextInputType.number,
                controller: _jlhKamarKosController,
                decoration: const InputDecoration(
                  labelText: 'Jumlah Kamar Kos',
                ),
              ),
              const SizedBox(
                height: 30,
              ),
              DropdownButtonFormField(
                value: _selectedKecamatan ?? _kecamatanList[0],
                hint: const Text('Masukkan Kecamatan '),
                items: _kecamatanList.map<DropdownMenuItem<String>>((e) {
                  return DropdownMenuItem(value: e, child: Text(e));
                }).toList(),
                onChanged: (value) {
                  setState(() {
                    _selectedKecamatan = value;
                  });
                },
              ),
              const SizedBox(
                height: 30,
              ),
              TextFormField(
                controller: _alamatKosController,
                decoration: const InputDecoration(
                  labelText: 'Alamat Lengkap',
                ),
              ),
              const SizedBox(
                height: 30,
              ),
              Row(
                children: [
                  Checkbox(
                    value: _isPromoController.text == 'ya',
                    onChanged: (value) {
                      setState(() {
                        _isPromoController.text =
                            value == true ? 'ya' : 'tidak';
                      });
                    },
                  ),
                  const Text('Kos Lagi Promo?'),
                ],
              ),
              const SizedBox(
                height: 30,
              ),
              TextFormField(
                keyboardType: TextInputType.number,
                controller: _hargaKosController,
                decoration: const InputDecoration(
                  labelText: 'Harga Kos',
                ),
              ),
              const SizedBox(
                height: 30,
              ),
              TextFormField(
                keyboardType: TextInputType.number,
                controller: _hargaPromoKosController,
                decoration: const InputDecoration(
                  labelText: 'Harga Promo Kos',
                ),
              ),
              const SizedBox(
                height: 30,
              ),
              TextFormField(
                controller: _spek_tipekamarKosController,
                decoration: const InputDecoration(
                  labelText: 'Spesifikasi Tipe Kamar Kos',
                ),
              ),
              const SizedBox(
                height: 30,
              ),
              TextFormField(
                controller: _fasKamarKosController,
                decoration: const InputDecoration(
                  labelText: 'Fasilitas Kamar Kos',
                ),
              ),
              const SizedBox(
                height: 30,
              ),
              TextFormField(
                controller: _fasKamarmandiKosController,
                decoration: const InputDecoration(
                  labelText: 'Fasilitas Kamar Mandi Kos',
                ),
              ),
              const SizedBox(
                height: 30,
              ),
              TextFormField(
                controller: _peraturanKosController,
                decoration: const InputDecoration(
                  labelText: 'Peraturan Kos',
                ),
              ),
              const SizedBox(
                height: 30,
              ),
              TextFormField(
                controller: _fasUmumKosController,
                decoration: const InputDecoration(
                  labelText: 'Fasilitas Umum ',
                ),
              ),
              const SizedBox(
                height: 30,
              ),
              TextFormField(
                controller: _fasParkirKosController,
                decoration: const InputDecoration(
                  labelText: 'Fasilitas Parkir Kos',
                ),
              ),
              const SizedBox(
                height: 30,
              ),
              TextFormField(
                maxLength: 800,
                maxLines: 3,
                controller: _ceritaKosController,
                decoration: const InputDecoration(
                  labelText: 'Cerita Pemilik Kos',
                ),
              ),
              const SizedBox(
                height: 30,
              ),
              ElevatedButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const LokasiScreen(),
                    ),
                  );
                },
                child: const Text('Pilih Lokasi Kos Pada Google Map'),
              ),
              if (kosProvider.kosData['lat'] != null &&
                  kosProvider.kosData['long'] != null)
                Column(
                  children: [
                    const Text('Latitude:'),
                    Text(kosProvider.kosData['lat'].toString()),
                    const Text('Longitude:'),
                    Text(kosProvider.kosData['long'].toString()),
                  ],
                ),
              const SizedBox(
                height: 130,
              ),
            ],
          ),
        ),
      ),
      bottomSheet: Padding(
        padding: const EdgeInsets.all(10.0),
        child: InkWell(
          onTap: () async {
            EasyLoading.show(status: 'Tunggu Sebentar...');
            final apiUrl = Uri.parse(
                'https://adithyainfokos.online/api/penginapan/${widget.kosId.toString()}');

            final headers = {
              "Content-Type": "application/json",
              "Accept": "application/json",
              "Authorization": "Bearer ${APIService.token}",
            };

            final bodyData = {
              'namaKos': _namaKosController.text,
              'alamat': _alamatKosController.text,
              'namaKecamatan': _selectedKecamatan ?? _kecamatanList[0],
              'jenis': _jenisKosController.text,
              'isPromo': _isPromoController.text == 'ya' ? '0' : '1',
              'cerita': _ceritaKosController.text,
              'fasKamar': _fasKamarKosController.text,
              'fasKamarmandi': _fasKamarmandiKosController.text,
              'fasParkir': _fasParkirKosController.text,
              'fasUmum': _fasUmumKosController.text,
              'harga': _hargaKosController.text,
              'hargaPromo': _hargaPromoKosController.text,
              'jlhKamar': _jlhKamarKosController.text,
              'peraturan': _peraturanKosController.text,
              'spektipekamar': _spek_tipekamarKosController.text,
              'tipe': _tipeKosController.text,
              'lokasi': kosProvider.kosData['lokasi'],
              'pemilikId': widget.kosData['pemilikId'],
              'gambarKos': kosProvider.kosData['gambarKos'],
              'disetujui': widget.kosData['disetujui'],
            };

            final response = await http.put(apiUrl,
                headers: headers, body: json.encode(bodyData));

            if (response.statusCode == 200) {
              kosProvider.clearData();
              EasyLoading.dismiss();
              Navigator.pop(context);
            } else {
              print('Error: ${response.statusCode}');
              EasyLoading.showError('Update data gagal');
            }
          },
          child: Container(
            height: 40,
            width: MediaQuery.of(context).size.width,
            decoration: BoxDecoration(
              color: Colors.blue,
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Center(
              child: Text(
                "UPDATE KOS",
                style: TextStyle(
                  fontSize: 16,
                  letterSpacing: 5,
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
