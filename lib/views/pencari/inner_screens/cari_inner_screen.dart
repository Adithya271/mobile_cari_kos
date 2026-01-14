import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:infokos/views/pencari/kosDetail/kos_detail_screen.dart';

class CariInnerScreen extends StatefulWidget {
  const CariInnerScreen({Key? key}) : super(key: key);

  @override
  _CariInnerScreenState createState() => _CariInnerScreenState();
}

class _CariInnerScreenState extends State<CariInnerScreen> {
  String _cariValue = '';
  List<Map<String, dynamic>> kosList = [];

  Future<void> getData() async {
    try {
      final apiUrl = Uri.parse('https://adithyainfokos.online/api/carikos');
      final headers = {
        "Content-Type": "application/json",
        "Accept": "application/json",
      };

      final queryParams = {
        'cariValue': _cariValue,
      };

      final uri = apiUrl.replace(queryParameters: queryParams);

      final response = await http.get(uri, headers: headers);

      if (response.statusCode == 200) {
        final jsonData = json.decode(response.body);
        if (jsonData != null && jsonData['data']['records'] is List<dynamic>) {
          setState(() {
            kosList = (jsonData['data']['records'] as List<dynamic>)
                .map((record) => Map<String, dynamic>.from(record))
                .toList();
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
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        iconTheme: const IconThemeData(
          color: Colors.black, // warna tombol back
        ),
        title: TextFormField(
          onChanged: (value) {
            setState(() {
              _cariValue = value;
            });
            getData(); // Call the API whenever the _cariValue changes
          },
          decoration: InputDecoration(
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
            hintText: 'Cari kos disini',
            prefixIcon: const Icon(
              Icons.search,
              color: Colors.black,
            ),
            border: OutlineInputBorder(
              borderSide: BorderSide(
                color: Colors.grey.shade300,
                width: 1.0,
              ),
              borderRadius: BorderRadius.circular(5.0),
            ),
          ),
        ),
      ),
      body: _cariValue == ''
          ? const Center(
              child: Text(
                'Cari Kos',
                style: TextStyle(fontSize: 20),
              ),
            )
          : ListView.builder(
              itemCount: kosList.length,
              itemBuilder: (ctx, index) {
                final kosData = kosList[index];
                String? gambarPertama = kosData['gambarKos'].split(',')[0];
                if (kosData['namaKos']
                        .toLowerCase()
                        .contains(_cariValue.toLowerCase()) ||
                    kosData['alamat']
                        .toLowerCase()
                        .contains(_cariValue.toLowerCase()) ||
                    kosData['namaKecamatan']
                        .toLowerCase()
                        .contains(_cariValue.toLowerCase())) {
                  return Padding(
                    padding: const EdgeInsets.all(12.0),
                    child: GestureDetector(
                      onTap: () {
                        Navigator.push(context,
                            MaterialPageRoute(builder: (context) {
                          return KosDetailScreen(kosData: kosData);
                        }));
                      },
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(8.0),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            SizedBox(
                              height: 150,
                              width: 100,
                              child: Container(
                                height: 130,
                                width: 200,
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(8.0),
                                  image: DecorationImage(
                                    image: NetworkImage(
                                      "https://adithyainfokos.online/storage/images/$gambarPertama",
                                    ),
                                    fit: BoxFit.cover,
                                  ),
                                ),
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.only(
                                  top: 10, bottom: 10, right: 10, left: 10),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Container(
                                        decoration: BoxDecoration(
                                          color: Colors.grey.shade300,
                                          borderRadius:
                                              BorderRadius.circular(5.0),
                                        ),
                                        child: Padding(
                                          padding: const EdgeInsets.all(5.0),
                                          child: Text(
                                            kosData['jenis'],
                                            style: const TextStyle(
                                              fontSize: 14,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 10),
                                      Text(
                                        '${'Sisa ${kosData['jlhKamar']}'} Kamar',
                                        style: const TextStyle(
                                          fontSize: 12,
                                          fontStyle: FontStyle.italic,
                                          color: Colors.red,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 10),
                                  SizedBox(
                                    width: 200,
                                    child: Text(
                                      kosData['namaKos'],
                                      style: const TextStyle(
                                        fontSize: 14,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 5),
                                  Row(
                                    children: [
                                      const Icon(Icons.location_on_outlined,
                                          size: 16, color: Colors.black),
                                      const SizedBox(width: 5),
                                      Text(
                                        kosData['namaKecamatan'],
                                        style: const TextStyle(
                                          fontSize: 14,
                                          fontWeight: FontWeight.bold,
                                        ),
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 5),
                                  SizedBox(
                                    width: 200,
                                    child: Text(
                                      kosData['fasUmum'],
                                      style: const TextStyle(
                                        fontSize: 12,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 5),
                                  Text(
                                    '${'Rp.' + kosData['harga']}/bulan',
                                    style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.bold,
                                      decoration: kosData['hargaPromo'] != null
                                          ? TextDecoration.lineThrough
                                          : TextDecoration.none,
                                    ),
                                  ),
                                  if (kosData['hargaPromo'] != null)
                                    Padding(
                                      padding: const EdgeInsets.only(
                                        top: 2.0,
                                        bottom: 0.0,
                                        left: 10.0,
                                        right: 5.0,
                                      ),
                                      child: Text(
                                        'Promo Rp. ${kosData['hargaPromo'].toString()} / bulan',
                                        style: const TextStyle(
                                          fontSize: 12,
                                          color: Colors.red,
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                            )
                          ],
                        ),
                      ),
                    ),
                  );
                } else {
                  return const SizedBox();
                }
              },
            ),
    );
  }
}
