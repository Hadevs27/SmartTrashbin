import 'package:postgres/postgres.dart';

void main() async {
  print('Mencoba koneksi ke Neon DB...');
  try {
    final conn = await Connection.open(
      Endpoint(
        host: 'ep-red-feather-azohtn6i-pooler.c-3.ap-southeast-1.aws.neon.tech',
        port: 5432,
        database: 'neondb',
        username: 'neondb_owner',
        password: 'npg_AtLJv2r3fjKp',
      ),
      settings: const ConnectionSettings(sslMode: SslMode.require),
    );
    print('Berhasil terhubung!');
    final result = await conn.execute("SELECT * FROM users");
    print('Jumlah users di DB: \${result.length}');
    for (final row in result) {
      print('User: \${row[1]} | Pass: \${row[2]}');
    }
    await conn.close();
  } catch (e) {
    print('Error: $e');
  }
}
