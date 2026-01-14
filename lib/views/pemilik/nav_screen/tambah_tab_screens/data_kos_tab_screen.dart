import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:infokos/provider/kos_provider.dart';
import 'package:infokos/views/pemilik/nav_screen/tambah_tab_screens/lokasi_screen.dart';
import 'package:provider/provider.dart';
import 'package:http/http.dart' as http;

class DataKosTabScreen extends StatefulWidget {
  const DataKosTabScreen({super.key});

  @override
  State<DataKosTabScreen> createState() => _DataKosTabScreenState();
}

class _DataKosTabScreenState extends State<DataKosTabScreen>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  List<String> _kecamatanList = [];
  final List<String> _jeniskosList = ['Campur', 'Putra', 'Putri'];
  final Map<String, String> _promoMap = {
    'ya': '0',
    'tidak': '1',
  };

  String _isPromoValue = 'ya';


  Future<void> _getKecamatan() async {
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
  void initState() {
    _getKecamatan();
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);

    final KosProvider kosProvider = Provider.of<KosProvider>(context);

    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.all(15.0),
        child: SingleChildScrollView(
          child: Column(
            children: [
              TextFormField(
                validator: ((value) {
                  if (value!.isEmpty) {
                    return 'masukkan tipe kamar kos';
                  } else {
                    return null;
                  }
                }),
                onChanged: (value) {
                  kosProvider.getFormData(tipe: value);
                },
                decoration: const InputDecoration(
                  labelText: 'Masukkan Tipe Kamar(Contoh: Tipe A,B,C,dst)',
                ),
              ),
              const SizedBox(
                height: 30,
              ),
              TextFormField(
                validator: ((value) {
                  if (value!.isEmpty) {
                    return 'masukkan nama kos';
                  } else {
                    return null;
                  }
                }),
                onChanged: (value) {
                  kosProvider.getFormData(namaKos: value);
                },
                decoration: const InputDecoration(
                  labelText: 'Masukkan Nama Kos',
                ),
              ),
              const SizedBox(
                height: 30,
              ),
              DropdownButtonFormField(
                hint: const Text('Masukkan Jenis Kos'),
                value: kosProvider.kosData['jenis'],
                items: _jeniskosList.map<DropdownMenuItem<String>>((e) {
                  return DropdownMenuItem(value: e, child: Text(e));
                }).toList(),
                onChanged: (value) {
                  kosProvider.getFormData(jenis: value.toString());
                },
              ),
              const SizedBox(
                height: 30,
              ),
              TextFormField(
                keyboardType: TextInputType.number,
                validator: ((value) {
                  if (value!.isEmpty) {
                    return 'masukkan jumlah kamar';
                  } else {
                    return null;
                  }
                }),
                onChanged: (value) {
                  kosProvider.getFormData(jlhKamar: value);
                },
                decoration: const InputDecoration(
                  labelText: 'Masukkan Jumlah Kamar(Contoh: 0,1,2,dst)',
                ),
              ),
              const SizedBox(
                height: 30,
              ),
              DropdownButtonFormField(
                  hint: const Text('Masukkan Kecamatan'),
                  items: _kecamatanList.map<DropdownMenuItem<String>>((e) {
                    return DropdownMenuItem(value: e, child: Text(e));
                  }).toList(),
                  onChanged: (value) {
                    kosProvider.getFormData(namaKecamatan: value);
                  }),
              const SizedBox(
                height: 30,
              ),
              TextFormField(
                validator: ((value) {
                  if (value!.isEmpty) {
                    return 'masukkan alamat lengkap';
                  } else {
                    return null;
                  }
                }),
                onChanged: (value) {
                  kosProvider.getFormData(alamat: value);
                },
                decoration: const InputDecoration(
                  labelText: 'Masukkan Alamat Lengkap',
                ),
              ),
              const SizedBox(
                height: 20,
              ),
              Row(
                children: [
                  Checkbox(
                    value: _isPromoValue == 'ya', // 'ya' for '0'
                    onChanged: (value) {
                      setState(() {
                        _isPromoValue = value == true
                            ? 'ya'
                            : 'tidak'; //  'ya' for '0', 'tidak' for '1'
                        kosProvider.getFormData(
                            isPromo: _promoMap[_isPromoValue]);
                      });
                    },
                  ),
                  const Text('Kos Lagi Promo?'),
                ],
              ),
              const SizedBox(
                height: 5,
              ),
              TextFormField(
                keyboardType: TextInputType.number,
                validator: ((value) {
                  if (value!.isEmpty) {
                    return 'masukkan harga promo';
                  } else {
                    return null;
                  }
                }),
                onChanged: (value) {
                  kosProvider.getFormData(hargaPromo: value);
                },
                decoration: const InputDecoration(
                  labelText: 'Masukkan Harga Promo',
                ),
              ),
              const SizedBox(
                height: 30,
              ),
              TextFormField(
                keyboardType: TextInputType.number,
                validator: ((value) {
                  if (value!.isEmpty) {
                    return 'masukkan harga kamar';
                  } else {
                    return null;
                  }
                }),
                onChanged: (value) {
                  kosProvider.getFormData(harga: value);
                },
                decoration: const InputDecoration(
                  labelText: 'Masukkan Harga Kamar',
                ),
              ),
              const SizedBox(
                height: 30,
              ),
              TextFormField(
                validator: ((value) {
                  if (value!.isEmpty) {
                    return 'masukkan spesifikasi tipe kamar';
                  } else {
                    return null;
                  }
                }),
                onChanged: (value) {
                  kosProvider.getFormData(spektipekamar: value);
                },
                decoration: const InputDecoration(
                  labelText: 'Masukkan Spesifikasi Tipe Kamar',
                ),
              ),
              const SizedBox(
                height: 30,
              ),
              TextFormField(
                validator: ((value) {
                  if (value!.isEmpty) {
                    return 'masukkan fasilitas kamar';
                  } else {
                    return null;
                  }
                }),
                onChanged: (value) {
                  kosProvider.getFormData(fasKamar: value);
                },
                decoration: const InputDecoration(
                  labelText: 'Masukkan Fasilitas Kamar',
                ),
              ),
              const SizedBox(
                height: 30,
              ),
              TextFormField(
                validator: ((value) {
                  if (value!.isEmpty) {
                    return 'masukkan fasilitas kamar mandi';
                  } else {
                    return null;
                  }
                }),
                onChanged: (value) {
                  kosProvider.getFormData(fasKamarmandi: value);
                },
                decoration: const InputDecoration(
                  labelText: 'Masukkan Fasilitas Kamar Mandi',
                ),
              ),
              const SizedBox(
                height: 30,
              ),
              TextFormField(
                validator: ((value) {
                  if (value!.isEmpty) {
                    return 'masukkan peraturan khusus kamar';
                  } else {
                    return null;
                  }
                }),
                onChanged: (value) {
                  kosProvider.getFormData(peraturan: value);
                },
                decoration: const InputDecoration(
                  labelText: 'Masukkan Peraturan Khusus Kamar',
                ),
              ),
              const SizedBox(
                height: 30,
              ),
              TextFormField(
                validator: ((value) {
                  if (value!.isEmpty) {
                    return 'masukkan fasilitas umum';
                  } else {
                    return null;
                  }
                }),
                onChanged: (value) {
                  kosProvider.getFormData(fasUmum: value);
                },
                decoration: const InputDecoration(
                  labelText: 'Masukkan Fasilitas Umum',
                ),
              ),
              const SizedBox(
                height: 30,
              ),
              TextFormField(
                validator: ((value) {
                  if (value!.isEmpty) {
                    return 'masukkan fasilitas parkir';
                  } else {
                    return null;
                  }
                }),
                onChanged: (value) {
                  kosProvider.getFormData(fasParkir: value);
                },
                decoration: const InputDecoration(
                  labelText: 'Masukkan Fasilitas Parkir',
                ),
              ),
              const SizedBox(
                height: 30,
              ),
              TextFormField(
                validator: ((value) {
                  if (value!.isEmpty) {
                    return 'masukkan cerita pemilik kos';
                  } else {
                    return null;
                  }
                }),
                onChanged: (value) {
                  kosProvider.getFormData(cerita: value);
                },
                maxLines: 5,
                maxLength: 800,
                decoration: InputDecoration(
                  labelText: 'Masukkan Cerita Pemilik Kos',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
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
    );
  }
}
