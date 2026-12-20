import '../models/learning_material.dart';

const List<LearningMaterial> learningMaterials = [
  LearningMaterial(
    subject: 'Logika Pemrograman',
    title: 'Materi 1 — Pengenalan Logika Pemrograman',
    subtopics: [
      '1. Pengertian Pemrograman dan Logika',
      '2. Berpikir Komputasional',
      '3. Konsep Input, Proses, dan Output',
    ],
    overviewHeading: 'Berpikir terstruktur untuk menyelesaikan masalah',
    overview:
        'Materi ini mengenalkan cara mengubah masalah menjadi langkah yang '
        'teratur, dapat dijalankan, dan menghasilkan keluaran yang diharapkan.',
    keyPoints: [
      'Pemrograman menerjemahkan langkah pemecahan masalah menjadi instruksi.',
      'Logika membantu memastikan urutan dan keputusan dalam instruksi benar.',
      'Program menerima input, memprosesnya, lalu menghasilkan output.',
    ],
    subtopicContents: [
      SubtopicLearningContent(
        heading: 'Pengertian Pemrograman dan Logika',
        paragraphs: [
          '''Pemrograman adalah kegiatan merancang dan menuliskan instruksi agar komputer melakukan tugas tertentu. Komputer bekerja berdasarkan perintah yang diberikan; ia tidak menebak maksud pengguna. Karena itu, instruksi perlu jelas, tersusun, dan dapat diterjemahkan ke bahasa pemrograman. Sebuah program bisa sesederhana menghitung total belanja atau serumit mengelola layanan kampus. Dalam kedua contoh itu, pembuat program terlebih dahulu menentukan masalah, data yang diperlukan, langkah pengolahan, dan hasil yang harus diberikan.''',
          '''Logika pemrograman adalah cara berpikir untuk menentukan hubungan antarpernyataan, urutan tindakan, dan keputusan yang tepat. Logika membantu kita memeriksa apakah suatu langkah benar-benar membawa masalah menuju solusi. Misalnya, jika nilai akhir dihitung dari beberapa komponen, setiap komponen harus dijumlahkan sesuai bobotnya, bukan sekadar dijumlahkan tanpa aturan. Kesalahan logika dapat menghasilkan program yang berjalan tanpa error tetapi memberi hasil yang keliru. Oleh sebab itu, kita perlu menguji solusi dengan beberapa contoh, termasuk nilai minimum, maksimum, dan keadaan khusus.''',
          '''Pemrograman dan logika saling melengkapi, tetapi bukan hal yang sama. Logika merumuskan solusi secara terstruktur, sedangkan pemrograman menuliskan solusi itu memakai aturan bahasa tertentu. Sebelum menulis kode, jelaskan dulu tujuan program dengan kalimat sederhana, tentukan informasi yang diketahui, lalu susun langkah penyelesaiannya. Setelah itu, barulah langkah tersebut diterjemahkan ke kode dan diuji. Cara ini memudahkan pemula karena perhatian awal tertuju pada pemecahan masalah, bukan pada tanda baca atau sintaks bahasa. Jika hasil uji belum sesuai, periksa kembali urutan dan alasan setiap langkah.''',
          '''Kebiasaan memisahkan logika dari sintaks juga bermanfaat ketika berpindah bahasa pemrograman. Rumus dan aturan penentuan kembalian tetap sama meskipun bentuk penulisannya berbeda. Saat menemukan kesalahan, tanyakan lebih dahulu apakah rumus dan langkahnya benar, kemudian periksa apakah kode mengikuti aturan bahasa. Catatan langkah dalam bahasa sehari-hari dapat membantu diskusi dengan teman sebelum implementasi. Setelah solusi dipahami bersama, programmer dapat membandingkan hasil program dengan perhitungan manual. Dengan cara itu, proses belajar tidak hanya menghafal perintah, tetapi melatih alasan di balik setiap instruksi.''',
        ],
        example: 'Untuk menghitung kembalian di kantin, catat harga dan uang yang dibayar, kurangi uang dengan harga, lalu tampilkan jumlah kembaliannya. Jika pembayaran kurang dari harga, program perlu memberi tahu bahwa uang belum cukup.',
        keyPoints: [
          'Pemrograman menyampaikan instruksi yang dapat dijalankan komputer.',
          'Logika menentukan urutan dan keputusan pemecahan masalah.',
          'Solusi perlu diuji dengan data yang beragam.',
        ],
      ),
      SubtopicLearningContent(
        heading: 'Berpikir Komputasional',
        paragraphs: [
          '''Berpikir komputasional adalah pendekatan untuk memahami masalah dan menyusun solusi secara sistematis sehingga langkahnya dapat dilakukan manusia atau komputer. Pendekatan ini bukan berarti semua masalah harus diselesaikan dengan komputer. Keterampilannya berguna saat mengatur kegiatan, mencari pola, maupun merancang program. Kita mulai dengan menjelaskan tujuan dan batas masalah: apa yang harus dicapai, informasi apa yang tersedia, dan aturan apa yang tidak boleh dilanggar. Rumusan yang jelas mencegah kita membuat solusi untuk masalah yang berbeda dari kebutuhan sebenarnya.''',
          '''Salah satu tekniknya adalah dekomposisi, yaitu membagi masalah besar menjadi bagian yang lebih kecil dan mudah dikelola. Ketika menyusun jadwal kuliah, misalnya, kita dapat memisahkan pengumpulan mata kuliah, pemeriksaan bentrok waktu, dan penyusunan tampilan jadwal. Teknik berikutnya adalah pengenalan pola: mencari kesamaan atau pengulangan yang dapat dimanfaatkan. Jika setiap mata kuliah memiliki nama, kode, dan jadwal, bentuk data yang sama dapat diproses dengan langkah berulang, bukan dibuatkan prosedur berbeda satu per satu.''',
          '''Abstraksi berarti memilih informasi yang penting untuk tujuan tertentu dan mengabaikan rincian yang tidak diperlukan. Untuk menghitung ongkos perjalanan, jarak dan tarif per kilometer mungkin relevan, sedangkan warna kendaraan tidak. Setelah masalah diurai dan informasi penting dipilih, kita merancang algoritma berupa urutan langkah yang terbatas dan dapat diperiksa. Keempat gagasan ini saling mendukung: dekomposisi menyederhanakan, pola membantu menggunakan kembali cara, abstraksi menjaga fokus, dan algoritma mengubah pemahaman menjadi tindakan. Kita kemudian menguji solusi pada kasus normal maupun pengecualian untuk memastikan setiap bagian bekerja.''',
          '''Berpikir komputasional dapat diterapkan tanpa menulis satu baris kode. Ketika mengatur kerja kelompok, misalnya, kita mengurai tugas, mengenali jenis pekerjaan yang berulang, memilih kriteria pembagian yang relevan, lalu menyusun urutan penyelesaian. Dalam pemrograman, pendekatan yang sama membantu kita mengubah kebutuhan pengguna menjadi bagian-bagian yang dapat dibangun dan diuji. Tidak ada satu urutan teknik yang wajib untuk semua masalah; terkadang pola ditemukan setelah dekomposisi, dan pemahaman masalah dapat berubah setelah pengujian. Karena itu, catat asumsi yang digunakan dan tinjau ulang jika hasil tidak sesuai kebutuhan.''',
        ],
        example: 'Saat merencanakan perjalanan ke kampus, pisahkan pencarian rute, perkiraan waktu, dan pilihan kendaraan. Fokuskan perhitungan pada jarak, jadwal, serta biaya; abaikan informasi yang tidak memengaruhi keputusan.',
        keyPoints: [
          'Dekomposisi membagi masalah menjadi bagian kecil.',
          'Pengenalan pola mencari kesamaan yang dapat digunakan kembali.',
          'Abstraksi memilih informasi penting sebelum menyusun algoritma.',
        ],
      ),
      SubtopicLearningContent(
        heading: 'Konsep Input, Proses, dan Output',
        paragraphs: [
          '''Banyak program sederhana dapat dipahami melalui tiga tahap: input, proses, dan output. Input adalah data atau perintah yang masuk ke program. Input dapat berasal dari pengguna, berkas, sensor, atau program lain. Sebelum mengolahnya, program perlu memahami jenis serta aturan data itu. Contohnya, angka jumlah barang harus bernilai positif, sedangkan nama pemesan berupa teks. Pemeriksaan input penting karena data kosong atau di luar batas dapat menyebabkan hasil tidak masuk akal.''',
          '''Proses adalah langkah yang mengubah input menjadi informasi yang dibutuhkan. Proses dapat berupa perhitungan, perbandingan, pengurutan, atau pengambilan keputusan. Urutan operasi harus mengikuti kebutuhan masalah. Jika program menghitung total harga, program mengalikan jumlah barang dengan harga satuan, kemudian mungkin menambahkan biaya lain. Variabel sementara dapat menyimpan hasil setiap langkah agar perhitungan lebih mudah dibaca dan diperiksa. Untuk proses yang bercabang, program dapat memilih aturan berbeda berdasarkan nilai input.''',
          '''Output adalah hasil yang diberikan setelah proses selesai. Output dapat berupa teks pada layar, nilai hitung, laporan, atau tindakan perangkat. Hasil sebaiknya menyampaikan makna dengan jelas, bukan hanya menampilkan angka tanpa konteks. Contohnya, tampilkan “Total pembayaran: Rp...” agar pengguna tahu angka tersebut mewakili apa. Model IPO juga berguna untuk merencanakan program: tuliskan input yang diperlukan, jelaskan prosesnya, dan tentukan output yang diharapkan sebelum mulai mengode. Sesudah program dibuat, cocokkan keluaran aktual dengan hasil yang sudah dihitung secara manual menggunakan beberapa input.''',
          '''Pemisahan tiga tahap tersebut membantu menemukan sumber masalah. Jika hasil keliru, periksa apakah data yang diterima sudah benar, apakah rumus atau aturan proses tepat, dan apakah output menampilkan nilai yang dimaksud. Dalam program yang lebih besar, satu tahap dapat berisi beberapa langkah atau mengambil data dari sumber yang berbeda. Walaupun demikian, model IPO memberi gambaran awal yang sederhana dan mudah dikomunikasikan. Tuliskan contoh input beserta output yang diharapkan sebelum implementasi. Contoh pasangan ini dapat digunakan kembali sebagai bahan pengujian dan membantu memastikan program memenuhi kebutuhan pengguna.''',
        ],
        example: 'Program kalkulator diskon menerima harga dan persentase diskon sebagai input, menghitung harga setelah potongan sebagai proses, lalu menampilkan harga akhir sebagai output.',
        keyPoints: [
          'Input adalah data yang diterima program.',
          'Proses mengolah input sesuai aturan masalah.',
          'Output menyampaikan hasil secara jelas kepada pengguna.',
        ],
      ),
    ],
  ),
  LearningMaterial(
    subject: 'Logika Pemrograman',
    title: 'Materi 2 — Algoritma dan Penyajian Algoritma',
    subtopics: [
      '1. Pengertian dan Karakteristik Algoritma',
      '2. Pseudocode',
      '3. Flowchart',
    ],
    overviewHeading: 'Merancang dan menyampaikan langkah solusi',
    overview:
        'Algoritma merumuskan langkah penyelesaian masalah. Pseudocode dan '
        'flowchart membantu menjelaskan algoritma sebelum diterjemahkan ke kode.',
    keyPoints: [
      'Algoritma memiliki langkah yang jelas, berurutan, dan berakhir.',
      'Pseudocode menuliskan logika dengan bahasa ringkas yang mudah dibaca.',
      'Flowchart menggambarkan alur algoritma menggunakan simbol dan panah.',
    ],
    subtopicContents: [
      SubtopicLearningContent(
        heading: 'Pengertian dan Karakteristik Algoritma',
        paragraphs: [
          '''Algoritma adalah urutan instruksi yang terbatas dan teratur untuk menyelesaikan suatu masalah atau mencapai tujuan. Sebelum menulis program, algoritma membantu kita menyatakan solusi tanpa terikat pada sintaks bahasa tertentu. Instruksi perlu menjelaskan tindakan secara cukup rinci agar tidak menimbulkan banyak tafsir. “Siapkan bahan” mungkin terlalu umum untuk tugas memasak; instruksi yang lebih jelas menyebut bahan apa yang diambil dan urutan penggunaannya. Dalam program, kejelasan serupa penting karena komputer menjalankan perintah sebagaimana ditulis, bukan sebagaimana yang dibayangkan pembuatnya.''',
          '''Algoritma yang baik mempunyai masukan dan keluaran yang dapat dikenali, langkah yang pasti, serta berhenti setelah sejumlah langkah yang wajar. Tidak setiap algoritma harus menerima input dari pengguna; ada pula algoritma yang bekerja dengan nilai tetap atau data yang sudah tersedia. Namun, algoritma harus menghasilkan keluaran yang relevan dengan tujuan. Langkahnya juga perlu efektif: setiap tindakan dapat dilakukan dan memberi kemajuan menuju hasil. Jika suatu proses terus berulang tanpa kondisi berhenti yang dapat dicapai, algoritma itu belum memenuhi kebutuhan karena program dapat berjalan selamanya.''',
          '''Kebenaran algoritma diperiksa dengan menelusuri langkahnya pada contoh input. Untuk mencari nilai terbesar dari dua angka, kita bandingkan keduanya lalu memilih yang lebih besar; uji juga ketika nilainya sama. Kita dapat menulis tabel jejak yang mencatat nilai sebelum dan sesudah setiap langkah. Selain kebenaran, pertimbangkan keterbacaan dan efisiensi: solusi harus mudah dipahami serta tidak melakukan pekerjaan berulang yang tidak perlu. Algoritma bukan sekadar daftar perintah, melainkan penjelasan terstruktur tentang cara memperoleh hasil. Setelah algoritma tepat, penerjemahannya ke kode menjadi lebih terarah.''',
          '''Salah satu cara menilai algoritma adalah mencocokkan setiap instruksi dengan tujuan dan data yang tersedia. Pastikan hasil yang diminta dapat diperoleh dari input, tidak ada langkah yang melompat pada kesimpulan, dan setiap kemungkinan penting dipertimbangkan. Jika algoritma memakai pengulangan, tuliskan apa yang berubah di tiap putaran. Jika ada keputusan, jelaskan kondisi pemilihannya. Uraian seperti ini dapat dibuat dalam daftar bernomor, pseudocode, atau diagram alir. Pilih bentuk yang paling membantu pembaca memahami solusi; bentuk penyajian tidak mengubah tuntutan bahwa langkahnya tetap benar dan berakhir.''',
        ],
        example: 'Untuk menentukan angka yang lebih besar: baca dua angka, bandingkan keduanya, pilih angka pertama jika lebih besar, pilih angka kedua jika sebaliknya, dan nyatakan sama jika nilainya setara.',
        keyPoints: [
          'Algoritma menyelesaikan masalah melalui langkah terurut.',
          'Langkah harus jelas, dapat dilakukan, dan berakhir.',
          'Uji algoritma dengan contoh normal serta kondisi batas.',
        ],
      ),
      SubtopicLearningContent(
        heading: 'Pseudocode',
        paragraphs: [
          '''Pseudocode atau kode semu adalah cara menuliskan langkah algoritma dengan bahasa yang menyerupai instruksi program, tetapi tidak terikat pada aturan sintaks bahasa tertentu. Tujuannya adalah menjelaskan logika agar mudah dibaca dan ditinjau sebelum diubah menjadi kode. Pseudocode tidak memiliki satu format resmi yang wajib dipakai semua orang. Meski begitu, gunakan istilah yang konsisten, baris yang terpisah untuk tiap tindakan, dan indentasi untuk menunjukkan bagian yang berada di dalam kondisi atau perulangan.''',
          '''Kita dapat memakai kata kerja seperti BACA, HITUNG, TAMPILKAN, JIKA, MAKA, SELAIN ITU, dan ULANGI untuk menandai tindakan. Nama variabel sebaiknya bermakna, misalnya totalHarga daripada x jika nilainya menyimpan total. Pseudocode juga dapat menunjukkan operasi aritmatika dan perbandingan dengan simbol yang umum. Jangan mencampurkan terlalu banyak rincian teknis seperti deklarasi tipe bahasa tertentu apabila tujuannya masih merancang solusi. Sebaliknya, hindari instruksi kabur seperti “proses data”; tuliskan pengolahan yang benar-benar harus dilakukan.''',
          '''Pseudocode berguna untuk berdiskusi karena anggota tim dapat memahami maksud solusi tanpa harus menguasai bahasa pemrograman yang sama. Ia juga membantu menemukan celah: apakah semua kemungkinan kondisi ditangani, kapan pengulangan berhenti, dan nilai apa yang ditampilkan? Sesudah ditinjau, setiap baris dapat diterjemahkan ke bahasa pemrograman. Saat penerjemahan, sintaks memang berubah, tetapi urutan logika harus tetap sama. Periksa kesesuaian dengan menjalankan beberapa contoh input dan membandingkan hasil program dengan alur pseudocode yang telah disusun.''',
          '''Pseudocode juga memudahkan revisi ketika aturan masalah berubah. Jika batas diskon diperbarui, kita dapat mengubah kondisi pada langkah yang sesuai sebelum memeriksa dampaknya pada seluruh algoritma. Bedakan masukan, perubahan nilai, keputusan, dan keluaran agar jejaknya mudah diikuti. Untuk pekerjaan tim, sepakati istilah seperti BACA dan TAMPILKAN supaya semua orang menafsirkannya dengan cara serupa. Pseudocode yang ringkas bukan berarti menghilangkan rincian penting; pembaca tetap harus dapat menjalankan langkahnya secara manual dan memperoleh hasil yang sama. Setelah itu, implementasi dapat diuji kembali terhadap contoh yang sama.''',
        ],
        example: '''BACA harga, jumlah
HITUNG total = harga * jumlah
JIKA total >= 100000 MAKA
  TAMPILKAN "Periksa kemungkinan diskon"
TAMPILKAN total''',
        keyPoints: [
          'Pseudocode menjelaskan algoritma tanpa aturan bahasa tertentu.',
          'Gunakan nama bermakna serta indentasi yang konsisten.',
          'Rinci kondisi dan pengulangan supaya mudah diterjemahkan ke kode.',
        ],
      ),
      SubtopicLearningContent(
        heading: 'Flowchart',
        paragraphs: [
          '''Flowchart atau diagram alir menyajikan algoritma sebagai simbol-simbol yang dihubungkan oleh panah. Diagram ini membantu pembaca melihat urutan proses, titik pengambilan keputusan, dan kemungkinan jalur yang dilalui. Sebuah flowchart umumnya memiliki simbol awal dan akhir, simbol proses, simbol input atau output, serta simbol keputusan. Bentuk simbol membuat jenis tindakan dapat dikenali sekilas. Panah menunjukkan arah alur, sehingga setiap jalur perlu tersambung dengan jelas dan tidak membuat pembaca menebak langkah berikutnya.''',
          '''Pada simbol keputusan, alur biasanya bercabang berdasarkan jawaban seperti Ya atau Tidak. Pastikan setiap cabang diberi label dan pada akhirnya menuju langkah yang sesuai. Jika sebuah diagram menggunakan perulangan, panah dapat kembali ke langkah sebelumnya setelah kondisi diperiksa. Flowchart yang rapi sebaiknya dibaca dari atas ke bawah atau kiri ke kanan secara konsisten. Hindari terlalu banyak garis yang saling berpotongan; untuk proses rumit, pecah diagram menjadi beberapa bagian yang lebih kecil.''',
          '''Flowchart melengkapi pseudocode, bukan menggantikannya dalam semua keadaan. Diagram cocok untuk memperlihatkan struktur alur, sedangkan pseudocode lebih mudah memuat operasi dan rincian langkah. Keduanya membantu meninjau algoritma sebelum pengodean dan menjelaskan solusi kepada orang lain. Ketika membuat diagram, mulai dari tujuan, tetapkan masukan dan hasil, lalu tambahkan proses dan keputusan yang diperlukan. Setelah itu, telusuri semua jalur, termasuk cabang yang jarang terjadi. Pastikan setiap jalur mencapai akhir dan memberikan hasil yang sesuai dengan aturan masalah.''',
          '''Gunakan satu simbol untuk satu maksud dan hindari menaruh paragraf panjang di dalam bentuk diagram. Bila pembaca perlu memahami alasan suatu keputusan, tulis kondisi pada simbol keputusan dan beri nama yang spesifik pada setiap cabangnya. Untuk proses yang memerlukan pengulangan, pastikan panah kembali menuju pemeriksaan yang tepat, bukan melewati syarat berhenti. Diagram dapat diperiksa dengan mengikuti panah menggunakan satu input contoh pada satu waktu. Jika ada jalur yang terputus, berakhir sebelum output, atau tidak mungkin dicapai, revisi susunannya sebelum kode dibuat. Keterbacaan diagram membantu tim berdiskusi tentang solusi yang sama.''',
        ],
        example: 'Flowchart pengecekan kelulusan dimulai dengan membaca nilai, membandingkannya dengan batas lulus, lalu bercabang: “Lulus” jika nilai memenuhi batas dan “Belum lulus” jika tidak.',
        keyPoints: [
          'Simbol flowchart membedakan proses, keputusan, input, dan output.',
          'Panah menunjukkan alur; cabang keputusan perlu diberi label.',
          'Telusuri seluruh jalur hingga mencapai akhir yang jelas.',
        ],
      ),
    ],
  ),
  LearningMaterial(
    subject: 'Logika Pemrograman',
    title: 'Materi 3 — Variabel, Tipe Data, dan Operator',
    subtopics: [
      '1. Variabel dan Konstanta',
      '2. Jenis-Jenis Tipe Data',
      '3. Operator Aritmatika, Perbandingan, dan Logika',
    ],
    overviewHeading: 'Menyimpan dan mengolah nilai',
    overview:
        'Program memakai nama untuk menyimpan data, tipe data untuk menjelaskan '
        'bentuknya, dan operator untuk melakukan pengolahan.',
    keyPoints: [
      'Variabel menyimpan nilai yang dapat berubah selama program berjalan.',
      'Tipe data menentukan bentuk nilai dan operasi yang sesuai.',
      'Operator mengolah angka atau menghasilkan nilai benar dan salah.',
    ],
    subtopicContents: [
      SubtopicLearningContent(
        heading: 'Variabel dan Konstanta',
        paragraphs: [
          '''Variabel adalah nama yang merujuk pada nilai yang digunakan program. Kita memakai variabel agar data dapat dibaca, diproses, dan diperbarui tanpa mengulang nilai secara langsung di banyak tempat. Nama seperti jumlahBuku lebih mudah dipahami daripada a, terutama ketika program memiliki banyak langkah. Aturan penamaan bergantung pada bahasa, tetapi umumnya nama diawali huruf atau garis bawah, tidak memuat spasi, dan tidak menggunakan kata khusus. Pilih nama yang menggambarkan isi, bukan sekadar bentuk teknisnya.''',
          '''Nilai variabel dapat berubah selama program berjalan. Misalnya, jumlah barang bertambah ketika pengguna menambahkan item ke keranjang. Sebaliknya, konstanta dipakai untuk nilai yang tidak semestinya berubah dalam alur program, seperti jumlah hari dalam satu minggu atau batas maksimum percobaan. Memisahkan nilai tetap dari nilai yang berubah mengurangi kesalahan dan membuat maksud kode lebih jelas. Jika aturan bisnis berubah, konstanta dapat diperbarui pada satu lokasi, alih-alih mencari angka yang tersebar di berbagai bagian program.''',
          '''Dalam bahasa Dart, deklarasi dapat menggunakan var ketika tipe akan disimpulkan dari nilai, atau tipe eksplisit seperti int dan String. Kata final membatasi agar nama hanya diberi nilai satu kali, sedangkan const menyatakan nilai konstan yang diketahui saat kompilasi. Detail ini berbeda antarbahasa, jadi pahami aturan bahasa yang dipakai. Secara konsep, pastikan setiap nama memiliki tujuan, tentukan kapan nilainya berubah, dan periksa bahwa pembaruan tidak merusak perhitungan berikutnya. Menggunakan variabel yang tepat mempermudah pelacakan nilai saat program diuji.''',
          '''Saat menetapkan nilai awal, pilih nilai yang sesuai dengan arti variabel. Penghitung jumlah barang dapat dimulai dari nol sebelum item ditambahkan, sedangkan total pembayaran harus dihitung dari nilai masukan. Jangan memakai satu variabel untuk menyimpan beberapa makna yang berbeda karena nilai lama dapat tertukar dengan nilai baru. Jika sebuah nilai seharusnya tetap, batasi perubahan agar kesalahan penugasan mudah dikenali. Ketika membaca kode, kita juga dapat menelusuri variabel dengan mencatat nilai awal, operasi yang mengubahnya, dan nilai akhirnya. Teknik sederhana ini membantu menemukan kesalahan pembaruan.''',
        ],
        example: '''int jumlahBarang = 3;
const int batasGratisOngkir = 5;
jumlahBarang = jumlahBarang + 1;''',
        keyPoints: [
          'Variabel memberi nama pada data yang dapat berubah.',
          'Konstanta menandai nilai yang tidak perlu berubah.',
          'Gunakan nama yang menjelaskan arti data.',
        ],
      ),
      SubtopicLearningContent(
        heading: 'Jenis-Jenis Tipe Data',
        paragraphs: [
          '''Tipe data menjelaskan jenis nilai yang disimpan dan operasi yang masuk akal untuk nilai tersebut. Bilangan bulat, misalnya, cocok untuk jumlah barang; bilangan pecahan cocok untuk ukuran atau nilai yang memiliki bagian desimal. Teks digunakan untuk nama dan pesan, sedangkan nilai Boolean hanya memiliki dua keadaan: benar atau salah. Bahasa pemrograman dapat menyediakan tipe tambahan, seperti tanggal, daftar, atau objek. Memilih tipe yang tepat menghindari operasi yang tidak sesuai, misalnya mencoba menjumlahkan nama sebagai angka.''',
          '''Bahasa yang berbeda dapat memiliki nama tipe atau aturan konversi berbeda. Dalam Dart, int menyimpan bilangan bulat, double menyimpan bilangan pecahan, String menyimpan teks, dan bool menyimpan true atau false. Kumpulan nilai dapat disimpan dalam List. Nilai seperti “25” yang dibaca sebagai teks tidak otomatis sama dengan angka 25; jika perlu dihitung, program harus mengubahnya menjadi angka dan menangani kemungkinan konversi gagal. Validasi ini penting karena pengguna mungkin memasukkan huruf, mengosongkan formulir, atau memberi nilai di luar batas.''',
          '''Tipe data juga memengaruhi ketelitian dan perilaku operasi. Pembagian bilangan bulat pada beberapa bahasa mungkin menghasilkan bentuk berbeda dibanding pembagian pecahan, jadi periksa aturan bahasa yang digunakan. Jangan memilih tipe hanya karena nilai contoh saat ini cocok; pertimbangkan nilai yang mungkin muncul kemudian. Untuk umur, bilangan bulat masuk akal; untuk harga yang membutuhkan pecahan, tipe angka yang sesuai perlu dipilih. Dengan memahami tipe, kita dapat merancang input, penyimpanan, dan hasil program dengan lebih aman serta mengurangi kejutan ketika data diproses.''',
          '''Periksa juga batas nilai yang dapat disimpan dan bentuk data dari sumbernya. Formulir biasanya mengirim teks meskipun kolomnya dimaksudkan sebagai angka, sehingga program perlu memvalidasi dan mengonversi sebelum perhitungan. Jika konversi tidak berhasil, berikan respons yang membantu pengguna memperbaiki masukan, bukan meneruskan nilai yang tidak sah. Untuk daftar, pastikan elemen-elemennya memiliki bentuk yang konsisten agar dapat diproses dengan aturan yang sama. Pemilihan tipe bukan hanya urusan deklarasi; keputusan ini menentukan cara program menerima, memeriksa, mengolah, dan menyajikan data.''',
        ],
        example: '''String nama = "Rani";
int jumlahBuku = 4;
double suhu = 27.5;
bool sudahMembayar = false;''',
        keyPoints: [
          'Tipe data mengelompokkan nilai dan operasi yang sesuai.',
          'Teks angka perlu dikonversi sebelum digunakan dalam hitungan.',
          'Validasi diperlukan ketika konversi atau input dapat gagal.',
        ],
      ),
      SubtopicLearningContent(
        heading: 'Operator Aritmatika, Perbandingan, dan Logika',
        paragraphs: [
          '''Operator aritmatika melakukan perhitungan seperti penjumlahan, pengurangan, perkalian, pembagian, dan sisa pembagian. Sisa pembagian sering berguna untuk memeriksa apakah suatu bilangan genap: jika sisa pembagian dengan dua adalah nol, bilangan itu genap. Urutan operasi mengikuti aturan matematika dan tanda kurung dapat memperjelas maksud. Saat menghitung total belanja, misalnya, kalikan harga satuan dengan jumlah lebih dahulu, lalu tambahkan biaya lain. Tulis ekspresi yang mudah dibaca agar kesalahan urutan lebih mudah ditemukan.''',
          '''Operator perbandingan membandingkan dua nilai dan menghasilkan Boolean. Contohnya, lebih besar dari, lebih kecil dari, sama dengan, atau tidak sama dengan. Hasil perbandingan dapat dipakai dalam kondisi. Berhati-hatilah membedakan operator pemberian nilai dan operator pembanding karena lambangnya berbeda menurut bahasa. Operator logika menggabungkan atau membalikkan kondisi: AND bernilai benar jika kedua kondisi benar, OR benar jika sekurang-kurangnya satu benar, dan NOT membalikkan hasil. Makna tersebut perlu diterapkan sesuai kebutuhan, bukan dipilih hanya berdasarkan nama operator.''',
          '''Gabungan operator dapat membuat syarat yang lebih lengkap. Sebagai contoh, diskon khusus mungkin berlaku jika jumlah barang minimal tiga dan pelanggan memiliki kartu anggota. Kondisi AND memastikan kedua syarat dipenuhi. Tanda kurung membantu menunjukkan kelompok kondisi dan menghindari salah tafsir. Uji ekspresi dengan tabel kasus: ketika semua syarat benar, satu syarat salah, atau semua syarat salah. Dengan demikian, kita mengetahui apakah hasil Boolean sesuai harapan sebelum memasukkannya ke struktur percabangan.''',
          '''Perhatikan juga aturan prioritas operator yang digunakan bahasa. Tanda kurung sebaiknya ditambahkan ketika ekspresi memuat beberapa operasi agar maksudnya tidak bergantung pada tebakan pembaca. Untuk perhitungan bertingkat, bandingkan hasil langkah antara dengan kalkulasi manual. Untuk kondisi, tulis setiap syarat menjadi bagian kecil lalu uji kombinasi nilai benar dan salah. Contohnya, verifikasi apakah transaksi dengan jumlah cukup tetapi tanpa keanggotaan memang tidak mendapat diskon khusus. Pemeriksaan tersebut penting karena satu operator yang keliru dapat mengubah banyak keputusan program meskipun kode tetap dapat dijalankan. Uraikan ekspresi panjang ke beberapa variabel Boolean apabila itu membuat aturan lebih mudah diperiksa.''',
        ],
        example: '''int jumlah = 4;
bool cukupUntukDiskon = jumlah >= 3;
bool anggota = true;
bool dapatDiskon = cukupUntukDiskon && anggota;''',
        keyPoints: [
          'Aritmatika menghitung nilai numerik.',
          'Perbandingan menghasilkan nilai benar atau salah.',
          'AND, OR, dan NOT menggabungkan atau membalikkan kondisi.',
        ],
      ),
    ],
  ),
  LearningMaterial(
    subject: 'Logika Pemrograman',
    title: 'Materi 4 — Struktur Percabangan',
    subtopics: [
      '1. Konsep Kondisi',
      '2. Percabangan IF dan ELSE',
      '3. Percabangan Bertingkat',
    ],
    overviewHeading: 'Memilih langkah berdasarkan keadaan',
    overview:
        'Percabangan membuat program mengambil tindakan berbeda berdasarkan '
        'nilai kondisi yang diperiksa.',
    keyPoints: [
      'Kondisi menghasilkan nilai Boolean: benar atau salah.',
      'IF dan ELSE memilih tindakan untuk keadaan yang berbeda.',
      'Percabangan bertingkat perlu disusun agar semua kasus tertangani.',
    ],
    subtopicContents: [
      SubtopicLearningContent(
        heading: 'Konsep Kondisi',
        paragraphs: [
          '''Kondisi adalah pernyataan yang dapat dinilai benar atau salah. Program menggunakan kondisi untuk memilih tindakan sesuai keadaan saat itu. Kondisi biasanya dibentuk dengan operator perbandingan, seperti apakah saldo cukup untuk membayar atau apakah nilai mencapai batas kelulusan. Hasil pemeriksaan disebut nilai Boolean. Kondisi yang baik menyatakan satu aturan dengan jelas dan menggunakan data yang tepat. Sebelum ditulis ke kode, ungkapkan aturan tersebut dengan kalimat sederhana agar tidak tertukar antara syarat dan tindakan.''',
          '''Beberapa aturan menggabungkan lebih dari satu kondisi. Misalnya, pengguna boleh meminjam buku jika akunnya aktif dan belum melewati batas pinjaman. Operator AND menyatakan bahwa keduanya harus benar. Jika cukup memenuhi salah satu dari beberapa syarat, gunakan OR. Pastikan makna operator sesuai aturan sebenarnya. Tanda kurung dapat menunjukkan kelompok pemeriksaan ketika beberapa operator dipakai bersamaan. Uji kombinasi nilai benar dan salah untuk memastikan keputusan yang dihasilkan sama dengan kebijakan yang dimaksud.''',
          '''Hindari membandingkan data yang tidak sejenis atau menggunakan batas yang keliru. Aturan “minimal 18 tahun” biasanya ditulis usia lebih besar atau sama dengan 18, bukan hanya lebih besar dari 18. Perbedaan satu nilai ini disebut kasus batas dan sering menjadi sumber kesalahan. Uji kondisi pada nilai tepat di bawah batas, tepat pada batas, dan di atas batas. Jika kondisi sulit dipahami, pecah menjadi variabel Boolean bernama jelas seperti memenuhiSyarat. Langkah ini membuat cabang program berikutnya mudah dibaca dan diuji.''',
          '''Syarat yang melibatkan beberapa nilai sebaiknya diuji satu per satu sebelum digabungkan. Catat kombinasi input dan hasil yang diharapkan agar aturan tidak hanya diuji pada keadaan yang menguntungkan. Untuk izin masuk, misalnya, uji akun aktif dengan sandi benar, akun aktif dengan sandi salah, dan akun tidak aktif dengan sandi benar. Tiga contoh tersebut mengungkap apakah semua bagian kondisi berpengaruh seperti yang direncanakan. Jika hasilnya tidak sesuai, periksa operator, tanda pembanding, serta nilai batas. Menamai kondisi dengan kalimat positif juga mengurangi kebingungan saat membaca cabang berikutnya.''',
        ],
        example: 'Untuk mengizinkan peminjaman, periksa bahwa akun aktif dan jumlah buku yang dipinjam masih di bawah batas. Uji juga keadaan akun tidak aktif dan keadaan batas pinjaman tepat tercapai.',
        keyPoints: [
          'Kondisi menghasilkan Boolean yang menentukan jalur program.',
          'AND mengharuskan semua syarat benar; OR cukup salah satu.',
          'Kasus batas wajib diuji secara khusus.',
        ],
      ),
      SubtopicLearningContent(
        heading: 'Percabangan IF dan ELSE',
        paragraphs: [
          '''Struktur IF menjalankan satu kelompok instruksi hanya ketika kondisi bernilai benar. ELSE menyediakan tindakan alternatif saat kondisi itu salah. Dengan demikian, program dapat menanggapi keadaan berbeda tanpa menjalankan semua instruksi sekaligus. Dalam pseudocode, pola dasarnya adalah “JIKA kondisi MAKA lakukan tindakan; JIKA TIDAK lakukan alternatif”. Pada kode, batas blok dapat ditandai kurung kurawal, indentasi, atau aturan bahasa lainnya. Pastikan tindakan yang terkait berada pada cabang yang tepat.''',
          '''Sebuah IF tanpa ELSE sesuai ketika tidak ada tindakan khusus untuk keadaan salah. Jika ada beberapa pilihan yang saling eksklusif, rangkaian ELSE IF dapat memeriksa kondisi lain secara berurutan. Urutan pemeriksaan penting: ketika satu cabang sudah cocok, cabang setelahnya biasanya tidak dijalankan. Karena itu, aturan yang lebih khusus sebaiknya diperiksa sebelum aturan umum jika aturan umum akan menutupi kondisi khusus. Cabang terakhir dapat menjadi ELSE untuk menangani semua keadaan yang tersisa.''',
          '''Gunakan percabangan secukupnya. Jika banyak kondisi memiliki hasil yang sama, pertimbangkan menggabungkan syarat dengan operator logika agar alurnya lebih jelas. Hindari kondisi yang saling bertentangan atau tumpang tindih tanpa aturan prioritas. Setelah menulis struktur, uji setiap jalur dengan setidaknya satu contoh. Untuk penilaian, misalnya, uji nilai tepat di batas kelulusan dan satu nilai di bawahnya. Pengujian ini memastikan cabang yang benar dijalankan, bukan hanya memastikan program dapat dikompilasi.''',
          '''Untuk beberapa kategori, tentukan apakah kondisi saling eksklusif atau memiliki prioritas. Jika rentang nilai diperiksa berurutan, tempatkan batas yang spesifik pada urutan yang tepat agar tidak tertangkap cabang sebelumnya. Sertakan ELSE terakhir ketika semua nilai yang tersisa perlu ditangani, misalnya untuk menampilkan pesan bahwa input berada di luar rentang. Tidak selalu perlu membuat cabang untuk keadaan yang mustahil, tetapi asumsi tersebut harus jelas dan dapat dijelaskan. Membaca struktur dari atas ke bawah sambil mencoba nilai contoh akan membantu melihat jalur yang sebenarnya diambil program. Hindari mengulang pemeriksaan yang sama jika hasilnya sudah diketahui dari kondisi sebelumnya.''',
        ],
        example: '''if (nilai >= 60) {
  print("Lulus");
} else {
  print("Belum lulus");
}''',
        keyPoints: [
          'IF menjalankan instruksi ketika kondisi benar.',
          'ELSE menangani keadaan ketika kondisi salah.',
          'Uji setiap cabang, terutama nilai di sekitar batas.',
        ],
      ),
      SubtopicLearningContent(
        heading: 'Percabangan Bertingkat',
        paragraphs: [
          '''Percabangan bertingkat terjadi ketika sebuah kondisi diperiksa di dalam cabang kondisi lain, atau ketika beberapa pilihan diperiksa berurutan. Struktur ini berguna saat keputusan memiliki beberapa tahap. Contohnya, sistem menentukan apakah mahasiswa memenuhi syarat mengikuti ujian; jika memenuhi, sistem kembali memeriksa apakah seluruh tugas telah dikumpulkan untuk menentukan status administrasinya. Setiap tingkat sebaiknya memiliki tujuan yang jelas agar pembaca mengetahui mengapa pemeriksaan lanjutan hanya dilakukan pada jalur tertentu.''',
          '''Terlalu banyak tingkat IF yang bertumpuk membuat kode sulit dibaca dan rawan salah memasangkan cabang. Gunakan indentasi secara konsisten, pilih nama Boolean yang menjelaskan maksud, dan pertimbangkan memisahkan aturan menjadi fungsi kecil jika bahasa yang digunakan mendukungnya. Jika beberapa pilihan berasal dari satu nilai kategori, struktur pilihan seperti switch atau konstruksi setara mungkin lebih mudah dipahami daripada banyak IF, tetapi pemilihan itu bergantung pada bahasa dan kebutuhan.''',
          '''Periksa kelengkapan cabang dengan membuat daftar seluruh kemungkinan yang relevan. Apakah nilai kosong ditangani? Apakah nilai di luar rentang mendapat respons yang jelas? Pada kondisi bertingkat, evaluasi cabang luar lebih dahulu, lalu periksa kondisi di dalamnya. Susun kasus uji dari jalur paling umum sampai pengecualian. Cara ini membantu mendeteksi cabang yang tidak pernah dapat dicapai atau yang menampilkan pesan keliru. Struktur yang baik tidak hanya menghasilkan keputusan benar, tetapi juga tetap mudah dirawat ketika aturan berubah.''',
          '''Sebelum menambah tingkat baru, pertimbangkan apakah aturan dapat ditulis lebih sederhana tanpa mengurangi kejelasan. Fungsi kecil atau variabel Boolean yang bernama baik dapat menjelaskan satu bagian keputusan, tetapi jangan memecahnya sampai hubungan antaraturan hilang. Saat perubahan kebutuhan datang, periksa kembali urutan cabang dan jalur default. Uji kombinasi yang menunjukkan perbedaan keputusan, bukan hanya beberapa contoh yang menghasilkan cabang sama. Jika pembaca lain dapat menjelaskan alasan setiap langkah tanpa menebak, struktur tersebut biasanya lebih mudah dipelihara dan dikembangkan. Catatan singkat tentang aturan bisnis juga membantu ketika batas atau kebijakan perlu diperbarui pada masa mendatang.''',
        ],
        example: '''if (nilai >= 60) {
  if (tugasLengkap) {
    print("Lulus dan administrasi lengkap");
  } else {
    print("Lulus, tugas perlu dilengkapi");
  }
} else {
  print("Belum lulus");
}''',
        keyPoints: [
          'Percabangan bertingkat menangani keputusan beberapa tahap.',
          'Indentasi dan nama kondisi yang bermakna menjaga keterbacaan.',
          'Daftar kemungkinan membantu menemukan cabang yang terlewat.',
        ],
      ),
    ],
  ),
  LearningMaterial(
    subject: 'Logika Pemrograman',
    title: 'Materi 5 — Struktur Perulangan',
    subtopics: [
      '1. Konsep Perulangan',
      '2. Perulangan FOR dan WHILE',
      '3. Penerapan Algoritma Sederhana',
    ],
    overviewHeading: 'Mengulang langkah secara terkendali',
    overview:
        'Perulangan menjalankan kembali langkah yang sama selama jumlah '
        'pengulangan atau kondisi yang ditentukan masih berlaku.',
    keyPoints: [
      'Perulangan mengurangi instruksi berulang yang ditulis satu per satu.',
      'FOR cocok ketika jumlah pengulangan diketahui.',
      'WHILE berjalan selama kondisi benar dan memerlukan kondisi berhenti.',
    ],
    subtopicContents: [
      SubtopicLearningContent(
        heading: 'Konsep Perulangan',
        paragraphs: [
          '''Perulangan adalah struktur yang menjalankan kembali satu atau beberapa instruksi. Tanpa perulangan, program yang menjumlahkan banyak angka mungkin harus menuliskan operasi yang sama berkali-kali. Dengan perulangan, satu kelompok langkah dapat diterapkan pada setiap data. Struktur ini berguna untuk memproses daftar, menghitung total, memeriksa jawaban, atau meminta input hingga memenuhi aturan. Sebelum membuat perulangan, tentukan pekerjaan yang diulang, kapan pengulangan dimulai, dan kapan harus berhenti.''',
          '''Setiap perulangan perlu memiliki kemajuan menuju kondisi berhenti. Pada perulangan berbasis penghitung, nilai penghitung diperbarui setiap putaran. Pada perulangan berbasis kondisi, data yang memengaruhi kondisi harus berubah atau tersedia cara lain untuk keluar. Jika tidak, kondisi bisa selalu benar dan program berulang tanpa akhir. Perhatikan juga apakah langkah penghitung bertambah atau berkurang sesuai arah yang diinginkan. Kesalahan batas dapat menyebabkan satu putaran terlalu banyak atau terlalu sedikit.''',
          '''Untuk menelusuri perulangan, buat tabel yang mencatat nilai variabel sebelum dan sesudah setiap putaran. Periksa keadaan awal, putaran pertama, putaran terakhir, lalu keadaan setelah kondisi menjadi salah. Tentukan juga perilaku untuk data kosong: apakah hasilnya nol, pesan khusus, atau keadaan lain? Pengujian batas membantu memastikan jumlah putaran tepat. Perulangan membuat kode lebih ringkas, tetapi bukan berarti selalu lebih baik; gunakan hanya ketika ada pekerjaan berulang yang jelas dan kondisi berhentinya dapat dijelaskan.''',
          '''Satu putaran biasanya menggunakan data berikutnya, memperbarui nilai penghitung atau akumulasi, kemudian kembali memeriksa aturan berhenti. Urutan tindakan itu harus konsisten supaya satu item tidak terlewat atau dihitung dua kali. Untuk menghitung jumlah nilai yang memenuhi syarat, misalnya, penghitung hanya bertambah ketika kondisi nilai terpenuhi, tetapi indeks data tetap bergerak pada setiap putaran. Bedakan dengan jelas variabel yang mengatur kemajuan dan variabel yang menyimpan hasil. Pemisahan tersebut membuat penelusuran lebih mudah dan membantu mengidentifikasi alasan loop terlalu cepat selesai atau terus berjalan. Bila jumlah data sangat besar, periksa juga apakah langkah yang sama dapat dilakukan tanpa pemrosesan yang berlebihan.''',
        ],
        example: 'Saat memeriksa sepuluh daftar hadir, gunakan satu langkah pemeriksaan yang diulang untuk setiap nama. Hentikan proses setelah semua nama diperiksa, bukan setelah satu nama.',
        keyPoints: [
          'Perulangan menjalankan instruksi berulang untuk data atau proses.',
          'Pastikan setiap putaran membawa program menuju kondisi berhenti.',
          'Uji jumlah putaran dan keadaan batas.',
        ],
      ),
      SubtopicLearningContent(
        heading: 'Perulangan FOR dan WHILE',
        paragraphs: [
          '''FOR umumnya digunakan ketika jumlah pengulangan atau rentang nilai sudah diketahui. Struktur ini sering memuat nilai awal, syarat untuk melanjutkan, dan perubahan penghitung. Misalnya, untuk menampilkan nomor dari satu sampai lima, penghitung dimulai dari satu lalu bertambah satu hingga melewati lima. Bahasa yang berbeda memiliki sintaks FOR yang berbeda, jadi perhatikan batas akhirnya: sebagian rentang tidak menyertakan nilai akhir. Pastikan indeks pertama dan terakhir sesuai jumlah data yang diproses.''',
          '''WHILE memeriksa kondisi sebelum menjalankan badan perulangan. Instruksi dijalankan selama kondisi masih benar, sehingga jumlah putaran dapat bergantung pada data yang berubah. WHILE cocok ketika kita belum tahu berapa kali proses harus dilakukan, seperti meminta pengguna memasukkan kode sampai benar atau selama saldo masih cukup untuk transaksi. Perbarui data yang digunakan oleh kondisi di dalam alur, jika tidak program dapat terjebak. Bila kondisi sejak awal salah, badan WHILE mungkin tidak dijalankan sama sekali.''',
          '''Pilih jenis perulangan berdasarkan masalah, bukan kebiasaan. Jika jumlah langkah jelas, FOR biasanya menunjukkan maksud dengan lebih langsung. Jika pengulangan bergantung pada suatu keadaan, WHILE dapat membuat aturan berhenti lebih jelas. Dalam kedua bentuk, periksa kondisi awal, perubahan setiap putaran, dan kondisi keluar. Gunakan nama penghitung yang bermakna, hindari perubahan penghitung yang tersebar, dan uji nilai minimum maupun maksimum. Dengan demikian, alur perulangan mudah diperiksa dan tidak melewatkan atau menggandakan data.''',
          '''Perulangan FOR lazim memeriksa kondisi sebelum setiap putaran; pahami apakah batas akhir ikut diproses sesuai sintaks bahasa. Penghitung yang mulai dari nol sering cocok untuk indeks daftar, sedangkan nomor urut untuk tampilan dapat dimulai dari satu. Pada WHILE, pastikan kondisi dapat berubah karena tindakan di dalam loop atau input baru. Jika proses perlu dijalankan setidaknya satu kali sebelum kondisi diperiksa, beberapa bahasa menyediakan pola do-while atau bentuk setara. Apa pun bentuknya, tuliskan kondisi keluar dengan sengaja dan uji kasus ketika kondisi awal langsung salah. Hindari mengubah penghitung dari beberapa tempat karena hal itu menyulitkan prediksi jumlah putaran.''',
        ],
        example: '''for (var nomor = 1; nomor <= 5; nomor++) {
  print(nomor);
}

while (saldo >= harga) {
  saldo = saldo - harga;
}''',
        keyPoints: [
          'FOR sesuai untuk jumlah atau rentang pengulangan yang diketahui.',
          'WHILE sesuai saat pengulangan ditentukan oleh kondisi.',
          'Periksa batas, pembaruan penghitung, dan kondisi berhenti.',
        ],
      ),
      SubtopicLearningContent(
        heading: 'Penerapan Algoritma Sederhana',
        paragraphs: [
          '''Algoritma sederhana sering menggabungkan input, variabel, operator, percabangan, dan perulangan. Contohnya adalah menghitung rata-rata nilai: program membaca sejumlah nilai, menambahkan setiap nilai ke variabel total, lalu membagi total dengan banyak data. Sebelum mengolah, tentukan apakah jumlah data valid dan bagaimana menangani daftar kosong. Jika daftar kosong, pembagian tidak boleh dilakukan karena banyak data bernilai nol. Perumusan kasus seperti ini menunjukkan bahwa solusi bukan hanya rumus utama, melainkan juga penanganan keadaan yang mungkin terjadi.''',
          '''Rancang algoritma dengan urutan yang dapat ditelusuri. Mulai dari menetapkan nilai awal total, ulangi untuk setiap nilai, tambahkan ke total, lalu hitung hasil setelah data selesai. Perulangan FOR dapat digunakan jika jumlah nilai diketahui. Jika program membaca nilai sampai pengguna memberi tanda berhenti, WHILE dapat lebih sesuai. Tambahkan kondisi untuk memeriksa apakah nilai berada dalam rentang yang diizinkan. Pemisahan langkah membuat kesalahan lebih mudah ditemukan: kita dapat menentukan apakah masalah berasal dari input, penjumlahan, penghitung, atau rumus akhir.''',
          '''Setelah algoritma selesai, uji menggunakan data yang hasilnya dapat dihitung manual. Gunakan satu nilai, beberapa nilai, nilai batas, serta input yang tidak valid. Misalnya, rata-rata 60 dan 80 harus menghasilkan 70. Periksa pula jumlah iterasi dan nilai total setelah setiap putaran. Jika hasil salah, telusuri tabel variabel daripada langsung mengubah kode secara acak. Kebiasaan merancang, menelusuri, dan menguji algoritma ini berlaku untuk banyak tugas lain, seperti menghitung total belanja, mencari nilai maksimum, atau menentukan jumlah item yang memenuhi syarat.''',
          '''Tuliskan juga asumsi program, misalnya semua nilai harus berada pada rentang tertentu dan banyak data diketahui dari awal. Asumsi membantu menentukan pemeriksaan input serta bentuk perulangan yang digunakan. Jika jumlah nilai diketahui, penghitung dapat membatasi jumlah pembacaan; jika pengguna menentukan akhir, kondisi penghentian perlu dirancang dengan jelas. Setelah menguji satu contoh, coba kasus tepi seperti daftar kosong, satu data, atau seluruh nilai berada pada batas yang sama. Pengujian ini memastikan algoritma tidak hanya benar untuk contoh pilihan, melainkan juga untuk variasi input yang wajar.''',
        ],
        example: '''BACA jumlahNilai
total = 0
ULANGI sebanyak jumlahNilai:
  BACA nilai
  total = total + nilai
JIKA jumlahNilai > 0:
  TAMPILKAN total / jumlahNilai''',
        keyPoints: [
          'Algoritma nyata sering menggabungkan beberapa konsep dasar.',
          'Inisialisasi nilai sebelum perulangan dan tangani data kosong.',
          'Uji hasil dengan contoh yang bisa dihitung secara manual.',
        ],
      ),
    ],
  ),
];
