import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:infokos/views/pencari/nav_screen/widgets/cari_input_widget.dart';
import 'package:infokos/views/pencari/inner_screens/all_kos_screen.dart';
import 'package:http/http.dart' as http;

class CariScreen extends StatefulWidget {
  const CariScreen({Key? key}) : super(key: key);

  @override
  _CariScreenState createState() => _CariScreenState();
}

class _CariScreenState extends State<CariScreen> {
  List<String> _kecamatanList = [];

  Future<List<String>> fetchKecamatanList() async {
    final apiUrl = Uri.parse('https://adithyainfokos.online/api/kecamatan');
    final headers = {
      "Content-Type": "application/json",
      "Accept": "application/json",
    };

    final response = await http.get(apiUrl, headers: headers);

    if (response.statusCode == 200) {
      final jsonData = json.decode(response.body);

      if (jsonData != null && jsonData['data']['records'] is List<dynamic>) {
        final List<dynamic> records = jsonData['data']['records'];
        List<String> kecamatanList = [];
        for (var record in records) {
          final namaKecamatan = record['namaKecamatan'];
          if (namaKecamatan is String) {
            kecamatanList.add(namaKecamatan);
          }
        }
        return kecamatanList;
      } else {
        print('Error: Invalid API response');
      }
    } else {
      print('Error: ${response.statusCode}');
    }

    return [];
  }

  @override
  void initState() {
    super.initState();
    fetchKecamatanList().then((kecamatanList) {
      setState(() {
        _kecamatanList = kecamatanList;
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          const SizedBox(
            height: 30,
          ),
          const Padding(
            padding: EdgeInsets.all(8.0),
            child: CariInputWidget(),
          ),
          Expanded(
            child: ListView.builder(
              itemCount: _kecamatanList.length,
              itemBuilder: (context, index) {
                final filterData = _kecamatanList[index];
                return Padding(
                  padding: const EdgeInsets.only(
                    top: 8,
                    left: 15,
                    right: 15,
                    bottom: 8,
                  ),
                  child: SizedBox(
                    height: 50,
                    width: 100,
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: Colors.grey[300]!),
                      ),
                      child: ListTile(
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => AllKosScreen(
                                filterData: filterData,
                              ),
                            ),
                          );
                        },
                        title: Padding(
                          padding: const EdgeInsets.only(
                            top: 0,
                            left: 2,
                            right: 0,
                            bottom: 5,
                          ),
                          child: Text(filterData),
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
