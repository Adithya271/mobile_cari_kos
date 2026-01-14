import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

import 'package:infokos/views/pencari/kosDetail/lokasi_screen.dart';
import 'package:infokos/views/pencari/kosDetail/semua_foto_kos_detail.dart';

import '../../../services/api_services.dart';

class KosDetailScreen extends StatefulWidget {
  final dynamic kosData;

  const KosDetailScreen({Key? key, required this.kosData}) : super(key: key);

  @override
  State<KosDetailScreen> createState() => _KosDetailScreenState();
}

class _KosDetailScreenState extends State<KosDetailScreen> {
  final PageController _pageController = PageController(initialPage: 0);
  int _currentPage = 0;
  List<String> imageUrls = [];
  bool isFavorite = false;

  @override
  void initState() {
    super.initState();

    checkFavoriteStatus();
    if (widget.kosData['gambarKos'] != null &&
        widget.kosData['gambarKos'].isNotEmpty) {
      List<String> imageFileNames = widget.kosData['gambarKos'].split(',');
      imageUrls = imageFileNames
          .map((filename) =>
              'https://adithyainfokos.online/api/images/$filename')
          .toList();
    }
  }

  Future<void> checkFavoriteStatus() async {
    try {
      final response = await http.get(
        Uri.parse(
          'https://adithyainfokos.online/api/favorit',
        ),
        headers: {
          "Content-Type": "application/json",
          "Authorization": "Bearer ${APIService.token}",
        },
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final List<dynamic> records = data['data']['records'];
        final bool isFavorited = records
            .any((record) => record['namaKos'] == widget.kosData['namaKos']);
        setState(() {
          isFavorite = isFavorited;
        });
      }
    } catch (e) {
      print("Error checking favorite status: $e");
    }
  }

  Future<void> toggleFavoriteStatus() async {
    try {
      if (isFavorite) {
        final String namaKos = widget.kosData['namaKos'];
        final String emailPenambah = APIService.userEmail;

        final deleteResponse = await http.delete(
          Uri.parse(
            'https://adithyainfokos.online/api/favorit/$namaKos/$emailPenambah',
          ),
          headers: {
            "Content-Type": "application/json",
            "Authorization": "Bearer ${APIService.token}",
          },
        );

        print("Delete Response Status Code: ${deleteResponse.statusCode}");
        if (deleteResponse.statusCode == 200) {
          showDialog(
            context: context,
            builder: (BuildContext context) {
              Future.delayed(const Duration(seconds: 1), () {
                Navigator.of(context).pop();
              });
              return const AlertDialog(
                content: Text('Kos berhasil dihapus dari Favorit.'),
              );
            },
          );
          setState(() {
            isFavorite = !isFavorite;
          });
        } else {
          showDialog(
            context: context,
            builder: (BuildContext context) {
              Future.delayed(const Duration(seconds: 1), () {
                Navigator.of(context).pop();
              });
              return const AlertDialog(
                content: Text('Gagal menghapus kos dari Favorit.'),
              );
            },
          );
        }
      } else {
        final response = await http.post(
          Uri.parse('https://adithyainfokos.online/api/favorit'),
          headers: {
            "Content-Type": "application/json",
            "Authorization": "Bearer ${APIService.token}",
          },
          body: json.encode({
            "namaKos": widget.kosData['namaKos'],
            "alamat": widget.kosData['alamat'],
            "cerita": widget.kosData['cerita'],
            "disetujui": widget.kosData['disetujui'],
            "fasKamar": widget.kosData['fasKamar'],
            "fasKamarmandi": widget.kosData['fasKamarmandi'],
            "fasParkir": widget.kosData['fasParkir'],
            "fasUmum": widget.kosData['fasUmum'],
            "harga": widget.kosData['harga'],
            "hargaPromo": widget.kosData['hargaPromo'],
            "gambarKos": widget.kosData['gambarKos'],
            "isPromo": widget.kosData['isPromo'],
            "jenis": widget.kosData['jenis'],
            "lokasi": widget.kosData['lokasi'],
            "jlhKamar": widget.kosData['jlhKamar'],
            "namaKecamatan": widget.kosData['namaKecamatan'],
            "pemilikId": widget.kosData['pemilikId'],
            "peraturan": widget.kosData['peraturan'],
            "spektipekamar": widget.kosData['spektipekamar'],
            "tipe": widget.kosData['tipe'],
            "emailPenambah": APIService.userEmail,
          }),
        );

        print("Add Response Status Code: ${response.statusCode}");
        if (response.statusCode == 200) {
          showDialog(
            context: context,
            builder: (BuildContext context) {
              Future.delayed(const Duration(seconds: 1), () {
                Navigator.of(context).pop();
              });
              return const AlertDialog(
                content: Text('Kos berhasil ditambahkan ke Favorit.'),
              );
            },
          );
          setState(() {
            isFavorite = !isFavorite;
          });
        } else {
          showDialog(
            context: context,
            builder: (BuildContext context) {
              Future.delayed(const Duration(seconds: 1), () {
                Navigator.of(context).pop();
              });
              return const AlertDialog(
                content: Text('Gagal menambahkan kos ke Favorit.'),
              );
            },
          );
        }
      }
    } catch (e) {
      showDialog(
        context: context,
        builder: (BuildContext context) {
          Future.delayed(const Duration(seconds: 1), () {
            Navigator.of(context).pop();
          });
          return const AlertDialog(
            content: Text('Terjadi kesalahan saat memproses favorit.'),
          );
        },
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: Padding(
          padding: const EdgeInsets.all(8.0),
          child: Material(
            shape: const CircleBorder(),
            clipBehavior: Clip.hardEdge,
            color: Colors.white,
            child: IconButton(
              icon: const Icon(Icons.arrow_back),
              color: const Color.fromARGB(255, 88, 88, 88),
              onPressed: () {
                Navigator.pop(context);
              },
            ),
          ),
        ),
        actions: [
          IconButton(
            icon: Icon(
              isFavorite ? Icons.favorite : Icons.favorite_border,
              color: isFavorite ? Colors.red : Colors.black,
            ),
            onPressed: () {
              toggleFavoriteStatus();
            },
          ),
        ],
        systemOverlayStyle: SystemUiOverlayStyle.light,
      ),
      body: Stack(
        children: [
          SingleChildScrollView(
            controller: ScrollController(),
            padding: const EdgeInsets.only(bottom: 100),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  height: 300,
                  child: Stack(
                    children: [
                      PageView.builder(
                        controller: _pageController,
                        itemCount: imageUrls.length,
                        onPageChanged: (int page) {
                          setState(() {
                            _currentPage = page;
                          });
                        },
                        itemBuilder: (context, index) {
                          return AspectRatio(
                            aspectRatio: 16.0 / 13.0,
                            child: Image.network(
                              imageUrls[index],
                              fit: BoxFit.cover,
                            ),
                          );
                        },
                      ),
                      Align(
                        alignment: Alignment.bottomLeft,
                        child: Padding(
                          padding: const EdgeInsets.all(8.0),
                          child: Container(
                            decoration: BoxDecoration(
                              color: const Color.fromARGB(255, 49, 49, 49),
                              borderRadius: BorderRadius.circular(8.0),
                            ),
                            child: Padding(
                              padding: const EdgeInsets.all(8.0),
                              child: Text(
                                '${_currentPage + 1}/${widget.kosData['gambarKos'].length}',
                                style: const TextStyle(
                                  fontSize: 16.0,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                      Align(
                        alignment: Alignment.bottomRight,
                        child: Padding(
                          padding: const EdgeInsets.all(10.0),
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.white,
                            ),
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => SemuaFotoKosDetail(
                                      kosData: widget.kosData),
                                ),
                              );
                            },
                            child: const Padding(
                              padding: EdgeInsets.all(12.0),
                              child: Text(
                                'Lihat semua foto',
                                style: TextStyle(color: Colors.black),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(
                  height: 10,
                ),
                Padding(
                  padding: const EdgeInsets.only(
                      top: 20.0, bottom: 20.0, left: 15.0, right: 20.0),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          widget.kosData['namaKos'],
                          style: const TextStyle(
                            fontSize: 26,
                            fontWeight: FontWeight.bold,
                          ),
                          overflow: TextOverflow.clip,
                          maxLines: 10,
                        ),
                      ),
                    ],
                  ),
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(
                          top: 0.0, bottom: 0.0, left: 15.0, right: 20.0),
                      child: Container(
                        decoration: BoxDecoration(
                          color: Colors.grey.shade300,
                          borderRadius: BorderRadius.circular(5.0),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(5.0),
                          child: Text(
                            'Kos ' + widget.kosData['jenis'],
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    ),
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.only(
                            top: 0.0, bottom: 0.0, left: 0.0, right: 60.0),
                        child: Row(
                          children: [
                            const Icon(Icons.location_on_outlined, size: 16),
                            const SizedBox(width: 5),
                            Expanded(
                              child: Text(
                                widget.kosData['namaKecamatan'],
                                style: const TextStyle(
                                  fontSize: 14,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                Padding(
                  padding: const EdgeInsets.only(
                      top: 20.0, bottom: 2.0, left: 15.0, right: 15.0),
                  child: Text(
                    widget.kosData['alamat'],
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w300,
                      color: Color.fromARGB(255, 122, 122, 122),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.only(
                      top: 20.0, bottom: 20.0, left: 15.0, right: 2.0),
                  child: Text(
                    'Tersisa ${widget.kosData['jlhKamar']} Kamar',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: Colors.red,
                    ),
                  ),
                ),
                const Divider(
                  thickness: 8,
                  color: Color.fromARGB(255, 236, 236, 236),
                ),
                const Padding(
                  padding: EdgeInsets.only(
                      top: 15.0, bottom: 0.0, left: 15.0, right: 20.0),
                  child: Text(
                    'Spesifikasi tipe kamar',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.only(
                      top: 20.0, bottom: 0.0, left: 15.0, right: 20.0),
                  child: Row(
                    children: [
                      const Icon(Icons.arrow_right, size: 16),
                      const SizedBox(width: 5),
                      Expanded(
                        child: Text(
                          widget.kosData['spektipekamar'],
                          style: const TextStyle(
                            fontSize: 14,
                          ),
                          overflow: TextOverflow.clip,
                          maxLines: 10,
                        ),
                      ),
                    ],
                  ),
                ),
                const Padding(
                  padding: EdgeInsets.all(15.0),
                  child: Divider(
                    thickness: 1,
                    color: Color.fromARGB(255, 236, 236, 236),
                  ),
                ),
                const Padding(
                  padding: EdgeInsets.only(
                      top: 10.0, bottom: 0.0, left: 15.0, right: 20.0),
                  child: Text(
                    'Fasilitas kamar',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.only(
                      top: 20.0, bottom: 0.0, left: 15.0, right: 20.0),
                  child: Row(
                    children: [
                      const Icon(Icons.arrow_right, size: 16),
                      const SizedBox(width: 5),
                      Expanded(
                        child: Text(
                          widget.kosData['fasKamar'],
                          style: const TextStyle(
                            fontSize: 14,
                          ),
                          overflow: TextOverflow.clip,
                          maxLines: 10,
                        ),
                      ),
                    ],
                  ),
                ),
                const Padding(
                  padding: EdgeInsets.all(15.0),
                  child: Divider(
                    thickness: 1,
                    color: Color.fromARGB(255, 236, 236, 236),
                  ),
                ),
                const Padding(
                  padding: EdgeInsets.only(
                      top: 10.0, bottom: 0.0, left: 15.0, right: 20.0),
                  child: Text(
                    'Fasilitas kamar mandi',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.only(
                      top: 20.0, bottom: 20.0, left: 15.0, right: 20.0),
                  child: Row(
                    children: [
                      const Icon(Icons.arrow_right, size: 16),
                      const SizedBox(width: 5),
                      Expanded(
                        child: Text(
                          widget.kosData['fasKamarmandi'],
                          style: const TextStyle(
                            fontSize: 14,
                          ),
                          overflow: TextOverflow.clip,
                          maxLines: 10,
                        ),
                      ),
                    ],
                  ),
                ),
                const Divider(
                  thickness: 8,
                  color: Color.fromARGB(255, 236, 236, 236),
                ),
                const Padding(
                  padding: EdgeInsets.only(
                      top: 10.0, bottom: 0.0, left: 15.0, right: 20.0),
                  child: Text(
                    'Peraturan di kos ini',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.only(
                      top: 20.0, bottom: 20.0, left: 15.0, right: 20.0),
                  child: Row(
                    children: [
                      const Icon(Icons.arrow_right, size: 16),
                      const SizedBox(width: 5),
                      Expanded(
                        child: Text(
                          widget.kosData['peraturan'],
                          style: const TextStyle(
                            fontSize: 14,
                          ),
                          overflow: TextOverflow.clip,
                          maxLines: 10,
                        ),
                      ),
                    ],
                  ),
                ),
                const Divider(
                  thickness: 8,
                  color: Color.fromARGB(255, 236, 236, 236),
                ),
                const Padding(
                  padding: EdgeInsets.only(
                      top: 10.0, bottom: 0.0, left: 15.0, right: 20.0),
                  child: Text(
                    'Fasilitas umum',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.only(
                      top: 20.0, bottom: 0.0, left: 15.0, right: 20.0),
                  child: Row(
                    children: [
                      const Icon(Icons.arrow_right, size: 16),
                      const SizedBox(width: 5),
                      Expanded(
                        child: Text(
                          widget.kosData['fasUmum'],
                          style: const TextStyle(
                            fontSize: 14,
                          ),
                          overflow: TextOverflow.clip,
                          maxLines: 10,
                        ),
                      ),
                    ],
                  ),
                ),
                const Padding(
                  padding: EdgeInsets.all(15.0),
                  child: Divider(
                    thickness: 1,
                    color: Color.fromARGB(255, 236, 236, 236),
                  ),
                ),
                const Padding(
                  padding: EdgeInsets.only(
                      top: 10.0, bottom: 0.0, left: 15.0, right: 20.0),
                  child: Text(
                    'Fasilitas parkir',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.only(
                      top: 20.0, bottom: 20.0, left: 15.0, right: 20.0),
                  child: Row(
                    children: [
                      const Icon(Icons.arrow_right, size: 16),
                      const SizedBox(width: 5),
                      Expanded(
                        child: Text(
                          widget.kosData['fasParkir'],
                          style: const TextStyle(
                            fontSize: 14,
                          ),
                          overflow: TextOverflow.clip,
                          maxLines: 10,
                        ),
                      ),
                    ],
                  ),
                ),
                const Divider(
                  thickness: 8,
                  color: Color.fromARGB(255, 236, 236, 236),
                ),
                const Padding(
                  padding: EdgeInsets.only(
                      top: 10.0, bottom: 0.0, left: 15.0, right: 20.0),
                  child: Text(
                    'Cerita pemilik tentang kos ini',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.only(
                      top: 20.0, bottom: 20.0, left: 15.0, right: 20.0),
                  child: Row(
                    children: [
                      const Icon(Icons.arrow_right, size: 16),
                      const SizedBox(width: 5),
                      Expanded(
                        child: Text(
                          widget.kosData['cerita'],
                          style: const TextStyle(
                            fontSize: 14,
                          ),
                          overflow: TextOverflow.clip,
                          maxLines: 30,
                        ),
                      ),
                    ],
                  ),
                ),
                const Divider(
                  thickness: 8,
                  color: Color.fromARGB(255, 236, 236, 236),
                ),
                const Padding(
                  padding: EdgeInsets.only(
                      top: 10.0, bottom: 0.0, left: 15.0, right: 15.0),
                  child: Text(
                    'Lokasi kos dan lingkungan sekitar',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.only(
                      top: 20.0, bottom: 20.0, left: 20.0, right: 15.0),
                  child: Row(
                    children: [
                      const Icon(Icons.arrow_right, size: 16),
                      const SizedBox(width: 5),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => LokasiScreen(
                                    lokasi: widget.kosData['lokasi']),
                              ),
                            );
                          },
                          child: const Text(
                            'Lihat Peta Lokasi Kos',
                            style: TextStyle(
                              fontSize: 14,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Positioned(
            bottom: 0,
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white,
                boxShadow: [
                  BoxShadow(
                    color: Colors.grey.withOpacity(0.5),
                    spreadRadius: 2,
                    blurRadius: 5,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              height: 60,
              width: MediaQuery.of(context).size.width,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(
                        top: 0.0, bottom: 0.0, left: 15.0, right: 2.0),
                    child: Text(
                      'Rp. ${widget.kosData['harga'].toString()} / bulan',
                      style: TextStyle(
                        fontSize: 16.0,
                        fontWeight: FontWeight.bold,
                        decoration: widget.kosData['hargaPromo'] != null
                            ? TextDecoration.lineThrough
                            : TextDecoration.none,
                      ),
                    ),
                  ),
                  if (widget.kosData['hargaPromo'] != null)
                    Padding(
                      padding: const EdgeInsets.only(
                          top: 0.0, bottom: 0.0, left: 2.0, right: 15.0),
                      child: Text(
                        'Rp. ${widget.kosData['hargaPromo'].toString()} / bulan',
                        style: const TextStyle(
                          fontSize: 16.0,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
