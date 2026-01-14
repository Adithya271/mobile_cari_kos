import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

import '../kosDetail/kos_detail_screen.dart';

class AllKosScreen extends StatefulWidget {
  final String filterData;

  const AllKosScreen({Key? key, required this.filterData}) : super(key: key);

  @override
  _AllKosScreenState createState() => _AllKosScreenState();
}

class _AllKosScreenState extends State<AllKosScreen> {
  List<dynamic> _kosData = [];

  @override
  void initState() {
    super.initState();
    _fetchKosData();
  }

  @override
  void didUpdateWidget(AllKosScreen oldWidget) {
    if (widget.filterData != oldWidget.filterData) {
      _fetchKosData();
    }
    super.didUpdateWidget(oldWidget);
  }

  Future<void> _fetchKosData() async {
    try {
      final apiUrl = Uri.parse('https://adithyainfokos.online/api/allkos');
      final headers = {
        "Content-Type": "application/json",
        "Accept": "application/json",
      };

      final queryParams = {
        'kecamatan': widget.filterData,
        'disetujui': '0',
      };

      final uri = apiUrl.replace(queryParameters: queryParams);

      final response = await http.get(uri, headers: headers);

      if (response.statusCode == 200) {
        final jsonData = json.decode(response.body);
        if (jsonData != null && jsonData['data']['records'] is List<dynamic>) {
          setState(() {
            _kosData = jsonData['data']['records'];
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
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        elevation: 1,
        backgroundColor: Colors.yellow.shade800,
        title: Text(
          widget.filterData,
          style: const TextStyle(fontSize: 18),
        ),
      ),
      body: _kosData.isEmpty
          ? const Center(child: Text('Loading...'))
          : Padding(
              padding: const EdgeInsets.all(6.0),
              child: GridView.builder(
                itemCount: _kosData.length,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  mainAxisSpacing: 8,
                  crossAxisSpacing: 8,
                  childAspectRatio: 200 / 300,
                ),
                itemBuilder: ((context, index) {
                  final kosData = _kosData[index];
                  kosData['disetujui'];
                  kosData['id'];
                  kosData['isPromo'];
                  kosData['pemilikId'];
                  String? gambarPertama = kosData['gambarKos'].split(',')[0];
                  return GestureDetector(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) {
                            return KosDetailScreen(
                              kosData: kosData,
                            );
                          },
                        ),
                      );
                    },
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(10.0),
                      child: SizedBox(
                        width: 195,
                        child: Container(
                          decoration: BoxDecoration(
                            color: Colors.white,
                            border: Border.all(
                              color: Colors.grey.shade300,
                              width: 1.0,
                            ),
                            borderRadius: BorderRadius.circular(10.0),
                          ),
                          child: Column(
                            children: [
                              Container(
                                height: 130,
                                width: 195,
                                decoration: BoxDecoration(
                                  image: DecorationImage(
                                    image: NetworkImage(
                                      "https://adithyainfokos.online/storage/images/$gambarPertama",
                                    ),
                                    fit: BoxFit.cover,
                                  ),
                                ),
                              ),
                              SingleChildScrollView(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.start,
                                      children: [
                                        Padding(
                                          padding: const EdgeInsets.only(
                                            top: 10.0,
                                            bottom: 2.0,
                                            left: 10.0,
                                            right: 30.0,
                                          ),
                                          child: Container(
                                            decoration: BoxDecoration(
                                              color: Colors.grey.shade300,
                                              borderRadius:
                                                  BorderRadius.circular(5.0),
                                            ),
                                            child: Padding(
                                              padding:
                                                  const EdgeInsets.all(5.0),
                                              child: Text(
                                                kosData['jenis'],
                                                style: const TextStyle(
                                                  fontSize: 14,
                                                  fontWeight: FontWeight.bold,
                                                ),
                                              ),
                                            ),
                                          ),
                                        ),
                                        Padding(
                                          padding: const EdgeInsets.only(
                                            top: 10.0,
                                            bottom: 2.0,
                                            left: 4.0,
                                            right: 2.0,
                                          ),
                                          child: Text(
                                            '${'Sisa ${kosData['jlhKamar']}'} Kamar',
                                            style: const TextStyle(
                                              fontSize: 12,
                                              fontStyle: FontStyle.italic,
                                              color: Colors.red,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                    Padding(
                                      padding: const EdgeInsets.only(
                                        top: 7.0,
                                        bottom: 0.0,
                                        left: 10.0,
                                        right: 30.0,
                                      ),
                                      child: Text(
                                        kosData['namaKos'],
                                        style: const TextStyle(
                                          fontSize: 14,
                                        ),
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                    Padding(
                                      padding: const EdgeInsets.only(
                                        top: 5.0,
                                        bottom: 0.0,
                                        left: 10.0,
                                        right: 60.0,
                                      ),
                                      child: Row(
                                        children: [
                                          const Icon(
                                            Icons.location_on_outlined,
                                            size: 16,
                                          ),
                                          const SizedBox(width: 5),
                                          Expanded(
                                            child: Text(
                                              kosData['namaKecamatan'],
                                              style: const TextStyle(
                                                fontSize: 14,
                                                fontWeight: FontWeight.bold,
                                              ),
                                              overflow: TextOverflow.ellipsis,
                                              maxLines: 1,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    Padding(
                                      padding: const EdgeInsets.only(
                                        top: 5.0,
                                        bottom: 0.0,
                                        left: 10.0,
                                        right: 50.0,
                                      ),
                                      child: Text(
                                        kosData['fasUmum'],
                                        style: const TextStyle(
                                          fontSize: 14,
                                          fontWeight: FontWeight.w200,
                                        ),
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                    Padding(
                                      padding: const EdgeInsets.only(
                                        bottom: 0.0,
                                        left: 10.0,
                                        right: 5.0,
                                      ),
                                      child: Text(
                                        'Rp. ${kosData['harga'].toString()} / bulan',
                                        style: TextStyle(
                                          fontSize: 14,
                                          fontWeight: FontWeight.bold,
                                          decoration:
                                              kosData['hargaPromo'] != null
                                                  ? TextDecoration.lineThrough
                                                  : TextDecoration.none,
                                        ),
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
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                }),
              ),
            ),
    );
  }
}
