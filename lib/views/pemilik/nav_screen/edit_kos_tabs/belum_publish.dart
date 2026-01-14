import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:infokos/services/api_services.dart';
import 'dart:convert';

import 'detail_kos_pemilik/detail_kos_pemilik.dart';

class BelumPublishTab extends StatefulWidget {
  const BelumPublishTab({Key? key}) : super(key: key);

  @override
  _BelumPublishTabState createState() => _BelumPublishTabState();
}

class _BelumPublishTabState extends State<BelumPublishTab> {
  List<dynamic> _pemilikKosData = [];

  @override
  void initState() {
    super.initState();
    _fetchPemilikKosData();
  }

  Future<void> _fetchPemilikKosData() async {
    try {
      final apiUrl = Uri.parse('https://adithyainfokos.online/api/belumpublish');

      final queryParams = {
        'pemilikId': APIService.idUser.toString(),
        'disetujui': '1',
      };

      final uri = apiUrl.replace(queryParameters: queryParams);

      final headers = {
        "Content-Type": "application/json",
        "Accept": "application/json",
      };
      print('User ID: $APIService.idUser');

      final response = await http.get(uri, headers: headers);

      if (response.statusCode == 200) {
        final jsonData = json.decode(response.body);
        if (jsonData != null && jsonData['data']['records'] is List<dynamic>) {
          setState(() {
            _pemilikKosData = jsonData['data']['records'];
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

  Future<void> _deleteData(int kosId) async {
    try {
      final apiUrl =
          Uri.parse('https://adithyainfokos.online/api/penginapan/$kosId');
      final headers = {
        "Content-Type": "application/json",
        "Accept": "application/json",
      };

      final response = await http.delete(apiUrl, headers: headers);

      if (response.statusCode == 200) {
        setState(() {
          _pemilikKosData.removeWhere((kosData) => kosData['id'] == kosId);
        });
        print('Data berhasil dihapus');
      } else {
        print('Error: ${response.statusCode}');
      }
    } catch (e) {
      print('Error: $e');
    }
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(
      body: _pemilikKosData.isEmpty
          ? const Center(child: Text('Data tidak ditemukan'))
          : ListView.builder(
              itemCount: _pemilikKosData.length,
              itemBuilder: (context, index) {
                final pemilikKosData = _pemilikKosData[index];
                pemilikKosData['disetujui'];
                String? gambarPertama =
                    pemilikKosData['gambarKos'].split(',')[0];
                return InkWell(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) {
                          return DetailKosPemilik(
                            kosData: pemilikKosData,
                            kosId: pemilikKosData['id'],
                          );
                        },
                      ),
                    );
                  },
                  child: Padding(
                    padding: const EdgeInsets.all(10.0),
                    child: Row(
                      children: [
                        pemilikKosData['gambarKos'].isEmpty
                            ? const Text('Tidak ada gambar')
                            : SizedBox(
                                height: 80,
                                width: 80,
                                child: Image.network(
                                    "https://adithyainfokos.online/storage/images/$gambarPertama"),
                              ),
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.all(8.0),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  pemilikKosData['namaKos'],
                                  style: const TextStyle(
                                    fontSize: 17,
                                    fontWeight: FontWeight.bold,
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                  maxLines: 2,
                                ),
                                Text(
                                  pemilikKosData['tipe'],
                                  style: const TextStyle(
                                    fontSize: 17,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.grey,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        IconButton(
                          onPressed: () {
                            showDialog(
                              context: context,
                              builder: (BuildContext context) {
                                return AlertDialog(
                                  title: const Text('Hapus Kos'),
                                  content: const Text(
                                      'Anda yakin ingin menghapus kos ini?'),
                                  actions: [
                                    TextButton(
                                      onPressed: () {
                                        Navigator.pop(context);
                                      },
                                      child: const Text('Tidak'),
                                    ),
                                    TextButton(
                                      onPressed: () {
                                        _deleteData(pemilikKosData['id']);
                                        Navigator.pop(context);
                                      },
                                      child: const Text('Ya',
                                          style: TextStyle(color: Colors.red)),
                                    ),
                                  ],
                                );
                              },
                            );
                          },
                          icon: const Icon(Icons.delete_forever_rounded),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }
}
