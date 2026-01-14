
import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:infokos/provider/kos_provider.dart';
import 'package:infokos/utils/show_snackBar.dart';
import 'package:infokos/views/pemilik/nav_screen/tambah_tab_screens/data_kos_tab_screen.dart';
import 'package:infokos/views/pemilik/nav_screen/tambah_tab_screens/images_tab_scrrens.dart';
import 'package:provider/provider.dart';
import 'package:http/http.dart' as http;

import '../../../services/api_services.dart';

class TambahScreen extends StatelessWidget {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();



  TambahScreen({
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final KosProvider kosProvider = Provider.of<KosProvider>(context);
    return DefaultTabController(
      length: 2,
      child: Form(
        key: _formKey,
        child: Scaffold(
          appBar: AppBar(
            backgroundColor: Colors.blue,
            centerTitle: true,
            automaticallyImplyLeading: false,
            elevation: 0,
            title: const Text(
              'Tambah Kos',
              style: TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.bold,
                letterSpacing: 2,
              ),
            ),
            bottom: const TabBar(tabs: [
              Tab(
                child: Text('Data Kos'),
              ),
              Tab(
                child: Text('Gambar'),
              ),
            ]),
          ),
          body: const TabBarView(
            children: [
              DataKosTabScreen(),
              ImagesTabScreen(),
            ],
          ),
          bottomSheet: Padding(
            padding: const EdgeInsets.all(8.0),
            child: ElevatedButton(
              onPressed: () async {
                EasyLoading.show(status: 'Tunggu Sebentar...');
                if (_formKey.currentState!.validate()) {
                  const url = 'https://adithyainfokos.online/api/penginapan';
                  var request = http.MultipartRequest('POST', Uri.parse(url));

                  // Add headers
                  request.headers['Authorization'] =
                      'Bearer ${APIService.token}';

                  // Add fields
                  request.fields['namaKos'] = kosProvider.kosData['namaKos'];
                  request.fields['jenis'] = kosProvider.kosData['jenis'];
                  request.fields['jlhKamar'] =
                      kosProvider.kosData['jlhKamar'].toString();
                  request.fields['namaKecamatan'] =
                      kosProvider.kosData['namaKecamatan'];
                  request.fields['alamat'] = kosProvider.kosData['alamat'];
                  request.fields['tipe'] = kosProvider.kosData['tipe'];
                  request.fields['isPromo'] = kosProvider.kosData['isPromo'];
                  request.fields['harga'] = kosProvider.kosData['harga'];
                  request.fields['hargaPromo'] =
                      kosProvider.kosData['hargaPromo'];
                  request.fields['spektipekamar'] =
                      kosProvider.kosData['spektipekamar'];
                  request.fields['fasKamar'] = kosProvider.kosData['fasKamar'];
                  request.fields['fasKamarmandi'] =
                      kosProvider.kosData['fasKamarmandi'];
                  request.fields['peraturan'] =
                      kosProvider.kosData['peraturan'];
                  request.fields['fasUmum'] = kosProvider.kosData['fasUmum'];
                  request.fields['fasParkir'] =
                      kosProvider.kosData['fasParkir'];
                  request.fields['cerita'] = kosProvider.kosData['cerita'];
                  request.fields['lokasi'] = kosProvider.kosData['lokasi'];
                  request.fields['pemilikId'] = APIService.idUser.toString();
                  request.fields['disetujui'] = '1';
                  request.fields['gambarKos'] =
                      kosProvider.kosData['gambarKos'];

                  try {
                    final response = await request.send();
                    final responseData = await response.stream.bytesToString();

                    print('Response status code: ${response.statusCode}');
                    print('Response body: $responseData');
                    EasyLoading.dismiss();
                  } catch (e) {
                    print('Error: $e');
                    EasyLoading.dismiss();
                  }
                } else {
                  EasyLoading.dismiss();
                  return showSnack(context, 'Data tidak boleh kosong!');
                }
              },
              child: const Text('Simpan Data Kos'),
            ),
          ),
        ),
      ),
    );
  }
}
