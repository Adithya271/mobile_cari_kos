import 'package:flutter/material.dart';

import 'package:infokos/utils/login_role.dart';
import 'package:infokos/views/pencari/inner_screens/edit_pencari_profil.dart';

import '../../../services/api_services.dart';

class ProfilPencariScreen extends StatefulWidget {
  const ProfilPencariScreen({Key? key}) : super(key: key);

  @override
  _ProfilPencariScreenState createState() => _ProfilPencariScreenState();
}

class _ProfilPencariScreenState extends State<ProfilPencariScreen> {
  Map<String, dynamic> _data = {};
  bool _isLoading = false;

  Future<void> _fetchUserData() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final response = await APIService.getUserPencari();

      print('Response Body: ${response.toString()}');

      if (response['success']) {
        setState(() {
          _data = response['userData'];
          print('_data: $_data');
          _isLoading = false;
        });
      } else {
        print('Error: ${response['message']}');
        setState(() {
          _isLoading = false;
        });
      }
    } catch (e) {
      print('Error: $e');
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  void initState() {
    super.initState();
    _fetchUserData();
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Profil'),
        ),
        body: const Center(
          child: CircularProgressIndicator(),
        ),
      );
    } else {
      final profilGambar = _data['profilGambar'] ?? APIService.profilGambar;

      return Scaffold(
        appBar: AppBar(
          elevation: 2,
          backgroundColor: Colors.blue,
          centerTitle: true,
          automaticallyImplyLeading: false,
          title: const Text(
            'Profil',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
        ),
        body: Column(
          children: [
            const SizedBox(
              height: 20,
            ),
            Center(
              child: _data['profilGambar'] ?? '' != null
                  ? CircleAvatar(
                      radius: 64,
                      backgroundColor: Colors.blue,
                      backgroundImage: NetworkImage(
                          'https://adithyainfokos.online/storage/images/$profilGambar'),
                    )
                  : const CircleAvatar(
                      radius: 64,
                      backgroundColor: Colors.blue,
                      child: Icon(Icons.person),
                    ),
            ),
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Text(
                APIService.nama,
                style:
                    const TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Text(
                 APIService.userEmail,
                style:
                    const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
              ),
            ),
            Padding(
              padding:
                  const EdgeInsets.only(top: 8, bottom: 0, left: 8, right: 8),
              child: InkWell(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) {
                      return EditPencariProfilScreen(
                        pencariData: _data,
                        profilGambar: profilGambar,
                        idUser: APIService.idUser,
                      );
                    }),
                  );
                },
                child: Container(
                  height: 30,
                  width: MediaQuery.of(context).size.width - 300,
                  decoration: BoxDecoration(
                    color: Colors.yellow.shade800,
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: const Center(
                    child: Text(
                      'Edit Profil',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                    ),
                  ),
                ),
              ),
            ),
            const Padding(
              padding: EdgeInsets.all(15.0),
              child: Divider(
                thickness: 2,
                color: Color.fromARGB(255, 223, 223, 223),
              ),
            ),
            ListTile(
              leading: const Icon(Icons.phone),
              title: Text(
                APIService.nomorHp,
                style:
                    const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
              ),
            ),
            ListTile(
              onTap: () async {
                showDialog(
                  context: context,
                  builder: (BuildContext context) {
                    return AlertDialog(
                      title: const Text('Konfirmasi Keluar'),
                      content: const Text('Anda yakin ingin keluar?'),
                      actions: <Widget>[
                        Container(
                          decoration: BoxDecoration(
                            color: Colors.blue,
                            borderRadius: BorderRadius.circular(5.0),
                          ),
                          child: TextButton(
                            child: const Text(
                              'Tidak',
                              style: TextStyle(
                                color: Colors.white,
                              ),
                            ),
                            onPressed: () {
                              Navigator.of(context).pop();
                            },
                          ),
                        ),
                        Container(
                          decoration: BoxDecoration(
                            color: Colors.yellow.shade700,
                            borderRadius: BorderRadius.circular(5.0),
                          ),
                          child: TextButton(
                            child: const Text(
                              'Ya',
                              style: TextStyle(
                                color: Colors.white,
                              ),
                            ),
                            onPressed: () async {
                              await APIService.logout();
                              Navigator.of(context).pop();
                              Navigator.push(
                                context,
                                MaterialPageRoute(builder: (context) {
                                  return const LoginRoleScreen();
                                }),
                              );
                            },
                          ),
                        ),
                      ],
                    );
                  },
                );
              },
              leading: const Icon(Icons.logout),
              title: const Text('Keluar'),
            ),
          ],
        ),
      );
    }
  }
}
