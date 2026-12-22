import 'dart:math';
import '../models/question.dart';

class QuestionGenerator {
  final Random _rng = Random();

  // Fisher-Yates: karıştırırken hiçbir elemanı iki kere kullanmaz
  List<int> _pickIndexes(int total, int count) {
    final ids = List.generate(total, (i) => i);
    for (int i = ids.length - 1; i > 0; i--) {
      final j = _rng.nextInt(i + 1);
      final t = ids[i]; ids[i] = ids[j]; ids[j] = t;
    }
    return ids.sublist(0, count);
  }

  // Set ile şıkları tekilleştir: doğru cevap Set'e girmez
  List<String> _buildOptions(String correct, List<String> pool) {
    final wrongs = <String>{};
    while (wrongs.length < 3) {
      final c = pool[_rng.nextInt(pool.length)];
      if (c != correct) wrongs.add(c);
    }
    return [correct, ...wrongs]..shuffle(_rng);
  }

  List<Question> generateAll() {
    return [
      ..._genVisualMemory(500),
      ..._genNumberShape(500),
      ..._genRelatedImage(500),
      ..._genVisualAnalogy(500),
      ..._genMissingPiece(500),
      ..._genShadow(500),
      ..._genMatrix(500),
      ..._genCube(500),
      ..._genMentalRotation(500),
      ..._genReadingComp(500),
    ];
  }

  // --- 1. Görsel Hafıza ---
  List<Question> _genVisualMemory(int n) {
    final shapes = ['●','■','▲','◆','★','♥'];
    final colors = ['Kırmızı','Mavi','Yeşil','Sarı','Mor','Turuncu'];
    final pool = <String>[];
    for (final s in shapes) {
      for (final c in colors) {
        pool.add('$c $s');
      }
    }

    return List.generate(n, (i) {
      final correct = pool[_rng.nextInt(pool.length)];
      final options = _buildOptions(correct, pool);
      return Question(
        id: 'vm_$i',
        type: QuestionType.visualMemory,
        text: 'Az önce gördüğün şekil hangisiydi?',
        options: options,
        correctIndex: options.indexOf(correct),
        difficulty: (i % 3) + 1,
        explanation: 'Doğru cevap: $correct',
        visualData: {'shape': correct.split(' ').last, 'color': correct.split(' ').first},
      );
    });
  }

  // --- 2. Sayı-Şekil ---
  List<Question> _genNumberShape(int n) {
    final shapes = ['●','■','▲','◆','★'];
    final pool = <String>[];
    for (final a in shapes) {
      for (final b in shapes) {
        for (final c in shapes) {
          pool.add('$a $b $c');
        }
      }
    }

    return List.generate(n, (i) {
      final assigned = List.generate(3, (_) => shapes[_rng.nextInt(shapes.length)]);
      final correct = '${assigned[2]} ${assigned[1]} ${assigned[0]}';
      final options = _buildOptions(correct, pool);
      return Question(
        id: 'ns_$i',
        type: QuestionType.numberShape,
        text: 'Sayıların yerleri değiştirildi. Yeni sıradaki şekiller nasıl olur?',
        options: options,
        correctIndex: options.indexOf(correct),
        difficulty: (i % 3) + 1,
        explanation: 'Her sayının altındaki şekli hatırla.',
        visualData: {'shapes': assigned},
      );
    });
  }

  // --- 3. İlişkili Resim ---
  List<Question> _genRelatedImage(int n) {
    final pairs = [
      {'src':'Futbol topu','tgt':'Kale','wrongs':['Pota','Saha','File']},
      {'src':'Kitap','tgt':'Okumak','wrongs':['Yazmak','Çizmek','Silmek']},
      {'src':'Arı','tgt':'Bal','wrongs':['Süt','Peynir','Yumurta']},
      {'src':'Kuş','tgt':'Yuva','wrongs':['Kafes','Ağaç','Gökyüzü']},
      {'src':'Balık','tgt':'Deniz','wrongs':['Nehir','Göl','Akvaryum']},
      {'src':'Kalem','tgt':'Yazmak','wrongs':['Silmek','Çizmek','Kesmek']},
      {'src':'Çiçek','tgt':'Bahçe','wrongs':['Vazo','Saksı','Orman']},
      {'src':'Araba','tgt':'Yol','wrongs':['Garaj','Otopark','Benzin']},
    ];

    return List.generate(n, (i) {
      final p = pairs[_rng.nextInt(pairs.length)];
      final correct = p['tgt'] as String;
      final pool = [correct, ...(p['wrongs'] as List).cast<String>()];
      final options = _buildOptions(correct, pool);
      return Question(
        id: 'ri_$i',
        type: QuestionType.relatedImage,
        text: '${p['src']} ile ${p['tgt']} arasında ilişki var. Benzer ilişkiye göre ${p['src']} ile hangisi ilişkilidir?',
        options: options,
        correctIndex: options.indexOf(correct),
        difficulty: (i % 3) + 1,
        explanation: '${p['src']} → ${p['tgt']} ilişkisini diğerine uygula.',
      );
    });
  }

  // --- 4. Görsel Analoji ---
  List<Question> _genVisualAnalogy(int n) {
    final items = [
      {'a':'Elma','b':'Meyve','c':'Havuç','correct':'Sebze','wrongs':['Yemek','Bitki','Tatlı']},
      {'a':'Kedi','b':'Memeli','c':'Kartal','correct':'Kuş','wrongs':['Hayvan','Uçan','Avcı']},
      {'a':'Kalem','b':'Yazı','c':'Fırça','correct':'Resim','wrongs':['Duvar','Boya','Kağıt']},
      {'a':'Güneş','b':'Gündüz','c':'Ay','correct':'Gece','wrongs':['Yıldız','Gökyüzü','Işık']},
      {'a':'Kitap','b':'Kütüphane','c':'Tablo','correct':'Müze','wrongs':['Ev','Duvar','Galeri']},
    ];

    return List.generate(n, (i) {
      final x = items[_rng.nextInt(items.length)];
      final correct = x['correct'] as String;
      final pool = [correct, ...(x['wrongs'] as List).cast<String>()];
      final options = _buildOptions(correct, pool);
      return Question(
        id: 'va_$i',
        type: QuestionType.visualAnalogy,
        text: '${x['a']} : ${x['b']} = ${x['c']} : ?',
        options: options,
        correctIndex: options.indexOf(correct),
        difficulty: (i % 3) + 1,
        explanation: '${x['a']} ile ${x['b']} arasındaki ilişkiyi ${x['c']} için uygula.',
      );
    });
  }

  // --- 5. Eksik Parça ---
  List<Question> _genMissingPiece(int n) {
    final shapes = ['●','■','▲','◆','★','♥'];
    return List.generate(n, (i) {
      final correct = shapes[_rng.nextInt(shapes.length)];
      final options = _buildOptions(correct, shapes);
      return Question(
        id: 'mp_$i',
        type: QuestionType.missingPiece,
        text: 'Resimdeki boşluğa hangi parça tam uyar?',
        options: options,
        correctIndex: options.indexOf(correct),
        difficulty: (i % 3) + 1,
        explanation: 'Boşluğun şekline ve boyutuna dikkat et.',
      );
    });
  }

  // --- 6. Gölge ---
  List<Question> _genShadow(int n) {
    final objs = [
      {'name':'Daire','shadow':'Daire','wrongs':['Kare','Üçgen','Dikdörtgen']},
      {'name':'Üçgen','shadow':'Üçgen','wrongs':['Daire','Kare','Yıldız']},
      {'name':'Kare','shadow':'Kare','wrongs':['Daire','Üçgen','Dikdörtgen']},
      {'name':'Yıldız','shadow':'Yıldız','wrongs':['Daire','Kare','Üçgen']},
    ];

    return List.generate(n, (i) {
      final o = objs[_rng.nextInt(objs.length)];
      final correct = o['shadow'] as String;
      final pool = [correct, ...(o['wrongs'] as List).cast<String>()];
      final options = _buildOptions(correct, pool);
      return Question(
        id: 'sh_$i',
        type: QuestionType.shadow,
        text: 'Bu şeklin gölgesi hangisine benzer?',
        options: options,
        correctIndex: options.indexOf(correct),
        difficulty: (i % 3) + 1,
        explanation: '${o['name']} şeklinin gölgesi yine ${o['shadow']} şeklindedir.',
      );
    });
  }

  // --- 7. Matris ---
  List<Question> _genMatrix(int n) {
    return List.generate(n, (i) {
      final a = _rng.nextInt(8) + 1;
      final b = _rng.nextInt(8) + 1;
      final sum = a + b;
      final pool = List.generate(30, (k) => (k + 1).toString());
      final correct = sum.toString();
      final options = _buildOptions(correct, pool);
      return Question(
        id: 'mx_$i',
        type: QuestionType.matrix,
        text: '2x2 tablo: [1, $a] / [2, $b]. Her satırın toplamı aynı. Boş kutuya ne gelmeli?',
        options: options,
        correctIndex: options.indexOf(correct),
        difficulty: (i % 3) + 1,
        explanation: '1 + $a = ${1 + a}. 2 + ? = ${1 + a} ise ? = ${a - 1}.',
      );
    });
  }
  // --- 8. Küp ---
  List<Question> _genCube(int n) {
    final faces = ['Ön','Arka','Üst','Alt','Sol','Sağ'];
    return List.generate(n, (i) {
      final visible = faces.sublist(0, 3)..shuffle(_rng);
      final hidden = faces.sublist(3)..shuffle(_rng);
      final correct = hidden.first;
      final pool = [...faces];
      final options = _buildOptions(correct, pool);
      return Question(
        id: 'cu_$i',
        type: QuestionType.cube,
        text: 'Küpün görünen yüzleri: ${visible.join(', ')}. Görünmeyen yüz hangisi olabilir?',
        options: options,
        correctIndex: options.indexOf(correct),
        difficulty: (i % 3) + 1,
        explanation: 'Küpün 6 yüzü vardır. Kalanlar ${hidden.join(', ')} olabilir.',
      );
    });
  }

  // --- 9. Zihinde Döndürme ---
  List<Question> _genMentalRotation(int n) {
    final shapes = ['●','■','▲','◆','★','♥'];
    return List.generate(n, (i) {
      final correct = shapes[_rng.nextInt(shapes.length)];
      final options = _buildOptions(correct, shapes);
      return Question(
        id: 'mr_$i',
        type: QuestionType.mentalRotation,
        text: 'Şekli zihninde 90° döndürdüğünde hangisi elde edilir?',
        options: options,
        correctIndex: options.indexOf(correct),
        difficulty: (i % 3) + 1,
        explanation: 'Döndürme şeklin yönünü değiştirir ama türünü değiştirmez.',
      );
    });
  }

  // --- 10. Okuduğunu Anlama ---
  List<Question> _genReadingComp(int n) {
    final passages = [
      {'text':'Ali bahçede top oynuyordu. Topu duvara çarptı ve kırıldı.','q':'Ali ne oynuyordu?','correct':'Top','wrongs':['Futbol','Basketbol','Tenis']},
      {'text':'Ayşe kitap okumayı çok seviyor. Her gün bir kitap bitiriyor.','q':'Ayşe ne yapmayı seviyor?','correct':'Kitap okumak','wrongs':['Resim yapmak','Şarkı söylemek','Oyun oynamak']},
      {'text':'Kedi pencerenin önünde uyuyordu. Güneş ona çok sıcak geldi.','q':'Kedi nerede uyuyordu?','correct':'Pencere önünde','wrongs':['Yatakta','Koltukta','Bahçede']},
      {'text':'Mehmet okula giderken yağmur yağmaya başladı. Şemsiyesini açtı.','q':'Mehmet ne açtı?','correct':'Şemsiye','wrongs':['Pencere','Kapı','Çanta']},
    ];

    return List.generate(n, (i) {
      final p = passages[_rng.nextInt(passages.length)];
      final correct = p['correct'] as String;
      final pool = [correct, ...(p['wrongs'] as List).cast<String>()];
      final options = _buildOptions(correct, pool);
      return Question(
        id: 'rc_$i',
        type: QuestionType.readingComp,
        text: '${p['text']} Soru: ${p['q']}',
        options: options,
        correctIndex: options.indexOf(correct),
        difficulty: (i % 3) + 1,
        explanation: 'Metni dikkatlice oku. Cevap metnin içinde gizli.',
      );
    });
  }
}