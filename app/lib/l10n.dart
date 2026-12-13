/// Bahasa Indonesia first, English wired. Dish names stay Indonesian
/// (they are proper names); ingredient names are bilingual in the catalog.
library;

class Str {
  final String lang; // id | en
  const Str(this.lang);
  String t(String key) =>
      (_strings[key]?[lang]) ?? (_strings[key]?['id']) ?? key;

  static const Map<String, Map<String, String>> _strings = {
    'tagline': {
      'id': 'Selera jalan, budget selaras.',
      'en': 'Good taste, budget in tune.'
    },
    'intro_splash_headline': {
      'id': 'Menu seminggu, budget tetap selaras.',
      'en': 'A week of meals, budget in tune.'
    },
    'intro_splash_sub': {
      'id':
          'Atur budget, Selara susun menu dan daftar belanjanya. Sekali belanja, makan seminggu.',
      'en':
          'Set your budget and Selara builds the menu and grocery list. One shop, a week of meals.'
    },
    'intro_start': {
      'id': 'Buat menu semingguku',
      'en': 'Build my week of meals'
    },
    'intro_how': {'id': 'Lihat cara kerja', 'en': 'See how it works'},
    'intro_replay': {'id': 'Lihat intro lagi', 'en': 'See the intro again'},
    'intro_step1_title': {
      'id': 'Atur budget seminggumu',
      'en': 'Set your weekly budget'
    },
    'intro_step1_body': {
      'id':
          'Tentukan budget, jumlah orang, dan toko langganan. Selara hitung biaya per porsi langsung, tanpa tebak-tebakan.',
      'en':
          'Pick your budget, household, and usual store. Selara shows the cost per serving live, no guessing.'
    },
    'intro_step2_title': {
      'id': 'Menu dan daftar belanja jadi sendiri',
      'en': 'Menu and grocery list build themselves'
    },
    'intro_step2_body': {
      'id':
          'Tujuh hari masakan rumahan plus satu daftar belanja berharga perkiraan, dikelompokkan per lorong toko. Tidak suka? Tukar sekali ketuk.',
      'en':
          'Seven days of home cooking plus one grocery list with estimated prices, grouped by aisle. Not feeling a dish? Swap it in one tap.'
    },
    'intro_step3_title': {
      'id': 'Belanja sekali, catat total aslinya',
      'en': 'Shop once, record the real total'
    },
    'intro_step3_body': {
      'id':
          'Bayar seperti biasa, lalu catat total struk atau QRIS. Selara tunjukkan selisih perkiraan vs asli, dan makin lama makin tepat.',
      'en':
          'Pay as usual, then record the receipt or QRIS total. Selara shows estimate versus actual, and gets sharper over time.'
    },
    'continue': {'id': 'Lanjut', 'en': 'Continue'},
    'back': {'id': 'Kembali', 'en': 'Back'},
    'skip': {'id': 'Lewati', 'en': 'Skip'},
    'store_q': {'id': 'Belanja di mana biasanya?', 'en': 'Where do you shop?'},
    'store_sub': {
      'id': 'Perkiraan harga mengikuti toko pilihanmu.',
      'en': 'Price estimates follow your store.'
    },
    'household_q': {
      'id': 'Siapa saja yang makan?',
      'en': 'Who are we feeding?'
    },
    'household_sub': {
      'id': 'Atur orang, porsi, dan hari masak. Semua bisa diubah nanti.',
      'en': 'Set people, portions, and cooking days. Change anytime.'
    },
    'adults': {'id': 'Dewasa', 'en': 'Adults'},
    'kids': {'id': 'Anak', 'en': 'Kids'},
    'portions': {'id': 'Porsi per masakan', 'en': 'Portions per meal'},
    'meals': {'id': 'Masak untuk', 'en': 'Cook for'},
    'cooking_days': {'id': 'Hari masak', 'en': 'Cooking days'},
    'meal_prep': {
      'id': 'Meal prep (masak sekali, ulang)',
      'en': 'Meal prep (cook once, repeat)'
    },
    'taste_q': {
      'id': 'Selera rumahmu gimana?',
      'en': 'How does your house eat?'
    },
    'taste_sub': {
      'id': 'Pilih yang cocok. Yang dihindari tidak akan muncul.',
      'en': 'Pick what fits. Avoided items never appear.'
    },
    'diet': {'id': 'Pola makan', 'en': 'Diet'},
    'vibe': {'id': 'Vibe masakan', 'en': 'Cooking vibe'},
    'avoid': {'id': 'Hindari', 'en': 'Avoid'},
    'pantry_q': {
      'id': 'Sudah ada apa di dapur?',
      'en': 'Already in your kitchen?'
    },
    'pantry_sub': {
      'id': 'Yang dipilih tidak masuk daftar belanja. Tidak beli dua kali.',
      'en': 'Selected items stay off the list. No buying twice.'
    },
    'budget_q': {'id': 'Budget makan seminggu?', 'en': 'Weekly food budget?'},
    'budget_sub': {
      'id': 'Geser sampai pas. Selara hitung langsung.',
      'en': 'Slide until it fits. Selara does the math live.'
    },
    'per_week': {'id': 'per minggu', 'en': 'per week'},
    'cost_per_serving': {'id': 'Biaya per porsi', 'en': 'Cost per serving'},
    'servings_week': {'id': 'Porsi seminggu', 'en': 'Servings this week'},
    'verdict_tight': {
      'id': 'Ketat, tapi bisa. Menu hemat yang dipilih.',
      'en': 'Tight, but doable. Frugal dishes will be picked.'
    },
    'verdict_comfortable': {
      'id': 'Pas. Menu rumahan enak masuk semua.',
      'en': 'Comfortable. Good home cooking fits.'
    },
    'verdict_generous': {
      'id': 'Longgar. Bisa menu yang lebih istimewa.',
      'en': 'Generous. Room for special dishes.'
    },
    'build_week': {'id': 'Buat menu seminggu', 'en': 'Build my week'},
    'week_ready': {'id': 'Minggu ini siap.', 'en': 'Your week is ready.'},
    'week_ready_sub': {
      'id': 'Menu, belanja, dan budget selesai. Tanpa paywall.',
      'en': 'Menu, groceries, and budget done. No paywall.'
    },
    'budget': {'id': 'Budget', 'en': 'Budget'},
    'estimate': {'id': 'Perkiraan belanja', 'en': 'Estimated groceries'},
    'leftover': {'id': 'Sisa', 'en': 'Left over'},
    'over': {'id': 'Lewat budget', 'en': 'Over budget'},
    'items': {'id': 'item belanja', 'en': 'grocery items'},
    'see_week': {'id': 'Lihat menu', 'en': 'See the menu'},
    'see_groceries': {'id': 'Lihat daftar belanja', 'en': 'See grocery list'},
    'estimate_note': {
      'id':
          'Angka ini perkiraan, bukan janji. Setelah bayar, catat total asli dan Selara tunjukkan selisihnya.',
      'en':
          'These are estimates, not promises. After paying, record the real total and Selara shows the difference.'
    },
    'tab_week': {'id': 'Minggu', 'en': 'Week'},
    'tab_groceries': {'id': 'Belanja', 'en': 'Groceries'},
    'tab_recipes': {'id': 'Resep', 'en': 'Recipes'},
    'tab_profile': {'id': 'Profil', 'en': 'Profile'},
    'reshuffle': {'id': 'Acak ulang', 'en': 'Reshuffle'},
    'edit_setup': {'id': 'Ubah setup', 'en': 'Edit setup'},
    'swap': {'id': 'Tukar', 'en': 'Swap'},
    'swap_title': {'id': 'Tukar dengan apa?', 'en': 'Swap with what?'},
    'cooked': {'id': 'Sudah masak', 'id2': '', 'en': 'Cooked'},
    'minutes': {'id': 'menit', 'en': 'min'},
    'servings': {'id': 'porsi', 'en': 'servings'},
    'ingredients': {'id': 'Bahan', 'en': 'Ingredients'},
    'in_pantry': {'id': 'sudah ada', 'en': 'at home'},
    'start_cooking': {'id': 'Mulai masak', 'en': 'Start cooking'},
    'step': {'id': 'Langkah', 'en': 'Step'},
    'next': {'id': 'Berikutnya', 'en': 'Next'},
    'done_cooking': {
      'id': 'Selesai, selamat makan',
      'en': 'Done, enjoy your meal'
    },
    'macros_note': {
      'id': 'Nutrisi perkiraan per porsi, bukan saran medis.',
      'en': 'Estimated nutrition per serving, not medical advice.'
    },
    'prep': {'id': 'Siapkan', 'en': 'Prep'},
    'cook_time': {'id': 'Masak', 'en': 'Cook'},
    'total_time': {'id': 'Total', 'en': 'Total'},
    'difficulty': {'id': 'Tingkat', 'en': 'Level'},
    'diff_1': {'id': 'Mudah', 'en': 'Easy'},
    'diff_2': {'id': 'Sedang', 'en': 'Medium'},
    'diff_3': {'id': 'Perlu sabar', 'en': 'Needs patience'},
    'equipment': {'id': 'Alat', 'en': 'Equipment'},
    'bumbu': {'id': 'Bumbu', 'en': 'Spice paste & marinade'},
    'per_serving_note': {
      'id': 'Takaran bumbu per porsi, kalikan sesuai porsi pilihanmu.',
      'en': 'Seasoning amounts are per serving; multiply by your servings.'
    },
    'how_to_cook': {'id': 'Cara masak', 'en': 'How to cook'},
    'tips': {'id': 'Tips dapur', 'en': 'Kitchen tips'},
    'subs': {'id': 'Kalau tidak ada', 'en': 'Substitutions'},
    'storage': {'id': 'Simpan & panaskan', 'en': 'Storage & reheat'},
    'nutrition': {'id': 'Nutrisi per porsi', 'en': 'Nutrition per serving'},
    'fiber': {'id': 'serat', 'en': 'fiber'},
    'est_cost': {'id': 'perkiraan biaya', 'en': 'estimated cost'},
    'timer_start': {'id': 'Mulai timer', 'en': 'Start timer'},
    'timer_pause': {'id': 'Jeda', 'en': 'Pause'},
    'timer_resume': {'id': 'Lanjut', 'en': 'Resume'},
    'timer_reset': {'id': 'Ulang', 'en': 'Reset'},
    'timer_done': {
      'id': 'Waktunya! Cek masakanmu.',
      'en': 'Time! Check your dish.'
    },
    'uses_now': {'id': 'Dipakai sekarang', 'en': 'Used in this step'},
    'prev': {'id': 'Balik', 'en': 'Back'},
    'tap_check': {
      'id': 'Ketuk bahan untuk menandai sudah siap.',
      'en': 'Tap an ingredient to mark it ready.'
    },
    'groceries_title': {'id': 'Daftar belanja', 'en': 'Grocery list'},
    'groceries_sub': {
      'id': 'Satu daftar, sekali belanja. Harga adalah perkiraan.',
      'en': 'One list, one trip. Prices are estimates.'
    },
    'checked_progress': {'id': 'sudah di keranjang', 'en': 'in the basket'},
    'checkout': {
      'id': 'Sudah bayar? Catat total asli',
      'en': 'Paid? Record the real total'
    },
    'checkout_sub': {
      'id':
          'Ketik total dari struk/QRIS, atau tempel payload QRIS. Selara tidak memindahkan uang.',
      'en':
          'Type the receipt/QRIS total, or paste a QRIS payload. Selara never moves money.'
    },
    'actual_total': {
      'id': 'Total asli yang dibayar',
      'en': 'Actual total paid'
    },
    'paste_qris': {
      'id': 'Tempel payload QRIS (opsional)',
      'en': 'Paste QRIS payload (optional)'
    },
    'save_checkout': {'id': 'Simpan & bandingkan', 'en': 'Save & compare'},
    'est_vs_actual': {'id': 'Perkiraan vs asli', 'en': 'Estimate vs actual'},
    'you_saved': {
      'id': 'Kamu bayar lebih hemat',
      'en': 'You paid less than estimated'
    },
    'you_paid_more': {
      'id': 'Kamu bayar lebih dari perkiraan',
      'en': 'You paid more than estimated'
    },
    'spot_on': {'id': 'Perkiraan tepat.', 'en': 'Estimate was spot on.'},
    'recipes_title': {'id': 'Resep rumahan', 'en': 'Home recipes'},
    'search_recipes': {'id': 'Cari masakan...', 'en': 'Search dishes...'},
    'all': {'id': 'Semua', 'en': 'All'},
    'profile_title': {'id': 'Profil', 'en': 'Profile'},
    'language': {'id': 'Bahasa', 'en': 'Language'},
    'currency': {'id': 'Mata uang', 'en': 'Currency'},
    'currency_note': {
      'id': 'Selain IDR, angka dikonversi dengan kurs indikatif.',
      'en': 'Non-IDR figures use an indicative rate.'
    },
    'theme': {'id': 'Tampilan', 'en': 'Appearance'},
    'theme_system': {'id': 'Ikut HP', 'en': 'System'},
    'theme_light': {'id': 'Terang', 'en': 'Light'},
    'theme_dark': {'id': 'Gelap', 'en': 'Dark'},
    'history': {'id': 'Riwayat belanja', 'en': 'Checkout history'},
    'history_empty': {
      'id':
          'Belum ada catatan. Selesaikan belanja pertama, lalu catat total aslinya di tab Belanja.',
      'en':
          'Nothing yet. Finish your first shop, then record the real total in Groceries.'
    },
    'redo_setup': {'id': 'Ulangi setup dari awal', 'en': 'Redo setup'},
    'empty_week': {
      'id': 'Belum ada menu. Ketuk tombol di bawah, seminggu langsung jadi.',
      'en': 'No menu yet. Tap below and the week builds itself.'
    },
    'empty_groceries': {
      'id':
          'Daftar kosong karena belum ada menu. Buat menu dulu di tab Minggu.',
      'en': 'Empty because there is no menu yet. Build one in the Week tab.'
    },
    'cookware_q': {
      'id': 'Alat masak apa yang ada?',
      'en': 'What cookware do you have?'
    },
    'cookware_sub': {
      'id': 'Menu hanya memakai alat yang kamu punya. Lewati kalau semua ada.',
      'en': 'Menus only use cookware you own. Skip if you have everything.'
    },
    'calorie_q': {'id': 'Target kalori harian?', 'en': 'Daily calorie target?'},
    'calorie_sub': {
      'id':
          'Per orang per hari dari masakan yang direncanakan. Perkiraan, bukan saran medis.',
      'en':
          'Per person per day from planned meals. An estimate, not medical advice.'
    },
    'calorie_none': {'id': 'Tidak perlu', 'en': 'No target'},
    'avg_kcal': {'id': 'Rata-rata per hari', 'en': 'Daily average'},
    'target': {'id': 'target', 'en': 'target'},
    'favorites': {'id': 'Favorit', 'en': 'Favorites'},
    'collections': {'id': 'Buku resep', 'en': 'Cookbooks'},
    'new_collection': {'id': 'Koleksi baru', 'en': 'New collection'},
    'collection_name': {'id': 'Nama koleksi', 'en': 'Collection name'},
    'add_to_collection': {'id': 'Masuk koleksi', 'en': 'Add to cookbook'},
    'import_recipe': {'id': 'Impor resep', 'en': 'Import recipe'},
    'add_recipe': {'id': 'Resep sendiri', 'en': 'My own recipe'},
    'import_url': {'id': 'Tempel link resep', 'en': 'Paste a recipe link'},
    'import_text': {
      'id': 'Atau tempel teks resep',
      'en': 'Or paste recipe text'
    },
    'import_go': {'id': 'Ambil resep', 'en': 'Fetch recipe'},
    'import_fail': {
      'id':
          'Tidak ketemu resep di situ. Coba link lain, atau tempel teksnya langsung.',
      'en':
          'No recipe found there. Try another link, or paste the text directly.'
    },
    'save_recipe': {'id': 'Simpan resep', 'en': 'Save recipe'},
    'recipe_name': {'id': 'Nama masakan', 'en': 'Dish name'},
    'ingredients_hint': {
      'id': 'Bahan, satu per baris',
      'en': 'Ingredients, one per line'
    },
    'steps_hint': {
      'id': 'Langkah, satu per baris',
      'en': 'Steps, one per line'
    },
    'minutes_label': {'id': 'Menit masak', 'en': 'Cooking minutes'},
    'fridge_check': {'id': 'Cek kulkas terpandu', 'en': 'Guided fridge check'},
    'fridge_note': {
      'id':
          'Foto kulkasmu, lalu tandai sendiri bahan yang ada. Selara belum punya deteksi AI di HP, jadi tidak pura-pura bisa menebak isi foto.',
      'en':
          'Photograph your fridge, then tick what you see. Selara has no on-device AI detection yet, so it will not pretend to guess from the photo.'
    },
    'fridge_photo': {
      'id': 'Ambil / pilih foto kulkas',
      'en': 'Take / pick a fridge photo'
    },
    'share_household': {'id': 'Bagikan ke rumah', 'en': 'Share with household'},
    'share_code': {'id': 'Salin kode menu', 'en': 'Copy plan code'},
    'share_list': {'id': 'Salin daftar belanja', 'en': 'Copy grocery list'},
    'import_code': {
      'id': 'Tempel kode dari HP lain',
      'en': 'Paste a code from another phone'
    },
    'import_code_go': {'id': 'Pakai menu ini', 'en': 'Use this plan'},
    'import_code_fail': {
      'id': 'Kode tidak dikenali. Pastikan kode SELARA1 utuh.',
      'en': 'Code not recognised. Make sure the full SELARA1 code is pasted.'
    },
    'copied': {
      'id': 'Tersalin. Tempel di chat atau HP lain.',
      'en': 'Copied. Paste it in a chat or another phone.'
    },
    'add_item': {'id': 'Tambah item', 'en': 'Add item'},
    'item_name': {'id': 'Nama item', 'en': 'Item name'},
    'already_have': {'id': 'Sudah ada', 'en': 'Already have'},
    'remove': {'id': 'Hapus', 'en': 'Remove'},
    'order_online': {
      'id': 'Belanja online di toko resmi',
      'en': 'Order from the official store'
    },
    'order_note': {
      'id':
          'Selara membuka layanan toko itu. Pesanan dan pembayaran di sana, bukan di Selara.',
      'en':
          'Selara opens that store service. Ordering and payment happen there, not in Selara.'
    },
    'order_none': {
      'id':
          'Pasar dan warung belum ada jalur online resmi. Daftar ini tetap bisa disalin.',
      'en':
          'Traditional markets and warung have no verified online route. You can still copy the list.'
    },
    'reminders': {'id': 'Pengingat', 'en': 'Reminders'},
    'reminder_shopping': {
      'id': 'Ingatkan belanja',
      'id2': '',
      'en': 'Shopping reminder'
    },
    'reminder_cooking': {'id': 'Ingatkan masak', 'en': 'Cooking reminder'},
    'reminder_note': {
      'id':
          'Pengingat tampil di dalam Selara. Notifikasi HP belum aktif di versi ini.',
      'en':
          'Reminders show inside Selara. Phone notifications are not active in this version yet.'
    },
    'photo_credits': {'id': 'Kredit foto makanan', 'en': 'Food photo credits'},
    'rating_note': {'id': 'Nilai & catatanmu', 'en': 'Your rating & note'},
    'note_hint': {
      'id': 'Catatan, misalnya kurang asin, anak suka...',
      'en': 'Note, e.g. needs salt, kids loved it...'
    },
    'done': {'id': 'Selesai', 'en': 'Done'},
    'max_time': {'id': 'Maks waktu', 'en': 'Max time'},
    'any_time': {'id': 'Semua waktu', 'en': 'Any time'},
    'breakfast': {'id': 'Sarapan', 'en': 'Breakfast'},
    'lunch': {'id': 'Makan siang', 'en': 'Lunch'},
    'dinner': {'id': 'Makan malam', 'en': 'Dinner'},
    'snack': {'id': 'Camilan', 'en': 'Snack'},
  };

  String mealName(String mealId) => t(mealId);
  String dayName(int day) => (lang == 'en'
      ? const [
          'Monday',
          'Tuesday',
          'Wednesday',
          'Thursday',
          'Friday',
          'Saturday',
          'Sunday'
        ]
      : const [
          'Senin',
          'Selasa',
          'Rabu',
          'Kamis',
          'Jumat',
          'Sabtu',
          'Minggu'
        ])[day];
  String dayShort(int day) => (lang == 'en'
      ? const ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun']
      : const ['Sen', 'Sel', 'Rab', 'Kam', 'Jum', 'Sab', 'Min'])[day];
  String aisleName(String aisle) {
    const id = {
      'produce': 'Sayur & buah',
      'protein': 'Protein',
      'dairyEgg': 'Telur & susu',
      'dryGoods': 'Bahan kering',
      'spices': 'Bumbu',
      'frozen': 'Beku',
      'other': 'Lainnya',
    };
    const en = {
      'produce': 'Produce',
      'protein': 'Protein',
      'dairyEgg': 'Dairy & eggs',
      'dryGoods': 'Dry goods',
      'spices': 'Spices',
      'frozen': 'Frozen',
      'other': 'Other',
    };
    return (lang == 'en' ? en : id)[aisle] ?? aisle;
  }
}
