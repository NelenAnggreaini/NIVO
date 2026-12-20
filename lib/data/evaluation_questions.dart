import '../models/evaluation_question.dart';

EvaluationQuestion _question(
  int subtopicIndex,
  String prompt,
  List<String> options,
  int correctOption,
  String explanation,
  {QuestionDifficulty difficulty = QuestionDifficulty.medium}
) => EvaluationQuestion(
  subtopicIndex: subtopicIndex,
  prompt: prompt,
  options: options,
  correctOption: correctOption,
  explanation: explanation,
  difficulty: difficulty,
);

final List<List<EvaluationQuestion>> evaluationQuestionBanks = [
  [
    _question(
      0,
      'Apa perbedaan utama logika pemrograman dan penulisan kode?',
      [
        'Logika menyusun solusi, kode menerjemahkannya ke bahasa tertentu',
        'Logika hanya dipakai untuk desain warna',
        'Kode dapat berjalan tanpa instruksi yang tersusun',
        'Logika dan kode selalu berarti hal yang sama',
      ],
      0,
      'Logika merumuskan urutan dan keputusan penyelesaian masalah sebelum '
          'diterjemahkan ke sintaks bahasa pemrograman.',
      difficulty: QuestionDifficulty.easy,
    ),
    _question(
      0,
      'Program menghitung kembalian dengan mengurangi harga dari uang bayar. '
          'Apa yang perlu dilakukan jika uang bayar lebih kecil?',
      [
        'Tetap tampilkan angka kembalian positif',
        'Kenali bahwa pembayaran belum cukup',
        'Mengalikan harga dengan uang bayar',
        'Mengabaikan nilai harga',
      ],
      1,
      'Pemeriksaan logis perlu menangani kondisi pembayaran kurang agar program '
          'tidak menyajikan kembalian yang salah.',
    ),
    _question(
      0,
      'Mengapa solusi perlu diuji dengan beberapa nilai, termasuk nilai batas?',
      [
        'Agar program selalu memiliki kode lebih panjang',
        'Untuk memastikan langkah dan keputusan menghasilkan jawaban benar',
        'Supaya semua kesalahan sintaks hilang otomatis',
        'Untuk menggantikan kebutuhan memahami masalah',
      ],
      1,
      'Kasus normal dan batas dapat mengungkap kekeliruan urutan atau syarat '
          'yang tidak tampak dari satu contoh saja.',
      difficulty: QuestionDifficulty.hard,
    ),
    _question(
      1,
      'Membagi masalah besar menjadi beberapa bagian kecil disebut …',
      ['Abstraksi', 'Dekomposisi', 'Kompilasi', 'Deklarasi'],
      1,
      'Dekomposisi menyederhanakan masalah dengan memecahnya menjadi bagian '
          'yang lebih kecil dan mudah dikelola.',
      difficulty: QuestionDifficulty.easy,
    ),
    _question(
      1,
      'Saat menghitung ongkos perjalanan, informasi jarak dan tarif penting. '
          'Mengabaikan warna kendaraan merupakan contoh …',
      ['Pengenalan kesalahan', 'Abstraksi', 'Perulangan', 'Pemberian nilai'],
      1,
      'Abstraksi memilih informasi yang berpengaruh pada tujuan dan '
          'mengabaikan rincian yang tidak relevan.',
    ),
    _question(
      1,
      'Menemukan bahwa tiap mata kuliah memiliki nama, kode, dan jadwal '
          'merupakan contoh …',
      [
        'Pengenalan pola',
        'Percabangan bertingkat',
        'Penghentian program',
        'Konversi tipe data',
      ],
      0,
      'Pengenalan pola mencari kesamaan struktur agar informasi serupa dapat '
          'diproses dengan cara yang sama.',
    ),
    _question(
      2,
      'Dalam program menghitung luas persegi panjang, pasangan input yang '
          'paling tepat adalah …',
      [
        'Panjang dan lebar',
        'Luas dan hasil akhir',
        'Warna dan nama pengguna',
        'Pesan keluaran dan label',
      ],
      0,
      'Panjang dan lebar merupakan data yang diperlukan untuk menghitung luas.',
    ),
    _question(
      2,
      'Jika program menerima harga dan jumlah barang lalu mengalikannya, '
          'perkalian tersebut termasuk tahap …',
      ['Input', 'Proses', 'Output', 'Penyimpanan permanen'],
      1,
      'Perkalian mengolah data yang diterima, sehingga merupakan proses.',
    ),
    _question(
      2,
      'Program telah menghitung total belanja. Output yang paling jelas adalah …',
      [
        'Menampilkan “Total pembayaran: Rp...”',
        'Menampilkan angka tanpa keterangan',
        'Meminta harga lagi tanpa alasan',
        'Menghapus jumlah barang',
      ],
      0,
      'Label membuat pengguna memahami arti angka yang ditampilkan sebagai '
          'hasil perhitungan.',
    ),
    _question(
      2,
      'Program menerima harga Rp80.000 dan diskon 10%, menghitung potongan, '
          'lalu menampilkan harga akhir. Manakah urutan IPO yang tepat?',
      [
        'Input harga dan diskon; proses menghitung harga akhir; output harga akhir',
        'Input harga akhir; proses menampilkan diskon; output harga dan diskon',
        'Input potongan; proses menampilkan harga; output diskon',
        'Input hasil akhir; proses meminta harga; output tanpa perhitungan',
      ],
      0,
      'Harga dan persentase diskon adalah input, perhitungan potongan dan harga '
          'akhir adalah proses, lalu harga akhir ditampilkan sebagai output.',
    ),
  ],
  [
    _question(
      0,
      'Manakah karakteristik penting algoritma yang baik?',
      [
        'Langkah tidak terbatas agar selalu fleksibel',
        'Instruksi jelas dan proses akhirnya dapat dicapai',
        'Hanya dapat ditulis dalam satu bahasa pemrograman',
        'Tidak perlu menghasilkan keluaran',
      ],
      1,
      'Algoritma perlu memiliki langkah yang jelas, dapat dilakukan, dan '
          'berakhir untuk menyelesaikan masalah.',
      difficulty: QuestionDifficulty.easy,
    ),
    _question(
      0,
      'Algoritma pemeriksaan nilai tidak pernah mengubah kondisi dan tidak '
          'memiliki jalan keluar. Masalah utamanya adalah …',
      [
        'Algoritma pasti terlalu singkat',
        'Perulangan dapat berjalan tanpa akhir',
        'Input berubah menjadi output',
        'Simbol flowchart salah bentuk',
      ],
      1,
      'Proses berulang harus memiliki kondisi berhenti yang dapat dicapai.',
    ),
    _question(
      0,
      'Cara yang tepat memeriksa algoritma pencari nilai terbesar dari dua '
          'angka adalah …',
      [
        'Mencobanya hanya pada angka yang berbeda jauh',
        'Menelusuri beberapa input termasuk dua angka yang sama',
        'Menghapus langkah perbandingan',
        'Menganggap hasilnya benar tanpa pengujian',
      ],
      1,
      'Kasus ketika nilai sama membantu memastikan seluruh kemungkinan '
          'ditangani algoritma.',
      difficulty: QuestionDifficulty.hard,
    ),
    _question(
      1,
      'Tujuan utama pseudocode adalah …',
      [
        'Menuliskan logika dengan cara ringkas tanpa terikat sintaks bahasa',
        'Menggantikan seluruh proses pengujian program',
        'Menggambar simbol keputusan saja',
        'Menjalankan program langsung di komputer',
      ],
      0,
      'Pseudocode membantu menjelaskan algoritma sebelum diterjemahkan ke '
          'bahasa pemrograman tertentu.',
      difficulty: QuestionDifficulty.easy,
    ),
    _question(
      1,
      'Pada pseudocode, mengapa instruksi “proses data” kurang baik?',
      [
        'Terlalu rinci untuk dipahami',
        'Tidak menjelaskan tindakan yang harus dilakukan',
        'Selalu berarti perulangan',
        'Tidak boleh menggunakan kata kerja',
      ],
      1,
      'Instruksi harus cukup spesifik supaya pembaca memahami pengolahan '
          'yang dimaksud.',
    ),
    _question(
      1,
      'Indentasi pada pseudocode paling berguna untuk …',
      [
        'Menunjukkan instruksi yang termasuk dalam kondisi atau pengulangan',
        'Mengubah nilai angka menjadi teks',
        'Menentukan warna diagram',
        'Menyembunyikan akhir algoritma',
      ],
      0,
      'Indentasi memperjelas struktur blok dan hubungan instruksi di dalamnya.',
    ),
    _question(
      2,
      'Simbol flowchart yang umumnya dipakai untuk memeriksa kondisi dan '
          'membuat cabang adalah …',
      [
        'Simbol keputusan berbentuk belah ketupat',
        'Simbol awal/akhir berbentuk oval',
        'Simbol proses berbentuk persegi panjang',
        'Garis tanpa arah',
      ],
      0,
      'Simbol keputusan menunjukkan pemeriksaan kondisi yang dapat memiliki '
          'lebih dari satu jalur.',
    ),
    _question(
      2,
      'Apa fungsi panah pada flowchart?',
      [
        'Menunjukkan arah perpindahan antar langkah',
        'Menandai tipe data teks',
        'Menghitung jumlah proses',
        'Mengganti simbol awal dan akhir',
      ],
      0,
      'Panah memperlihatkan urutan alur dari satu simbol ke simbol berikutnya.',
    ),
    _question(
      2,
      'Pada flowchart kelulusan, cabang dari keputusan nilai sebaiknya …',
      [
        'Diberi label seperti “Memenuhi” dan “Belum memenuhi”',
        'Tidak dihubungkan dengan langkah lain',
        'Keduanya menuju keluaran yang sama tanpa alasan',
        'Menghilangkan simbol akhir',
      ],
      0,
      'Label pada cabang keputusan menjelaskan hasil pemeriksaan dan '
          'membuat diagram mudah ditelusuri.',
    ),
    _question(
      1,
      'Perhatikan pseudocode: `BACA x; y <- x * 2; TULIS y + 1`. Jika x bernilai '
          '4, nilai yang ditampilkan adalah …',
      ['8', '9', '10', '5'],
      1,
      'Pseudocode menggandakan x menjadi 8, lalu menambahkan 1 sehingga '
          'keluarannya 9.',
    ),
  ],
  [
    _question(
      0,
      'Nilai jumlah barang dapat bertambah selama pengguna memilih item. '
          'Nilai tersebut paling tepat disimpan sebagai …',
      ['Konstanta', 'Variabel', 'Simbol flowchart', 'Komentar'],
      1,
      'Jumlah barang berubah selama program berjalan, sehingga sesuai '
          'disimpan dalam variabel.',
      difficulty: QuestionDifficulty.easy,
    ),
    _question(
      0,
      'Mengapa nama `jumlahBuku` lebih informatif daripada `x`?',
      [
        'Nama itu menjelaskan data yang disimpan',
        'Nama itu membuat nilai selalu benar',
        'Nama itu mengubah variabel menjadi konstanta',
        'Nama itu menghilangkan kebutuhan tipe data',
      ],
      0,
      'Nama bermakna membantu pembaca memahami tujuan nilai tanpa menelusuri '
          'seluruh program.',
    ),
    _question(
      0,
      'Nilai yang tidak semestinya berubah selama perhitungan, seperti batas '
          'gratis ongkir, cocok dinyatakan sebagai …',
      ['Konstanta', 'Input sementara', 'Operator logika', 'Hasil Boolean'],
      0,
      'Konstanta menandai nilai tetap dan mencegah perubahan yang tidak '
          'disengaja.',
    ),
    _question(
      1,
      'Tipe data paling sesuai untuk menyimpan keadaan “sudah membayar” '
          'adalah …',
      ['String', 'bool', 'double', 'List'],
      1,
      'Keadaan ya atau tidak direpresentasikan dengan Boolean, yaitu true '
          'atau false.',
      difficulty: QuestionDifficulty.easy,
    ),
    _question(
      1,
      'Input berisi teks “25”. Apa yang diperlukan sebelum menggunakannya '
          'dalam penjumlahan numerik?',
      [
        'Mengubah atau mem-parsenya sebagai angka dengan penanganan kegagalan',
        'Mengubahnya menjadi ikon',
        'Menghapus seluruh karakter',
        'Menyimpannya sebagai kondisi Boolean',
      ],
      0,
      'Teks angka tetap berupa String sampai dikonversi; konversi juga perlu '
          'menangani input yang bukan angka.',
    ),
    _question(
      1,
      'Tipe data yang sesuai untuk menyimpan pesan nama mahasiswa adalah …',
      ['bool', 'String', 'int saja', 'Operator'],
      1,
      'String digunakan untuk menyimpan teks seperti nama atau pesan.',
    ),
    _question(
      2,
      'Operator apa yang lazim digunakan untuk menguji apakah jumlah barang '
          'minimal tiga?',
      ['jumlah >= 3', 'jumlah + 3', 'jumlah * 3', 'jumlah = 3'],
      0,
      'Operator >= membandingkan nilai dan menghasilkan benar jika jumlah '
          'sama dengan atau lebih besar dari tiga.',
    ),
    _question(
      2,
      'Kondisi “jumlah minimal tiga dan pelanggan anggota” menggunakan '
          'operator logika …',
      ['OR', 'AND', 'NOT', 'Sisa bagi'],
      1,
      'AND mensyaratkan kedua kondisi benar agar hasil gabungannya benar.',
      difficulty: QuestionDifficulty.hard,
    ),
    _question(
      2,
      'Jika `17 % 2` menghasilkan 1, apakah 17 genap?',
      [
        'Ya, karena sisa pembagian bukan nol',
        'Tidak, karena bilangan genap bersisa nol saat dibagi dua',
        'Ya, operator % selalu menghasilkan Boolean',
        'Tidak dapat ditentukan tanpa perkalian',
      ],
      1,
      'Bilangan genap habis dibagi dua sehingga sisanya nol.',
    ),
    _question(
      2,
      'Jika `nilai = 4 + 3 * 2` dan `lulus = nilai >= 10 OR bonus`, dengan '
          '`bonus = false`, nilai `lulus` adalah …',
      ['true', 'false', '10', '14'],
      0,
      'Perkalian dikerjakan lebih dulu sehingga nilai menjadi 10. Kondisi '
          '`nilai >= 10` benar; benar OR false menghasilkan true.',
      difficulty: QuestionDifficulty.hard,
    ),
  ],
  [
    _question(
      0,
      'Jenis nilai yang dihasilkan oleh kondisi `nilai >= 60` adalah …',
      ['Teks', 'Boolean', 'Daftar', 'Bilangan pecahan saja'],
      1,
      'Perbandingan menghasilkan nilai benar atau salah yang disebut Boolean.',
      difficulty: QuestionDifficulty.easy,
    ),
    _question(
      0,
      'Syarat “usia minimal 18 tahun” harus menerima nilai tepat 18. '
          'Operator yang sesuai adalah …',
      ['usia > 18', 'usia >= 18', 'usia < 18', 'usia != 18'],
      1,
      'Operator >= mencakup nilai 18 dan seluruh nilai yang lebih besar.',
    ),
    _question(
      0,
      'Sebuah akses diberikan jika akun aktif DAN kata sandi benar. Jika salah '
          'satu syarat tidak terpenuhi, akses seharusnya …',
      [
        'Tetap diberikan',
        'Tidak diberikan',
        'Selalu diberikan untuk akun baru',
        'Berubah menjadi nilai angka',
      ],
      1,
      'AND hanya benar jika kedua syarat benar, sehingga kegagalan salah '
          'satunya menolak akses.',
    ),
    _question(
      1,
      'Apa yang dilakukan ELSE pada struktur IF-ELSE?',
      [
        'Menjalankan tindakan alternatif ketika kondisi IF salah',
        'Mengulang kondisi selamanya',
        'Menghapus nilai kondisi',
        'Mendeklarasikan tipe data',
      ],
      0,
      'ELSE menyediakan jalur untuk keadaan ketika kondisi IF tidak terpenuhi.',
      difficulty: QuestionDifficulty.easy,
    ),
    _question(
      1,
      'Jika nilai 59 dinyatakan lulus dengan syarat `nilai >= 60`, bagian '
          'yang paling mungkin salah adalah …',
      [
        'Batas atau cabang kondisi kelulusan',
        'Warna simbol flowchart',
        'Nama file program',
        'Jumlah variabel teks',
      ],
      0,
      'Nilai 59 tidak memenuhi syarat minimal 60, sehingga kondisi atau '
          'pemetaan cabang perlu diperiksa.',
    ),
    _question(
      1,
      'Kapan rangkaian ELSE IF lebih sesuai daripada satu IF sederhana?',
      [
        'Saat terdapat beberapa kategori kondisi yang saling berurutan',
        'Saat tidak ada keputusan sama sekali',
        'Saat program hanya menampilkan teks tetap',
        'Saat nilai tidak pernah berubah',
      ],
      0,
      'ELSE IF memungkinkan program memeriksa beberapa pilihan secara '
          'berurutan dan memilih cabang yang cocok.',
    ),
    _question(
      2,
      'Apa tujuan percabangan bertingkat?',
      [
        'Memeriksa keputusan lanjutan hanya pada jalur tertentu',
        'Menghilangkan semua kondisi',
        'Mengulang instruksi dengan penghitung',
        'Mengubah pseudocode menjadi diagram',
      ],
      0,
      'Kondisi di dalam cabang digunakan ketika keputusan berikutnya '
          'bergantung pada hasil keputusan sebelumnya.',
    ),
    _question(
      2,
      'Dalam IF bertingkat, mengapa indentasi perlu dijaga konsisten?',
      [
        'Agar hubungan antara kondisi dan instruksi di dalamnya jelas',
        'Agar kondisi tidak perlu diuji',
        'Agar semua cabang dijalankan bersamaan',
        'Agar nilai Boolean menjadi teks',
      ],
      0,
      'Indentasi memperlihatkan blok instruksi yang dimiliki tiap kondisi '
          'dan meningkatkan keterbacaan.',
    ),
    _question(
      2,
      'Saat menguji percabangan bertingkat status ujian, kumpulan kasus '
          'yang paling bermanfaat adalah …',
      [
        'Hanya satu nilai tengah',
        'Nilai di bawah batas, tepat pada batas, dan di atas batas',
        'Hanya nama mahasiswa',
        'Nilai yang sama berulang tanpa kondisi berbeda',
      ],
      1,
      'Kasus batas serta nilai di kedua sisinya membantu memastikan setiap '
          'cabang bekerja dan tidak ada batas yang keliru.',
      difficulty: QuestionDifficulty.hard,
    ),
    _question(
      2,
      'Jika nilai minimal 60, program memeriksa tugas: tampilkan "Lengkap" '
          'bila tugas lengkap atau "Lengkapi tugas" bila belum lengkap. Jika '
          'nilai di bawah 60, tampilkan "Belum lulus". Apa keluaran untuk '
          'nilai 75 dan tugas belum lengkap?',
      ['Lengkap', 'Lengkapi tugas', 'Belum lulus', 'Tidak ada keluaran'],
      1,
      'Nilai 75 melewati kondisi pertama, lalu program memeriksa tugasLengkap. '
          'Karena nilainya false, cabang ELSE di dalam IF dijalankan.',
      difficulty: QuestionDifficulty.hard,
    ),
  ],
  [
    _question(
      0,
      'Apa alasan utama menggunakan perulangan untuk memproses daftar?',
      [
        'Agar instruksi yang sama tidak perlu ditulis satu per satu',
        'Agar program tidak membutuhkan input',
        'Agar semua kondisi menjadi benar',
        'Agar hasil tidak perlu diuji',
      ],
      0,
      'Perulangan menggunakan kembali langkah yang sama untuk setiap data '
          'dalam daftar.',
      difficulty: QuestionDifficulty.easy,
    ),
    _question(
      0,
      'Apa risiko jika kondisi perulangan selalu benar dan tidak ada jalan '
          'keluar?',
      [
        'Program dapat mengulang tanpa akhir',
        'Output selalu berupa teks',
        'Variabel menjadi konstanta',
        'Input otomatis berubah menjadi nol',
      ],
      0,
      'Perulangan membutuhkan kondisi berhenti yang dapat dicapai untuk '
          'menghindari loop tak berujung.',
    ),
    _question(
      0,
      'Untuk memeriksa sepuluh nama, kondisi berhenti yang paling masuk akal '
          'adalah …',
      [
        'Berhenti setelah seluruh sepuluh nama diperiksa',
        'Berhenti setelah nama pertama dibaca',
        'Tidak pernah mengubah penghitung',
        'Mengulang hanya saat daftar kosong',
      ],
      0,
      'Jumlah data yang tersisa menjadi dasar untuk menghentikan pemrosesan '
          'setelah semua nama selesai diperiksa.',
    ),
    _question(
      1,
      'Kapan perulangan FOR umumnya menjadi pilihan yang jelas?',
      [
        'Jumlah pengulangan sudah diketahui',
        'Tidak ada langkah yang diulang',
        'Kondisi tidak pernah diperiksa',
        'Program harus selalu berjalan tanpa akhir',
      ],
      0,
      'FOR lazim digunakan ketika jumlah putaran atau rentang nilai '
          'pengulangan sudah ditentukan.',
      difficulty: QuestionDifficulty.easy,
    ),
    _question(
      1,
      'Kapan WHILE sesuai digunakan?',
      [
        'Saat pengulangan berlangsung selama kondisi tertentu benar',
        'Saat harus menjalankan tepat satu instruksi tanpa pemeriksaan',
        'Saat nilai akhir sudah selalu diketahui',
        'Saat tidak ada kondisi berhenti',
      ],
      0,
      'WHILE memeriksa kondisi dan menjalankan badan selama kondisi itu '
          'tetap benar.',
    ),
    _question(
      1,
      'Penghitung FOR dimulai dari 1 dan bertambah satu hingga `i <= 5`. '
          'Berapa kali badan dijalankan?',
      ['4 kali', '5 kali', '6 kali', 'Tidak dapat berjalan'],
      1,
      'Nilai i yang memenuhi syarat adalah 1, 2, 3, 4, dan 5, sehingga '
          'terdapat lima putaran.',
      difficulty: QuestionDifficulty.hard,
    ),
    _question(
      2,
      'Mengapa algoritma rata-rata perlu menangani jumlah data nol?',
      [
        'Agar program tidak membagi total dengan nol',
        'Agar semua nilai menjadi negatif',
        'Agar perulangan berjalan tanpa akhir',
        'Agar output selalu berupa nama',
      ],
      0,
      'Rata-rata tidak dapat dihitung dengan membagi total oleh nol; '
          'keadaan daftar kosong harus ditangani.',
    ),
    _question(
      2,
      'Untuk menghitung total nilai yang jumlahnya sudah diketahui, '
          'perulangan mana paling langsung digunakan?',
      ['FOR', 'WHILE tanpa kondisi', 'IF tanpa ELSE', 'Flowchart saja'],
      0,
      'FOR cocok ketika banyak nilai yang harus diproses sudah diketahui.',
    ),
    _question(
      2,
      'Rata-rata dari nilai 60 dan 80 adalah …',
      ['60', '70', '80', '140'],
      1,
      'Jumlahnya 140 dan dibagi dua data, sehingga rata-ratanya 70.',
    ),
    _question(
      2,
      'Algoritma menetapkan `total = 0`, lalu untuk setiap nilai dalam '
          '`[4, 6, 8]` menambahkan nilai tersebut ke total. Berapa total '
          'yang ditampilkan setelah perulangan?',
      ['14', '18', '24', '6'],
      1,
      'Perulangan menjumlahkan ketiga nilai: 4 + 6 + 8 = 18.',
    ),
  ],
];

List<EvaluationQuestion> evaluationQuestionsFor(int materialIndex) {
  RangeError.checkValidIndex(
    materialIndex,
    evaluationQuestionBanks,
    'materialIndex',
  );
  return evaluationQuestionBanks[materialIndex];
}

RemedialQuestion _remedial(
  int subtopicIndex,
  String prompt,
  List<String> options,
  int correctOption,
  String explanation,
) => RemedialQuestion(
  subtopicIndex: subtopicIndex,
  prompt: prompt,
  options: options,
  correctOption: correctOption,
  explanation: explanation,
);

final List<List<List<RemedialQuestion>>> remedialQuestionBanks = [
  [
    [
      _remedial(
        0,
        'Komputer melakukan tugas berdasarkan …',
        [
          'Instruksi yang diberikan',
          'Dugaan terhadap maksud pengguna',
          'Warna antarmuka',
          'Ukuran layar',
        ],
        0,
        'Program menjalankan instruksi; komputer tidak menebak maksud.',
      ),
      _remedial(
        0,
        'Langkah awal yang paling membantu sebelum menulis kode adalah …',
        [
          'Memahami masalah dan merumuskan solusinya',
          'Memilih warna tombol',
          'Menyalin kode tanpa memeriksa',
          'Menghapus semua input',
        ],
        0,
        'Memahami masalah membuat solusi dan kode yang ditulis sesuai tujuan.',
      ),
      _remedial(
        0,
        'Apa yang sebaiknya dilakukan saat hasil hitungan program keliru?',
        [
          'Periksa urutan langkah dan uji dengan data lain',
          'Mengubah semua nama variabel',
          'Mengabaikan hasil',
          'Menambahkan perulangan tanpa tujuan',
        ],
        0,
        'Kesalahan dapat berasal dari logika atau urutan operasi dan perlu diuji.',
      ),
      _remedial(
        0,
        'Logika membantu programmer untuk …',
        [
          'Menentukan langkah dan keputusan yang benar',
          'Menggantikan seluruh bahasa pemrograman',
          'Membuat perangkat keras',
          'Memilih ikon aplikasi',
        ],
        0,
        'Logika merancang bagaimana masalah diselesaikan.',
      ),
    ],
    [
      _remedial(
        1,
        'Membagi tugas menyusun jadwal menjadi beberapa langkah kecil disebut …',
        ['Dekomposisi', 'Pengulangan', 'Kompilasi', 'Konversi'],
        0,
        'Dekomposisi membagi masalah besar menjadi bagian yang lebih kecil.',
      ),
      _remedial(
        1,
        'Memilih hanya jarak dan tarif untuk menghitung ongkos adalah …',
        ['Abstraksi', 'Deklarasi', 'Percabangan', 'Pengujian unit'],
        0,
        'Abstraksi memusatkan perhatian pada informasi yang relevan.',
      ),
      _remedial(
        1,
        'Kesamaan pada data beberapa mata kuliah membantu kita …',
        [
          'Mengenali pola',
          'Menghapus semua data',
          'Membuat loop tanpa akhir',
          'Mengubah teks menjadi ikon',
        ],
        0,
        'Pengenalan pola menemukan struktur yang sama pada beberapa kasus.',
      ),
      _remedial(
        1,
        'Setelah masalah diurai dan informasi penting dipilih, langkah berikutnya adalah …',
        [
          'Menyusun algoritma',
          'Mengabaikan tujuan',
          'Menghapus semua aturan',
          'Mengganti input dengan output',
        ],
        0,
        'Algoritma menyusun langkah penyelesaian dari pemahaman masalah.',
      ),
    ],
    [
      _remedial(
        2,
        'Harga dan jumlah barang yang dimasukkan pengguna merupakan …',
        ['Input', 'Proses', 'Output', 'Kondisi akhir'],
        0,
        'Input adalah data yang diterima program untuk diolah.',
      ),
      _remedial(
        2,
        'Mengalikan harga dengan jumlah barang termasuk …',
        ['Proses', 'Input', 'Output', 'Nama variabel'],
        0,
        'Perkalian mengolah data masukan menjadi nilai baru.',
      ),
      _remedial(
        2,
        '“Total pembayaran: Rp50.000” yang ditampilkan program adalah …',
        ['Output', 'Input', 'Proses', 'Operator'],
        0,
        'Output adalah hasil yang diberikan program kepada pengguna.',
      ),
      _remedial(
        2,
        'Sebelum menghitung kembalian, program perlu memperoleh …',
        [
          'Harga dan uang yang dibayarkan',
          'Warna baju pembeli',
          'Nama kasir saja',
          'Hasil akhir yang belum dihitung',
        ],
        0,
        'Harga dan pembayaran adalah input yang dibutuhkan untuk menghitung kembalian.',
      ),
    ],
  ],
  [
    [
      _remedial(
        0,
        'Algoritma digunakan untuk …',
        [
          'Menjelaskan langkah penyelesaian masalah',
          'Memilih warna diagram',
          'Menambah data tanpa batas',
          'Menggantikan tujuan program',
        ],
        0,
        'Algoritma merumuskan langkah-langkah untuk mencapai solusi.',
      ),
      _remedial(
        0,
        'Sebuah langkah algoritma sebaiknya …',
        [
          'Jelas dan dapat dilakukan',
          'Selalu memiliki dua arti',
          'Tidak pernah berakhir',
          'Tidak berkaitan dengan tujuan',
        ],
        0,
        'Instruksi yang jelas dapat dilaksanakan dan ditelusuri.',
      ),
      _remedial(
        0,
        'Algoritma yang tidak memiliki kondisi berhenti berisiko …',
        [
          'Berjalan tanpa akhir',
          'Menghasilkan input otomatis',
          'Menjadi flowchart',
          'Menghapus variabel',
        ],
        0,
        'Tanpa jalan keluar, langkah berulang dapat terus dijalankan.',
      ),
      _remedial(
        0,
        'Untuk menguji pencari nilai terbesar, kasus yang baik termasuk …',
        [
          'Dua angka yang nilainya sama',
          'Hanya satu nama pengguna',
          'Warna latar diagram',
          'Ukuran font',
        ],
        0,
        'Kasus nilai sama menguji apakah algoritma menangani kondisi setara.',
      ),
    ],
    [
      _remedial(
        1,
        'Pseudocode ditulis terutama agar …',
        [
          'Logika mudah dibaca sebelum menjadi kode',
          'Program langsung berjalan tanpa komputer',
          'Diagram selalu berwarna',
          'Semua sintaks harus spesifik pada satu bahasa',
        ],
        0,
        'Pseudocode menjelaskan algoritma tanpa terikat sintaks tertentu.',
      ),
      _remedial(
        1,
        'Kata “TAMPILKAN” dalam pseudocode menunjukkan tindakan …',
        [
          'Menghasilkan informasi kepada pengguna',
          'Mengulang tanpa kondisi',
          'Membuat variabel tetap',
          'Membandingkan dua simbol',
        ],
        0,
        'Kata tersebut menandai langkah output.',
      ),
      _remedial(
        1,
        'Apa manfaat indentasi pada blok JIKA?',
        [
          'Menunjukkan instruksi yang termasuk pada kondisi itu',
          'Membuat nilai menjadi negatif',
          'Mengubah teks menjadi bilangan',
          'Menghapus kebutuhan algoritma',
        ],
        0,
        'Indentasi memperjelas struktur kondisi dan instruksi di dalamnya.',
      ),
      _remedial(
        1,
        'Instruksi pseudocode “hitung nilai” perlu diperjelas dengan …',
        [
          'Operasi yang benar-benar harus dilakukan',
          'Warna simbol keluaran',
          'Nama folder aplikasi',
          'Ukuran layar komputer',
        ],
        0,
        'Langkah terperinci mengurangi tafsir berbeda tentang perhitungan.',
      ),
    ],
    [
      _remedial(
        2,
        'Arah urutan langkah pada flowchart ditunjukkan oleh …',
        ['Panah', 'Judul', 'Warna latar', 'Ukuran teks'],
        0,
        'Panah menghubungkan simbol dan menunjukkan arah alur.',
      ),
      _remedial(
        2,
        'Simbol keputusan biasanya menunjukkan …',
        [
          'Pemeriksaan kondisi dan cabang',
          'Nama variabel',
          'Nilai teks',
          'Akhir setiap program saja',
        ],
        0,
        'Keputusan memeriksa kondisi untuk memilih jalur alur.',
      ),
      _remedial(
        2,
        'Label “Ya” dan “Tidak” pada cabang berguna untuk …',
        [
          'Menjelaskan hasil kondisi pada tiap jalur',
          'Menambah jumlah input',
          'Menghapus proses',
          'Mengubah operator aritmatika',
        ],
        0,
        'Label memperjelas jalur yang dipilih berdasarkan hasil keputusan.',
      ),
      _remedial(
        2,
        'Diagram alir yang baik memastikan setiap jalur …',
        [
          'Menuju langkah yang jelas dan dapat berakhir',
          'Berhenti di tengah tanpa keluaran',
          'Selalu kembali ke awal',
          'Tidak memiliki panah',
        ],
        0,
        'Setiap jalur algoritma perlu memiliki kelanjutan dan akhir yang jelas.',
      ),
    ],
  ],
  [
    [
      _remedial(
        0,
        'Nilai jumlah item yang dapat bertambah cocok disimpan sebagai …',
        ['Variabel', 'Simbol keputusan', 'Konstanta saja', 'Komentar'],
        0,
        'Jumlah item dapat berubah, sehingga perlu disimpan sebagai variabel.',
      ),
      _remedial(
        0,
        'Nilai tetap sebaiknya diberi nama yang …',
        [
          'Menjelaskan arti nilai tersebut',
          'Selalu satu huruf',
          'Sama dengan semua variabel',
          'Tidak digunakan',
        ],
        0,
        'Nama bermakna membuat maksud nilai tetap mudah dipahami.',
      ),
      _remedial(
        0,
        'Konstanta paling tepat untuk …',
        [
          'Nilai yang tidak berubah selama proses',
          'Penghitung yang selalu bertambah',
          'Input yang berubah tiap detik',
          'Hasil acak yang berubah',
        ],
        0,
        'Konstanta mewakili nilai yang tidak semestinya berubah.',
      ),
      _remedial(
        0,
        'Jika pengguna menambahkan satu buku ke jumlah tiga, nilai baru adalah …',
        ['Empat', 'Tiga tetap', 'Nol', 'Tidak dapat dihitung'],
        0,
        'Variabel jumlah diperbarui dengan menambahkan satu pada nilai sebelumnya.',
      ),
    ],
    [
      _remedial(
        1,
        'Tipe data yang sesuai untuk menyimpan nama adalah …',
        ['String', 'bool', 'int', 'Operator'],
        0,
        'Nama merupakan teks sehingga cocok disimpan sebagai String.',
      ),
      _remedial(
        1,
        'Nilai benar atau salah biasanya bertipe …',
        ['bool', 'String', 'double', 'List'],
        0,
        'Boolean memiliki dua keadaan, benar dan salah.',
      ),
      _remedial(
        1,
        'Bilangan bulat untuk jumlah buku dapat menggunakan …',
        ['int', 'bool', 'String saja', 'Ikon'],
        0,
        'Jumlah barang biasanya bilangan bulat dan sesuai dengan tipe int.',
      ),
      _remedial(
        1,
        'Teks “12” perlu dikonversi agar dapat …',
        [
          'Dijumlahkan sebagai angka',
          'Menjadi kondisi benar otomatis',
          'Menjadi simbol flowchart',
          'Menghapus data lain',
        ],
        0,
        'Teks harus diubah ke tipe angka sebelum menjadi operand aritmatika.',
      ),
    ],
    [
      _remedial(
        2,
        'Operator `+` pada bilangan digunakan untuk …',
        [
          'Penjumlahan',
          'Perbandingan',
          'Membalik kondisi',
          'Menghentikan program',
        ],
        0,
        'Operator tambah melakukan penjumlahan nilai numerik.',
      ),
      _remedial(
        2,
        'Operator `>=` memeriksa apakah nilai …',
        [
          'Lebih besar atau sama dengan batas',
          'Selalu lebih kecil dari batas',
          'Berupa teks',
          'Tidak memiliki nilai',
        ],
        0,
        '>= mencakup nilai yang lebih besar dan yang tepat sama dengan batas.',
      ),
      _remedial(
        2,
        'Jika syarat A dan syarat B wajib benar, gunakan …',
        ['AND', 'OR', 'NOT', 'Sisa bagi'],
        0,
        'AND bernilai benar hanya jika kedua kondisi benar.',
      ),
      _remedial(
        2,
        'Bilangan yang habis dibagi dua memiliki sisa …',
        ['Nol', 'Satu', 'Dua', 'Teks kosong'],
        0,
        'Bilangan genap memiliki sisa pembagian nol ketika dibagi dua.',
      ),
    ],
  ],
  [
    [
      _remedial(
        0,
        'Kondisi `nilai >= 60` menghasilkan nilai …',
        ['Benar atau salah', 'Nama', 'Daftar', 'Bilangan pecahan'],
        0,
        'Perbandingan menghasilkan nilai Boolean benar atau salah.',
      ),
      _remedial(
        0,
        'Untuk menerima usia tepat 18 pada syarat minimal 18, gunakan …',
        ['usia >= 18', 'usia > 18', 'usia < 18', 'usia != 18'],
        0,
        'Syarat minimal mencakup nilai yang sama dengan batas.',
      ),
      _remedial(
        0,
        'Jika kedua syarat akses harus dipenuhi, operator logika yang sesuai adalah …',
        ['AND', 'OR', 'NOT', 'Tambah'],
        0,
        'AND memastikan semua syarat yang diwajibkan terpenuhi.',
      ),
      _remedial(
        0,
        'Kasus uji yang baik untuk batas lulus 60 adalah …',
        ['59, 60, dan 61', 'Hanya 10', 'Hanya nama mahasiswa', 'Warna halaman'],
        0,
        'Nilai di bawah, tepat pada, dan di atas batas menguji kondisi batas.',
      ),
    ],
    [
      _remedial(
        1,
        'IF menjalankan bloknya ketika kondisi …',
        ['Benar', 'Selalu salah', 'Tidak diperiksa', 'Berupa daftar kosong'],
        0,
        'Blok IF dijalankan jika kondisi yang diperiksa bernilai benar.',
      ),
      _remedial(
        1,
        'ELSE digunakan untuk menangani keadaan ketika …',
        [
          'Kondisi IF salah',
          'Program dimulai',
          'Input berupa angka',
          'Perulangan berakhir',
        ],
        0,
        'ELSE menyediakan alternatif untuk kondisi IF yang tidak terpenuhi.',
      ),
      _remedial(
        1,
        'Nilai 59 pada syarat `nilai >= 60` harus masuk cabang …',
        [
          'Belum memenuhi',
          'Memenuhi',
          'Keduanya sekaligus',
          'Tidak ada cabang',
        ],
        0,
        '59 lebih kecil dari 60 sehingga syarat bernilai salah.',
      ),
      _remedial(
        1,
        'Beberapa kategori nilai berurutan dapat ditangani dengan …',
        [
          'IF dan ELSE IF',
          'Satu output tanpa kondisi',
          'Operator tambah saja',
          'Konstanta saja',
        ],
        0,
        'Rangkaian IF dan ELSE IF memeriksa beberapa kemungkinan secara berurutan.',
      ),
    ],
    [
      _remedial(
        2,
        'Percabangan bertingkat berarti …',
        [
          'Kondisi lanjutan berada di dalam cabang kondisi lain',
          'Semua kondisi dihapus',
          'Instruksi hanya berjalan sekali',
          'Program tidak memiliki jalur alternatif',
        ],
        0,
        'IF di dalam cabang lain memungkinkan keputusan dilakukan bertahap.',
      ),
      _remedial(
        2,
        'Mengapa kondisi luar biasanya diperiksa sebelum kondisi dalam?',
        [
          'Kondisi dalam hanya relevan pada jalur yang memenuhi kondisi luar',
          'Agar semua cabang dijalankan',
          'Agar input menjadi output',
          'Agar program tidak pernah berhenti',
        ],
        0,
        'Hasil kondisi luar menentukan apakah pemeriksaan lanjutan perlu dilakukan.',
      ),
      _remedial(
        2,
        'Apa manfaat nama kondisi seperti `tugasLengkap`?',
        [
          'Menjelaskan arti Boolean yang diperiksa',
          'Mengubah Boolean menjadi angka',
          'Menyembunyikan syarat',
          'Membuat semua nilai benar',
        ],
        0,
        'Nama bermakna membantu memahami maksud percabangan.',
      ),
      _remedial(
        2,
        'Cara yang baik menemukan cabang yang terlewat adalah …',
        [
          'Mendaftar kemungkinan dan menguji tiap jalur',
          'Menguji hanya satu nilai',
          'Menghapus ELSE',
          'Mengabaikan input kosong',
        ],
        0,
        'Kasus uji untuk berbagai kemungkinan memastikan cabang tertangani.',
      ),
    ],
  ],
  [
    [
      _remedial(
        0,
        'Perulangan berguna ketika …',
        [
          'Instruksi yang sama perlu diterapkan berkali-kali',
          'Program tidak memiliki langkah',
          'Hanya ada satu keputusan',
          'Output harus dihapus',
        ],
        0,
        'Perulangan menjalankan kembali langkah yang sama untuk beberapa data.',
      ),
      _remedial(
        0,
        'Apa yang membantu mencegah perulangan tanpa akhir?',
        [
          'Kondisi berhenti yang bisa dicapai',
          'Menghilangkan semua perubahan nilai',
          'Membuat kondisi selalu benar',
          'Menghapus penghitung',
        ],
        0,
        'Perulangan perlu kemajuan menuju kondisi berhenti.',
      ),
      _remedial(
        0,
        'Saat memeriksa sepuluh nama, pengulangan berhenti setelah …',
        [
          'Semua nama selesai diperiksa',
          'Nama pertama dibaca',
          'Penghitung tidak berubah',
          'Program dimulai',
        ],
        0,
        'Semua data harus diproses sebelum pengulangan dihentikan.',
      ),
      _remedial(
        0,
        'Tabel jejak perulangan membantu kita …',
        [
          'Melihat perubahan nilai setiap putaran',
          'Menghapus kondisi berhenti',
          'Mengubah variabel menjadi teks',
          'Memilih ikon',
        ],
        0,
        'Tabel jejak mencatat keadaan variabel dan membantu menemukan kesalahan.',
      ),
    ],
    [
      _remedial(
        1,
        'FOR paling sesuai jika jumlah pengulangan …',
        [
          'Sudah diketahui',
          'Tidak pernah diperiksa',
          'Tidak terbatas',
          'Tidak ada instruksi berulang',
        ],
        0,
        'FOR memperlihatkan nilai awal, syarat, dan perubahan penghitung.',
      ),
      _remedial(
        1,
        'WHILE menjalankan badan selama kondisi …',
        ['Benar', 'Selalu salah', 'Berupa teks', 'Tidak tersedia'],
        0,
        'WHILE melanjutkan pengulangan selama kondisi bernilai benar.',
      ),
      _remedial(
        1,
        'FOR dari i=1 dengan syarat i<=5 dan kenaikan satu berjalan …',
        ['Lima kali', 'Empat kali', 'Enam kali', 'Tanpa akhir'],
        0,
        'Nilai 1 sampai 5 memenuhi syarat, jadi terdapat lima putaran.',
      ),
      _remedial(
        1,
        'Jika WHILE memeriksa saldo untuk membeli barang, alur harus …',
        [
          'Mengurangi saldo setelah transaksi agar kondisi dapat berubah',
          'Membiarkan saldo tetap selamanya',
          'Menghapus harga',
          'Menjalankan loop tanpa kondisi',
        ],
        0,
        'Saldo perlu diperbarui supaya perulangan dapat mencapai kondisi berhenti.',
      ),
    ],
    [
      _remedial(
        2,
        'Sebelum menjumlahkan nilai di dalam loop, total biasanya diinisialisasi ke …',
        ['0', 'Nilai acak', 'Jumlah data dibagi nol', 'Teks nama'],
        0,
        'Nol adalah nilai awal penjumlahan karena belum ada data yang ditambahkan.',
      ),
      _remedial(
        2,
        'Mengapa rata-rata tidak dihitung jika jumlah data nol?',
        [
          'Pembagian dengan nol tidak terdefinisi',
          'Karena total selalu negatif',
          'Karena FOR tidak dapat berjalan',
          'Karena output harus berupa teks',
        ],
        0,
        'Rata-rata memerlukan pembagian dengan banyak data yang positif.',
      ),
      _remedial(
        2,
        'Rata-rata dua nilai 60 dan 80 adalah …',
        ['70', '60', '80', '140'],
        0,
        'Jumlah 60 dan 80 adalah 140, lalu dibagi dua sehingga hasilnya 70.',
      ),
      _remedial(
        2,
        'Pengujian algoritma sebaiknya membandingkan hasil program dengan …',
        [
          'Hasil hitung manual untuk contoh yang sama',
          'Warna layar',
          'Nama variabel',
          'Jumlah file project',
        ],
        0,
        'Perhitungan manual menjadi acuan untuk memeriksa kebenaran hasil program.',
      ),
    ],
  ],
];

List<RemedialQuestion> buildRemedialQuestions(
  int materialIndex,
  List<int> selectedSubtopicIndexes,
) {
  RangeError.checkValidIndex(
    materialIndex,
    remedialQuestionBanks,
    'materialIndex',
  );
  if (selectedSubtopicIndexes.isEmpty) {
    throw ArgumentError.value(
      selectedSubtopicIndexes,
      'selectedSubtopicIndexes',
      'At least one subtopic must be selected.',
    );
  }
  final selectedIndexes = selectedSubtopicIndexes.toSet().toList()..sort();
  for (final index in selectedIndexes) {
    RangeError.checkValidIndex(
      index,
      remedialQuestionBanks[materialIndex],
      'subtopicIndex',
    );
  }
  return [
    for (final index in selectedIndexes)
      ...remedialQuestionBanks[materialIndex][index],
  ];
}
