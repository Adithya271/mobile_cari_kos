import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

import 'package:infokos/views/pencari/nav_screen/widgets/home_kos.dart';
import 'package:infokos/views/pencari/nav_screen/widgets/main_kos_widget.dart';

class PromosiWidget extends StatefulWidget {
  const PromosiWidget({Key? key}) : super(key: key);

  @override
  State<PromosiWidget> createState() => _PromosiWidgetState();
}

class _PromosiWidgetState extends State<PromosiWidget> {
  String? _selectedFilter;
  List<String> _kecamatanList = [];

  @override
  void initState() {
    super.initState();
    _fetchKecamatanData();
  }

  Future<void> _fetchKecamatanData() async {
    final apiUrl = Uri.parse('https://adithyainfokos.online/api/kecamatan');
    final headers = {
      "Content-Type": "application/json",
      "Accept": "application/json",
    };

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
        });
      } else {
        print('Error: Invalid API response');
      }
    } else {
      print('Error: ${response.statusCode}');
    }
  }

  @override
  Widget build(BuildContext context) {
    List<DropdownMenuItem<String>> dropdownItems = [];
    dropdownItems.add(
      const DropdownMenuItem(
        value: null,
        child: Text(
          'Semua Kecamatan',
          style: TextStyle(
            fontSize: 14,
          ),
        ),
      ),
    );

    for (int i = 0; i < _kecamatanList.length; i++) {
      final namaKecamatan = _kecamatanList[i];
      dropdownItems.add(
        DropdownMenuItem(
          value: namaKecamatan,
          child: Text(
            namaKecamatan,
            style: const TextStyle(
              fontSize: 14,
            ),
          ),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(
          height: 10,
        ),
        const Padding(
          padding:
              EdgeInsets.only(top: 3.0, bottom: 0.0, left: 20.0, right: 20.0),
          child: Text(
            'Promo Kos',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        const SizedBox(
          height: 5,
        ),
        Padding(
          padding: const EdgeInsets.only(
              top: 6.0, bottom: 15.0, left: 20.0, right: 20.0),
          child: SizedBox(
            height: 38,
            child: Row(
              children: [
                Expanded(
                  child: DropdownButton<String>(
                    isExpanded: true,
                    value: _selectedFilter,
                    items: dropdownItems,
                    onChanged: (String? value) {
                      setState(() {
                        _selectedFilter = value;
                      });
                      print(_selectedFilter);
                    },
                    hint: const Text(
                      'Pilih Kecamatan',
                      style: TextStyle(
                        color: Colors.grey,
                        fontSize: 14,
                      ),
                    ),
                    icon: const Icon(Icons.keyboard_arrow_down),
                  ),
                ),
              ],
            ),
          ),
        ),
        if (_selectedFilter == null || _selectedFilter == '')
          const MainKosWidget()
        else if (_selectedFilter != null && _selectedFilter != '')
          HomeKosWidget(namaKecamatan: _selectedFilter!),
      ],
    );
  }
}
