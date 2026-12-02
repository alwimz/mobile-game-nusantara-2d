import '../../domain/models/game_models.dart';

class EduBookPage {
  final String chapterBadge;
  final String title;
  final String illustrationAsset;
  final List<String> paragraphs;
  final String funFact;
  final List<String> keyPoints;

  const EduBookPage({
    required this.chapterBadge,
    required this.title,
    required this.illustrationAsset,
    required this.paragraphs,
    required this.funFact,
    required this.keyPoints,
  });
}

class EduBookContent {
  final String bookId;
  final String regionLabel;
  final List<EduBookPage> pages;

  const EduBookContent({
    required this.bookId,
    required this.regionLabel,
    required this.pages,
  });
}

EduBookContent getEduBookContent(PusakaItemDto book) {
  return _booksById[book.id] ??
      EduBookContent(
        bookId: book.id,
        regionLabel: 'Pustaka Nusantara',
        pages: [
          EduBookPage(
            chapterBadge: 'Lembar 1 • Pengantar',
            title: book.name,
            illustrationAsset: book.iconAsset,
            paragraphs: [book.description],
            funFact:
                'Warisan budaya Nusantara diwariskan turun-temurun melalui arsitektur, seni, dan gotong royong.',
            keyPoints: const [
              'Pelajari keunikan tiap daerah di Indonesia',
              'Lestarikan budaya Nusantara bersama-sama',
            ],
          ),
        ],
      );
}

const Map<String, EduBookContent> _booksById = {
  'buku_arsitektur_sumatra': EduBookContent(
    bookId: 'buku_arsitektur_sumatra',
    regionLabel: 'Sumatra Barat • Minangkabau',
    pages: [
      EduBookPage(
        chapterBadge: 'Lembar 1 • Pengantar Kitab',
        title: 'Mengenal Rumah Gadang Minangkabau',
        illustrationAsset: 'assets/images/props/prop_rumah_gadang.png',
        paragraphs: [
          'Rumah Gadang adalah rumah adat kebanggaan masyarakat Minangkabau di Sumatra Barat. Kata "Gadang" berarti besar, bukan hanya karena ukurannya, melainkan karena fungsinya sebagai pusat musyawarah keluarga besar.',
          'Atapnya yang melengkung runcing ke atas disebut "gonjong", menyerupai tanduk kerbau yang melambangkan ketangguhan dan kemenangan.',
        ],
        funFact:
            'Jumlah gonjong pada atap Rumah Gadang biasanya ganjil (3, 5, 7, hingga 9) sesuai status dan jumlah ruang keluarga.',
        keyPoints: [
          'Bentuk atap gonjong terinspirasi tanduk kerbau',
          'Menjadi tempat tinggal sekaligus balai adat keluarga',
        ],
      ),
      EduBookPage(
        chapterBadge: 'Lembar 2 • Teknik Konstruksi',
        title: 'Pasak Kayu & Fondasi Batu Tahan Gempa',
        illustrationAsset: 'assets/images/card_sumatra.png',
        paragraphs: [
          'Keajaiban teknik leluhur Minangkabau terletak pada sambungan tiangnya yang sama sekali tidak menggunakan paku besi, melainkan pasak dan baji kayu.',
          'Tiang-tiangnya tidak ditanam ke dalam tanah, melainkan ditumpangkan di atas batu datar (batu sandi). Saat gempa mengguncang, seluruh struktur dapat bergeser luwes mengikuti getaran tanpa roboh.',
        ],
        funFact:
            'Tiang utama Rumah Gadang dimiringkan sedikit ke luar sekitar 3–5 derajat agar konstruksi semakin kokoh menahan angin lembah.',
        keyPoints: [
          'Bebas paku besi: memakai sambungan pasak kayu lentur',
          'Tiang bertumpu di atas batu sandi agar tahan gempa',
        ],
      ),
      EduBookPage(
        chapterBadge: 'Lembar 3 • Ukiran & Rangkiang',
        title: 'Ukiran Alam Takambang & Lumbung Padi',
        illustrationAsset: 'assets/images/props/prop_rumah_gadang.png',
        paragraphs: [
          'Dinding papan Rumah Gadang dipenuhi ukiran bermotif tumbuhan, bunga, dan sulur paku yang mencerminkan falsafah "Alam Takambang Jadi Guru" (alam semesta adalah guru kehidupan).',
          'Di halaman depan berdiri lumbung padi kecil beratap gonjong bernama Rangkiang untuk menyimpan cadangan pangan bagi seluruh kerabat dan warga yang membutuhkan.',
        ],
        funFact:
            'Ada empat jenis Rangkiang dengan fungsi khusus, termasuk "Sitinjau Lauik" yang hasil padinya khusus untuk membantu warga kurang mampu.',
        keyPoints: [
          'Motif ukiran selalu terinspirasi harmoni alam',
          'Rangkiang menjaga ketahanan pangan bersama',
        ],
      ),
      EduBookPage(
        chapterBadge: 'Lembar 4 • Sejarah Bukittinggi',
        title: 'Menara Jam Gadang & Mesin Kembar Dunia',
        illustrationAsset: 'assets/images/props/prop_jam_gadang.png',
        paragraphs: [
          'Menara Jam Gadang berdiri megah setinggi 26 meter di pusat kota Bukittinggi sejak tahun 1926. Jam mekaniknya dirancang menggunakan mesin langka yang hanya dibuat dua unit di dunia.',
          'Setelah Indonesia merdeka, atap menara ini diubah menjadi bentuk atap gonjong khas Minangkabau sebagai simbol jati diri bangsa yang berdaulat.',
        ],
        funFact:
            'Angka empat Romawi pada Jam Gadang ditulis "IIII" bukan "IV", menjadikannya ciri unik yang selalu memikat wisatawan.',
        keyPoints: [
          'Dibangun tahun 1926 di jantung Bukittinggi',
          'Atap gonjong ditambahkan sebagai lambang identitas Nusantara',
        ],
      ),
      EduBookPage(
        chapterBadge: 'Lembar 5 • Rangkuman',
        title: 'Nilai Luhur Arsitektur Sumatra',
        illustrationAsset: 'assets/images/bg_world_sumatra.png',
        paragraphs: [
          'Dari Rumah Gadang hingga Menara Jam Gadang, arsitektur Minangkabau mengajarkan keseimbangan antara kecerdasan teknik ramah bencana, keindahan seni ukir, dan kepedulian sosial.',
          'Menjaga bangunan bersejarah berarti merawat ilmu pengetahuan nenek moyang untuk generasi masa depan.',
        ],
        funFact:
            'Banyak arsitek modern dunia mempelajari sistem batu sandi Rumah Gadang sebagai inspirasi bangunan tahan gempa masa kini.',
        keyPoints: [
          'Kearifan lokal berpadu teknologi tahan gempa alami',
          'Gotong royong dan musyawarah menjadi jiwa budaya Minang',
        ],
      ),
    ],
  ),
  'buku_hikayat_majapahit': EduBookContent(
    bookId: 'buku_hikayat_majapahit',
    regionLabel: 'Pulau Jawa • Majapahit & Mataram',
    pages: [
      EduBookPage(
        chapterBadge: 'Lembar 1 • Pengantar Kitab',
        title: 'Kejayaan Nusantara Era Majapahit',
        illustrationAsset: 'assets/images/props/prop_candi_majapahit.png',
        paragraphs: [
          'Kerajaan Majapahit yang berpusat di Trowulan, Jawa Timur (abad ke-13 hingga ke-16) dikenal sebagai salah satu kerajaan maritim dan agraris terbesar di Asia Tenggara.',
          'Di masa kejayaannya, seni arsitektur bata merah, tata kota kanal air, sastra kakawin, hingga tradisi menempa keris berkembang sangat pesat.',
        ],
        funFact:
            'Ibu kota Majapahit di Trowulan memiliki sistem kanal dan kolam penampung air raksasa bernama Kolam Segaran seluas lebih dari 6 hektar.',
        keyPoints: [
          'Trowulan menjadi pusat peradaban kota air kuno',
          'Menyatukan budaya maritim dan seni bangunan bata merah',
        ],
      ),
      EduBookPage(
        chapterBadge: 'Lembar 2 • Teknik Bata Gosok',
        title: 'Rahasia Candi Bata Tanpa Semen',
        illustrationAsset: 'assets/images/tiles/tile_brick.png',
        paragraphs: [
          'Candi-candi peninggalan Majapahit seperti Candi Bajang Ratu, Candi Tikus, dan Candi Brahu dibangun dari ribuan bata terakota merah berkualitas tinggi.',
          'Uniknya, para perajin tidak memakai adukan semen kapur. Dua bata digosokkan satu sama lain dengan sedikit air hingga permukaannya rata sempurna dan saling mengunci rapat!',
        ],
        funFact:
            'Teknik bata gosok membuat bangunan sedikit lentur dan kedap air sehingga mampu bertahan lebih dari tujuh abad.',
        keyPoints: [
          'Bata terakota digosok hingga presisi saling mengikat',
          'Struktur tetap kokoh selama ratusan tahun',
        ],
      ),
      EduBookPage(
        chapterBadge: 'Lembar 3 • Batu Andesit & Relief',
        title: 'Kemegahan Borobudur & Prambanan',
        illustrationAsset: 'assets/images/tiles/tile_stone_candi.png',
        paragraphs: [
          'Selain bata merah, kerajaan-kerajaan di Jawa Tengah membangun candi agung dari balok batu vulkanik andesit yang disusun dengan sistem kunci ekor burung (interlocking).',
          'Dinding Candi Prambanan dan Borobudur dipahat dengan ribuan panel relief kisah Ramayana serta ajaran kebajikan budi pekerti.',
        ],
        funFact:
            'Candi Borobudur tersusun dari sekitar 2 juta balok batu vulkanik yang dipahat tanpa menggunakan perekat semen modern.',
        keyPoints: [
          'Sistem kunci batu vulkanik tahan guncangan zaman',
          'Relief candi menyimpan catatan sejarah dan moral Nusantara',
        ],
      ),
      EduBookPage(
        chapterBadge: 'Lembar 4 • Falsafah Persatuan',
        title: 'Makna Luhur Bhinneka Tunggal Ika',
        illustrationAsset: 'assets/images/card_jawa.png',
        paragraphs: [
          'Semboyan negara Indonesia, "Bhinneka Tunggal Ika", berasal dari Kitab Kakawin Sutasoma karya Mpu Tantular pada masa Kerajaan Majapahit.',
          'Kalimat tersebut menegaskan bahwa meskipun adat istiadat, bahasa daerah, dan suku bangsa beragam, seluruhnya tetap satu kesatuan dalam persaudaraan Nusantara.',
        ],
        funFact:
            'Frasa lengkapnya berbunyi "Bhinneka Tunggal Ika Tan Hana Dharma Mangrwa" yang berarti berbeda-beda tetapi tetap satu jua.',
        keyPoints: [
          'Ditulis oleh Mpu Tantular dalam Kakawin Sutasoma',
          'Menjadi pilar persatuan dari Sabang sampai Merauke',
        ],
      ),
      EduBookPage(
        chapterBadge: 'Lembar 5 • Rangkuman',
        title: 'Warisan Ilmu & Budi Pekerti Jawa',
        illustrationAsset: 'assets/images/bg_world_jawa.png',
        paragraphs: [
          'Kecerdasan rekayasa bata gosok, ketelitian pemahat batu andesit, dan kebijaksanaan toleransi dalam Bhinneka Tunggal Ika adalah warisan berharga tanah Jawa bagi seluruh Indonesia.',
          'Setiap jejak candi mengingatkan kita untuk terus belajar, berkarya tekun, dan menjaga kerukunan.',
        ],
        funFact:
            'Motif Surya Majapahit yang berbentuk matahari bersudut delapan hingga kini sering menjadi inspirasi desain logo dan ornamen Nusantara.',
        keyPoints: [
          'Menghargai ilmu teknik dan karya seni leluhur',
          'Mengamalkan persatuan dalam keberagaman sehari-hari',
        ],
      ),
    ],
  ),
  'buku_ukiran_toraja': EduBookContent(
    bookId: 'buku_ukiran_toraja',
    regionLabel: 'Sulawesi Selatan • Suku Toraja',
    pages: [
      EduBookPage(
        chapterBadge: 'Lembar 1 • Pengantar Kitab',
        title: 'Tongkonan: Rumah Persatuan Keluarga',
        illustrationAsset: 'assets/images/props/prop_tongkonan.png',
        paragraphs: [
          'Di dataran tinggi Sulawesi Selatan berdiri megah rumah adat Tongkonan. Nama "Tongkonan" berasal dari kata "tongkon" yang berarti duduk bersama untuk bermusyawarah.',
          'Atapnya yang melengkung tajam menyerupai perahu leluhur selalu menghadap ke utara sebagai simbol arah kebajikan dan asal muasal kehidupan.',
        ],
        funFact:
            'Di depan Tongkonan terdapat deretan tanduk kerbau pada tiang "tulak somba" yang menjadi penanda sejarah upacara keluarga.',
        keyPoints: [
          'Atap melengkung dibuat dari susunan bambu berlapis',
          'Menjadi pusat kebersamaan dan adat Suku Toraja',
        ],
      ),
      EduBookPage(
        chapterBadge: 'Lembar 2 • Seni Ukir Passura\'',
        title: 'Lebih dari 60 Motif Ukiran Penuh Makna',
        illustrationAsset: 'assets/images/props/prop_totem_toraja.png',
        paragraphs: [
          'Setiap inci dinding kayu Tongkonan dan pilar batu megalitik dihiasi ukiran geometris bernama "Passura\'" (tulisan/ukiran). Terdapat lebih dari 60 motif dasar yang diwariskan turun-temurun.',
          'Motif seperti Pa\'tedong (kepala kerbau) melambangkan kemakmuran, sedangkan Pa\'barre Allo (matahari bersinar) melambangkan keagungan dan harapan cerah.',
        ],
        funFact:
            'Secara tradisional, warna Passura\' menggunakan empat pigmen alami: merah tanah liat, hitam arang, kuning kunyit, dan putih kapur.',
        keyPoints: [
          'Passura\' berfungsi sebagai bahasa visual dan nasihat hidup',
          'Menggunakan 4 warna sakral alami Nusantara',
        ],
      ),
      EduBookPage(
        chapterBadge: 'Lembar 3 • Tenun & Guci Pusaka',
        title: 'Filosofi Belah Ketupat & Guci Leluhur',
        illustrationAsset: 'assets/images/props/prop_urn_toraja.png',
        paragraphs: [
          'Motif belah ketupat merah-krem-hitam tidak hanya hadir di kayu ukir, tetapi juga ditenun menjadi kain adat dan dilukis pada guci keramik pusaka Toraja.',
          'Pola geometris simetris tersebut mengajarkan keseimbangan antara hubungan manusia dengan sesama, alam semesta, dan Sang Pencipta.',
        ],
        funFact:
            'Pembuatan kain tenun tradisional Toraja bisa memakan waktu berminggu-minggu karena setiap benang diikat dan diwarnai secara teliti.',
        keyPoints: [
          'Motif tenun mencerminkan ketekunan dan keseimbangan',
          'Guci pusaka dirawat sebagai benda kehormatan keluarga',
        ],
      ),
      EduBookPage(
        chapterBadge: 'Lembar 4 • Tebing Batu Londa',
        title: 'Harmoni Alam Pegunungan & Tebing Karst',
        illustrationAsset: 'assets/images/card_toraja.png',
        paragraphs: [
          'Desa adat seperti Kete Kesu dan tebing kapur Londa memperlihatkan betapa masyarakat Toraja menyatu dengan bentang alam pegunungan dan sawah terasering.',
          'Menhir atau batu megalitikum (Simbuang) didirikan di lapangan upacara Rante sebagai tanda penghormatan mendalam kepada para leluhur.',
        ],
        funFact:
            'Desa Kete Kesu telah berdiri ratusan tahun dan menjadi salah satu kawasan cagar budaya paling lestari di Sulawesi.',
        keyPoints: [
          'Arsitektur adat menyatu rapi dengan lembah & tebing karst',
          'Penghormatan leluhur dan alam terjaga lestari',
        ],
      ),
      EduBookPage(
        chapterBadge: 'Lembar 5 • Rangkuman',
        title: 'Meneladani Kearifan Tanah Toraja',
        illustrationAsset: 'assets/images/bg_world_toraja.png',
        paragraphs: [
          'Keindahan Tongkonan, makna ukiran Passura\', serta kebersamaan dalam tradisi Toraja menunjukkan kekayaan seni rupa dan nilai kekeluargaan Indonesia timur.',
          'Mari kita jaga warisan ukiran dan arsitektur adat agar tidak punah ditelan zaman.',
        ],
        funFact:
            'Ukiran Pa\'sekong Kandaure menggambarkan tali manik-manik persaudaraan yang mengingatkan warga agar selalu hidup rukun.',
        keyPoints: [
          'Seni ukir adalah identitas luhur Suku Toraja',
          'Musyawarah dan ikatan keluarga adalah kekuatan utama',
        ],
      ),
    ],
  ),
  'buku_subak_timur': EduBookContent(
    bookId: 'buku_subak_timur',
    regionLabel: 'Bali • Kalimantan • Papua',
    pages: [
      EduBookPage(
        chapterBadge: 'Lembar 1 • Pulau Dewata Bali',
        title: 'Sistem Irigasi Subak & Tri Hita Karana',
        illustrationAsset: 'assets/images/card_bali.png',
        paragraphs: [
          'Di Pulau Bali, petani telah menerapkan sistem pengairan sawah terasering bernama Subak sejak abad ke-9. Air sungai pegunungan dibagikan secara adil dan bergiliran ke seluruh petak sawah.',
          'Subak berlandaskan falsafah Tri Hita Karana: harmoni antara manusia dengan Tuhan, sesama manusia, dan lingkungan alam.',
        ],
        funFact:
            'Lanskap Subak di Bali resmi diakui UNESCO sebagai Warisan Budaya Dunia sejak tahun 2012!',
        keyPoints: [
          'Pembagian air adil berbasis gotong royong petani',
          'Diakui UNESCO sebagai warisan tata kelola air dunia',
        ],
      ),
      EduBookPage(
        chapterBadge: 'Lembar 2 • Gerbang Pulau Bali',
        title: 'Makna Simetris Candi Bentar Bali',
        illustrationAsset: 'assets/images/props/prop_candi_bentar.png',
        paragraphs: [
          'Saat memasuki pura atau desa adat di Bali, kita disambut oleh gerbang batu tinggi yang terbelah dua simetris bernama Candi Bentar.',
          'Bentuknya melambangkan keseimbangan dua sisi kehidupan yang saling melengkapi agar setiap orang melangkah dengan hati yang tenang dan damai.',
        ],
        funFact:
            'Sisi kiri dan kanan Candi Bentar harus dipahat identik persis seolah sebuah gunung batu dibelah lurus menjadi dua.',
        keyPoints: [
          'Simbol keseimbangan alam dan ketenangan batin',
          'Menjadi gerbang penyambut khas budaya Bali',
        ],
      ),
      EduBookPage(
        chapterBadge: 'Lembar 3 • Rimba Borneo',
        title: 'Rumah Betang & Perisai Talawang Dayak',
        illustrationAsset: 'assets/images/props/prop_rumah_betang.png',
        paragraphs: [
          'Menyeberang ke Pulau Kalimantan, masyarakat Suku Dayak membangun Rumah Betang (rumah panjang) dari kayu ulin tahan air yang panjangnya bisa mencapai lebih dari 100 meter.',
          'Di bawah satu atap Rumah Betang hidup puluhan keluarga secara rukun. Para penjaganya juga dikenal akan seni ukir Perisai Talawang bermotif pelindung rimba.',
        ],
        funFact:
            'Kayu ulin Kalimantan dijuluki "kayu besi" karena justru bertambah keras apabila terendam air sungai dalam waktu lama.',
        keyPoints: [
          'Rumah Betang memupuk persaudaraan puluhan keluarga',
          'Dibangun tinggi di atas tiang kayu ulin tepi sungai',
        ],
      ),
      EduBookPage(
        chapterBadge: 'Lembar 4 • Lembah Baliem Papua',
        title: 'Kehangatan Rumah Honai & Totem Asmat',
        illustrationAsset: 'assets/images/props/prop_honai.png',
        paragraphs: [
          'Di dataran tinggi Lembah Baliem, Papua, Suku Dani membangun rumah bundar beratap jerami bernama Honai. Bentuk bundar tanpa jendela dirancang cerdas untuk menahan hawa dingin pegunungan.',
          'Sementara di pesisir selatan Papua, seniman Suku Asmat memahat pilar kayu mangrove raksasa (Bisj) dengan ukiran indah tanpa sketsa terlebih dahulu.',
        ],
        funFact:
            'Suhu di dalam Honai bisa terasa jauh lebih hangat daripada udara malam di luar pegunungan Jayawijaya yang dingin.',
        keyPoints: [
          'Desain bundar Honai menyimpan panas perapian secara alami',
          'Seni pahat Suku Asmat dikagumi museum seni dunia',
        ],
      ),
      EduBookPage(
        chapterBadge: 'Lembar 5 • Rangkuman Nusantara',
        title: 'Satu Harmoni dari Bali hingga Papua',
        illustrationAsset: 'assets/images/card_papua.png',
        paragraphs: [
          'Subak di Bali, Rumah Betang di Kalimantan, hingga Honai dan ukiran Asmat di Papua membuktikan bahwa setiap suku di Indonesia memiliki kecerdasan luar biasa dalam hidup selaras dengan alam.',
          'Dengan mempelajari budaya saudara kita di berbagai pulau, rasa cinta terhadap Nusantara akan tumbuh semakin kuat.',
        ],
        funFact:
            'Indonesia memiliki lebih dari 1.300 kelompok suku dan ratusan rumah adat unik yang tersebar di lebih dari 17.000 pulau.',
        keyPoints: [
          'Setiap pulau memiliki solusi arsitektur sesuai iklimnya',
          'Keberagaman Nusantara adalah kekayaan tak ternilai',
        ],
      ),
    ],
  ),
};
