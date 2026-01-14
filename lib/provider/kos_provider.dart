import 'package:flutter/material.dart';

class KosProvider with ChangeNotifier {
  Map<String, dynamic> kosData = {};

  getFormData({
    String? id,
    String? namaKos,
    String? jlhKamar,
    String? jenis,
    String? namaKecamatan,
    String? alamat,
    String? tipe,
    String? isPromo,
    String? harga,
    String? hargaPromo,
    String? spektipekamar,
    String? fasKamar,
    String? fasKamarmandi,
    String? peraturan,
    String? fasUmum,
    String? fasParkir,
    String? cerita,
    String? lokasi,
    String disetujui = '1',
    double? latitude,
    double? longitude,
    List<String>? gambarKosPaths,
  }) {
    if (namaKos != null) {
      kosData['namaKos'] = namaKos;
    }
    if (jenis != null) {
      kosData['jenis'] = jenis;
    }
    if (jlhKamar != null) {
      kosData['jlhKamar'] = jlhKamar;
    }
    if (namaKecamatan != null) {
      kosData['namaKecamatan'] = namaKecamatan;
    }
    if (alamat != null) {
      kosData['alamat'] = alamat;
    }
    if (tipe != null) {
      kosData['tipe'] = tipe;
    }
    if (isPromo != null) {
      kosData['isPromo'] = isPromo;
    }
    if (harga != null) {
      kosData['harga'] = harga;
    }
    if (hargaPromo != null) {
      kosData['hargaPromo'] = hargaPromo;
    }
    if (spektipekamar != null) {
      kosData['spektipekamar'] = spektipekamar;
    }
    if (fasKamar != null) {
      kosData['fasKamar'] = fasKamar;
    }
    if (fasKamarmandi != null) {
      kosData['fasKamarmandi'] = fasKamarmandi;
    }
    if (peraturan != null) {
      kosData['peraturan'] = peraturan;
    }
    if (fasUmum != null) {
      kosData['fasUmum'] = fasUmum;
    }
    if (fasParkir != null) {
      kosData['fasParkir'] = fasParkir;
    }
    if (cerita != null) {
      kosData['cerita'] = cerita;
    }
    if (lokasi != null) {
      kosData['lokasi'] = lokasi;
    }
    if (latitude != null) {
      kosData['lat'] = latitude;
    }
    if (longitude != null) {
      kosData['long'] = longitude;
    }
    if (gambarKosPaths != null && gambarKosPaths.isNotEmpty) {
      String gambarKosString = gambarKosPaths.join(',');
      kosData['gambarKos'] = gambarKosString;
    } else {
      kosData['gambarKos'] = '';
    }
    kosData['disetujui'] = disetujui;

    notifyListeners();
  }

  clearData() {
    kosData.clear();
    notifyListeners();
  }
}
