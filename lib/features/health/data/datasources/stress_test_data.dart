class StressQuestion {
  final String question;
  final List<StressOption> options;

  StressQuestion({required this.question, required this.options});
}

class StressOption {
  final String text;
  final int score;

  StressOption(this.text, this.score);
}

class StressTestResult {
  final int minScore;
  final int maxScore;
  final String title;
  final String description;

  StressTestResult({
    required this.minScore,
    required this.maxScore,
    required this.title,
    required this.description,
  });
}

class StressTestData {
  // --- TEST 1: Umumiy Stress ---
  static final List<StressQuestion> test1Questions = [
    StressQuestion(
      question: "1. Siz tez-tez charchab qolasizmi?",
      options: [
        StressOption("Har doim", 3),
        StressOption("Ko'pincha", 2),
        StressOption("Ba'zan", 1),
        StressOption("Hech qachon", 0),
      ],
    ),
    StressQuestion(
      question: "2. O'zingizni asabiy his qilasizmi (tirishqoqlik, chuqur nafas olish, asabiy qimirlash)?",
      options: [
        StressOption("Har doim", 3),
        StressOption("Ko'pincha", 2),
        StressOption("Ba'zan", 1),
        StressOption("Hech qachon", 0),
      ],
    ),
    StressQuestion(
      question: "3. Tinchlanish yoki dam olish qiyin bo'ladimi?",
      options: [
        StressOption("Ha, deyarli doim", 3),
        StressOption("Ko'pincha", 2),
        StressOption("Ba'zan", 1),
        StressOption("Hech qachon", 0),
      ],
    ),
    StressQuestion(
      question: "4. Xayolingiz yoki diqqatingiz tez-tez tarqaladimi?",
      options: [
        StressOption("Har doim", 3),
        StressOption("Ko'pincha", 2),
        StressOption("Ba'zan", 1),
        StressOption("Hech qachon", 0),
      ],
    ),
    StressQuestion(
      question: "5. Sizga asabiy holatdan chiqib ketish qiyinmi?",
      options: [
        StressOption("Ha, deyarli doim", 3),
        StressOption("Ko'pincha", 2),
        StressOption("Ba'zan", 1),
        StressOption("Hech qachon", 0),
      ],
    ),
    StressQuestion(
      question: "6. Uyqu sifatingiz yomonlashganmi (kechki uyqu, charchoq, tez uyg'onish)?",
      options: [
        StressOption("Ha, deyarli doim", 3),
        StressOption("Ko'pincha", 2),
        StressOption("Ba'zan", 1),
        StressOption("Hech qachon", 0),
      ],
    ),
    StressQuestion(
      question: "7. Siz tez-tez ruhiy bosimni his qilasizmi (xavotir, qiynalish, g'azab)?",
      options: [
        StressOption("Har doim", 3),
        StressOption("Ko'pincha", 2),
        StressOption("Ba'zan", 1),
        StressOption("Hech qachon", 0),
      ],
    ),
  ];

  static final List<StressTestResult> test1Results = [
    StressTestResult(minScore: 0, maxScore: 7, title: "To'liq nazoratda", description: "Sizda stress darajasi past, ruhiy holat barqaror. NEAT va ruxsat mashqlari stressni pasaytiradi."),
    StressTestResult(minScore: 8, maxScore: 14, title: "O'rta daraja", description: "Sizda ba'zan stress paydo bo'ladi. Ko'proq ko'z gimnastikasi, mikro-pauza va nafas olish mashqlari yordam beradi."),
    StressTestResult(minScore: 15, maxScore: 18, title: "Yuqori stress", description: "Stress darajasi yuqori. Tana va aql faolligini muvozanatlashtirish uchun relaksatsiya usullari tavsiya etiladi."),
    StressTestResult(minScore: 19, maxScore: 21, title: "Juda yuqori", description: "Stress darajasi o'ta yuqori. Nafas olish mashqlari va ehtiyotkorlik bilan dam olish zarur."),
  ];

  // --- TEST 2: Kundalik Faollik (NEAT) ---
  static final List<StressQuestion> test2Questions = [
    StressQuestion(
      question: "1. Kun davomida qancha vaqt o'tirib o'tkazasiz?",
      options: [
        StressOption("6 soatdan kam", 0),
        StressOption("6-8 soat", 1),
        StressOption("8-10 soat", 2),
        StressOption("10 soatdan ko'p", 3),
      ],
    ),
    StressQuestion(
      question: "2. Kun davomida qancha vaqt yurib harakat qilasiz?",
      options: [
        StressOption("2 soatdan ko'p", 0),
        StressOption("1-2 soat", 1),
        StressOption("30 daqiqa", 2),
        StressOption("30 daqiqa yoki kam", 3),
      ],
    ),
    StressQuestion(
      question: "3. Uyda NEAT harakatlari (uy ishi, yurish, turish) qanchalik faol?",
      options: [
        StressOption("Doim", 0),
        StressOption("Ko'pincha", 1),
        StressOption("Ba'zan", 2),
        StressOption("Kam", 3),
      ],
    ),
    StressQuestion(
      question: "4. Ertalab o'zingizni charchoq his qilasizmi?",
      options: [
        StressOption("Hech qachon", 0),
        StressOption("Ba'zan", 1),
        StressOption("Ko'pincha", 2),
        StressOption("Har doim", 3),
      ],
    ),
    StressQuestion(
      question: "5. Kechqurun uyqudan oldin faolmisiz?",
      options: [
        StressOption("Ha, turib harakat qilaman", 0),
        StressOption("Ko'pincha", 1),
        StressOption("Ba'zan", 2),
        StressOption("Hech qachon", 3),
      ],
    ),
    StressQuestion(
      question: "6. Ish yoki o'qish paytida mikro-pauza qilasizmi (tik turish, qimirlash)?",
      options: [
        StressOption("Har doim", 0),
        StressOption("Ko'pincha", 1),
        StressOption("Ba'zan", 2),
        StressOption("Hech qachon", 3),
      ],
    ),
    StressQuestion(
      question: "7. Kun davomida telefon yoki ekranda juda ko'p o'tirishingizni his qilasizmi?",
      options: [
        StressOption("Hech qachon", 0),
        StressOption("Ba'zan", 1),
        StressOption("Ko'pincha", 2),
        StressOption("Doim", 3),
      ],
    ),
  ];

  static final List<StressTestResult> test2Results = [
    StressTestResult(minScore: 0, maxScore: 6, title: "Faol va barqaror", description: "Sizda faollik yuqori, charchoq darajasi past. Barqaror hayot tarzi saqlanmoqda."),
    StressTestResult(minScore: 7, maxScore: 12, title: "O'rta daraja", description: "Harakatlar o'rtacha. Ba'zan charchoq va stress his etiladi. Kunlik mikro-pauza tavsiya qilinadi."),
    StressTestResult(minScore: 13, maxScore: 18, title: "Passiv", description: "Faollik kam. Kun davomida charchoq va asabiylik ko'p. Faol harakat va ekrandan dam olish zarur."),
    StressTestResult(minScore: 19, maxScore: 21, title: "Juda passiv", description: "Deyarli harakat yo'q, stress yuqori. Har kuni jismoniy harakat va nafas mashqlari zarur."),
  ];

  // --- TEST 3: Talabalar uchun Subyektiv Stress (Reverse scoring implemented manually) ---
  static final List<StressQuestion> test3Questions = [
    StressQuestion(
      question: "1. Menda kun davomida vazifalarni bajarish uchun yetarli energiya yo'qlik hissi bo'ladi.",
      options: [StressOption("Hech qachon", 0), StressOption("Ba'zan", 1), StressOption("Ko'pincha", 2), StressOption("Har doim", 3)],
    ),
    StressQuestion(
      question: "2. Menda vaziyatni nazorat qila olmayman deb o'ylash holatlari yuzaga keladi.",
      options: [StressOption("Hech qachon", 0), StressOption("Ba'zan", 1), StressOption("Ko'pincha", 2), StressOption("Har doim", 3)],
    ),
    StressQuestion(
      question: "3. Men osonlik bilan asabiylashaman yoki qiynalaman.",
      options: [StressOption("Hech qachon", 0), StressOption("Ba'zan", 1), StressOption("Ko'pincha", 2), StressOption("Har doim", 3)],
    ),
    StressQuestion(
      question: "4. Kun davomida ko'p narsani bir vaqtda bajarishga qiynalaman.",
      options: [StressOption("Hech qachon", 0), StressOption("Ba'zan", 1), StressOption("Ko'pincha", 2), StressOption("Har doim", 3)],
    ),
    StressQuestion(
      question: "5. Kelgusi voqealar haqida xavotir va qo'rquv yuzaga keladi.",
      options: [StressOption("Hech qachon", 0), StressOption("Ba'zan", 1), StressOption("Ko'pincha", 2), StressOption("Har doim", 3)],
    ),
    StressQuestion(
      question: "6. Men odatda vaziyatlarni optimistik qarash bilan baholayman.", // REVERSE
      options: [StressOption("Har doim", 0), StressOption("Ko'pincha", 1), StressOption("Ba'zan", 2), StressOption("Hech qachon", 3)],
    ),
    StressQuestion(
      question: "7. Menda ichki zo'riqish, charchoq yoki ruhiy bosim seziladi.",
      options: [StressOption("Hech qachon", 0), StressOption("Ba'zan", 1), StressOption("Ko'pincha", 2), StressOption("Har doim", 3)],
    ),
    StressQuestion(
      question: "8. Stress bilan kurashish uchun yetarli kuchim bor deb hisoblayman.", // REVERSE
      options: [StressOption("Har doim", 0), StressOption("Ko'pincha", 1), StressOption("Ba'zan", 2), StressOption("Hech qachon", 3)],
    ),
    StressQuestion(
      question: "9. Stressni kamaytirish uchun dam olish yoki mikro-pauza qilish odatim bor.", // REVERSE
      options: [StressOption("Har doim", 0), StressOption("Ko'pincha", 1), StressOption("Ba'zan", 2), StressOption("Hech qachon", 3)],
    ),
    StressQuestion(
      question: "10. Siz imtihonlar vaqtida uyqusiz qolasizmi?",
      options: [StressOption("Hech qachon", 0), StressOption("Ba'zan", 1), StressOption("Ko'pincha", 2), StressOption("Har doim", 3)],
    ),
    StressQuestion(
      question: "11. Vazifalarni kechiktirish (prokrastinatsiya) muammosi bormi?",
      options: [StressOption("Hech qachon", 0), StressOption("Ba'zan", 1), StressOption("Ko'pincha", 2), StressOption("Har doim", 3)],
    ),
    StressQuestion(
      question: "12. Ko'p vaqt mobil telefon va ijtimoiy tarmoqlarda o'tirasizmi?",
      options: [StressOption("Hech qachon", 0), StressOption("Ba'zan", 1), StressOption("Ko'pincha", 2), StressOption("Har doim", 3)],
    ),
    StressQuestion(
      question: "13. Oila va do'stlar bilan muomala qilishda stress his qilasizmi?",
      options: [StressOption("Hech qachon", 0), StressOption("Ba'zan", 1), StressOption("Ko'pincha", 2), StressOption("Har doim", 3)],
    ),
    StressQuestion(
      question: "14. O'qish yoki topshiriqlarda muvaffaqiyatsizlik hissi stressni oshiradimi?",
      options: [StressOption("Hech qachon", 0), StressOption("Ba'zan", 1), StressOption("Ko'pincha", 2), StressOption("Har doim", 3)],
    ),
    StressQuestion(
      question: "15. Nafas olish yoki ko'z gimnastikasi bilan stressni kamaytirishga harakat qilasizmi?", // REVERSE
      options: [StressOption("Har doim", 0), StressOption("Ko'pincha", 1), StressOption("Ba'zan", 2), StressOption("Hech qachon", 3)],
    ),
  ];

  static final List<StressTestResult> test3Results = [
    StressTestResult(minScore: 0, maxScore: 15, title: "To'liq nazoratda", description: "Stress darajasi past. Ruhiy holat barqaror. Tavsiya: NEAT harakatlarini saqlang, zinadan chiqing, uy ishlarini faol bajaring."),
    StressTestResult(minScore: 16, maxScore: 25, title: "O'rta daraja", description: "Ba'zan charchoq va asabiylik bo'lishi mumkin. Tavsiya: 5-10 daqiqa yurish, har 1.5 soatda telefondan uzoqlashish, ko'z mashqlari."),
    StressTestResult(minScore: 26, maxScore: 35, title: "Yuqori stress", description: "Charchoq va diqqat tarqalishi kuzatiladi. Tavsiya: Kun davomida 3-4 marta dam olish, meditatsiya, vazifalarni rejalashtirish."),
    StressTestResult(minScore: 36, maxScore: 60, title: "Juda yuqori stress", description: "Ruhiy va jismoniy charchoq kuchli. Tavsiya: Psixolog maslahati, yumshoq musiqa, imtihonlarni rejalashtirishda ustuvorlikni belgilash."),
  ];
}