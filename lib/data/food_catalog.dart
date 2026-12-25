import '../models/models.dart';

const List<FoodItem> kFoodCatalog = [
  FoodItem(id: 'masala_dosa', keys: ['masala dosa', 'masala dosai'], name: 'Masala Dosa', unit: 'pc', baseQty: 1, cal: 250, protein: 5.5, carbs: 38.0, fat: 8.5, fiber: 2.8),
  FoodItem(id: 'dosa', keys: ['plain dosa', 'dosas', 'dosai', 'dosa', 'roast'], name: 'Dosa', unit: 'pc', baseQty: 1, cal: 133, protein: 3.9, carbs: 22.0, fat: 3.2, fiber: 1.4),
  FoodItem(id: 'idli', keys: ['idlies', 'idlis', 'idli', 'idly'], name: 'Idli', unit: 'pc', baseQty: 1, cal: 58, protein: 2.0, carbs: 12.0, fat: 0.4, fiber: 0.9),
  FoodItem(id: 'vada', keys: ['medu vada', 'vadas', 'vadai', 'vada'], name: 'Medu Vada', unit: 'pc', baseQty: 1, cal: 135, protein: 3.4, carbs: 14.0, fat: 7.2, fiber: 1.8),
  FoodItem(id: 'pongal', keys: ['ven pongal', 'pongal'], name: 'Pongal', unit: 'bowl', baseQty: 1, cal: 250, protein: 6.5, carbs: 35.0, fat: 9.0, fiber: 2.0),
  FoodItem(id: 'upma', keys: ['uppuma', 'upma'], name: 'Upma', unit: 'bowl', baseQty: 1, cal: 210, protein: 5.0, carbs: 34.0, fat: 6.0, fiber: 2.6),
  FoodItem(id: 'poha', keys: ['poha', 'aval'], name: 'Poha', unit: 'bowl', baseQty: 1, cal: 185, protein: 3.8, carbs: 32.0, fat: 4.5, fiber: 2.4),
  FoodItem(id: 'sambar', keys: ['sambhar', 'sambar'], name: 'Sambar', unit: 'bowl', baseQty: 1, cal: 120, protein: 5.2, carbs: 18.0, fat: 2.8, fiber: 4.1),
  FoodItem(id: 'chutney', keys: ['coconut chutney', 'tomato chutney', 'chutney'], name: 'Chutney', unit: 'tbsp', baseQty: 1, cal: 48, protein: 0.8, carbs: 2.4, fat: 4.0, fiber: 0.9),
  FoodItem(id: 'paratha', keys: ['parathas', 'parotta', 'paratha'], name: 'Paratha', unit: 'pc', baseQty: 1, cal: 220, protein: 4.8, carbs: 30.0, fat: 9.0, fiber: 2.2),
  FoodItem(id: 'chapati', keys: ['chapatis', 'chappathi', 'chapati', 'rotis', 'roti', 'phulka'], name: 'Chapati / Roti', unit: 'pc', baseQty: 1, cal: 104, protein: 3.5, carbs: 18.0, fat: 2.0, fiber: 2.5),
  FoodItem(id: 'biryani', keys: ['chicken biryani', 'biryani', 'briyani'], name: 'Biryani', unit: 'plate', baseQty: 1, cal: 480, protein: 19.0, carbs: 62.0, fat: 16.5, fiber: 2.5),
  FoodItem(id: 'rice', keys: ['cooked rice', 'white rice', 'steamed rice', 'rice'], name: 'Cooked Rice', unit: 'bowl', baseQty: 1, cal: 205, protein: 4.2, carbs: 45.0, fat: 0.5, fiber: 0.6),
  FoodItem(id: 'dal', keys: ['cooked dal', 'lentils', 'lentil', 'dhal', 'dal'], name: 'Dal', unit: 'bowl', baseQty: 1, cal: 180, protein: 10.5, carbs: 26.0, fat: 3.5, fiber: 6.2),
  FoodItem(id: 'rajma', keys: ['kidney beans', 'rajma'], name: 'Rajma', unit: 'bowl', baseQty: 1, cal: 215, protein: 11.2, carbs: 33.0, fat: 4.2, fiber: 7.4),
  FoodItem(id: 'chole', keys: ['chickpeas', 'chole', 'chana'], name: 'Chole', unit: 'bowl', baseQty: 1, cal: 240, protein: 10.8, carbs: 36.0, fat: 5.5, fiber: 6.8),
  FoodItem(id: 'egg_white', keys: ['egg whites', 'egg white'], name: 'Egg White', unit: 'pc', baseQty: 1, cal: 17, protein: 3.6, carbs: 0.2, fat: 0.1, fiber: 0),
  FoodItem(id: 'omelet', keys: ['scrambled eggs', 'omelette', 'omelet'], name: 'Egg Omelette', unit: 'pc', baseQty: 1, cal: 155, protein: 11.0, carbs: 1.5, fat: 11.8, fiber: 0),
  FoodItem(id: 'egg', keys: ['boiled eggs', 'boiled egg', 'eggs', 'egg'], name: 'Boiled Egg', unit: 'pc', baseQty: 1, cal: 78, protein: 6.3, carbs: 0.6, fat: 5.3, fiber: 0),
  FoodItem(id: 'chicken', keys: ['chicken breast', 'grilled chicken', 'chicken'], name: 'Chicken Breast', unit: '100g', baseQty: 100, cal: 165, protein: 31.0, carbs: 0, fat: 3.6, fiber: 0),
  FoodItem(id: 'fish', keys: ['grilled fish', 'fish'], name: 'Fish', unit: '100g', baseQty: 100, cal: 140, protein: 22.0, carbs: 0, fat: 5.0, fiber: 0),
  FoodItem(id: 'paneer', keys: ['paneer'], name: 'Paneer', unit: '100g', baseQty: 100, cal: 265, protein: 18.0, carbs: 3.4, fat: 20.0, fiber: 0),
  FoodItem(id: 'whey', keys: ['whey protein', 'protein shake', 'protein scoop', 'whey'], name: 'Whey Protein', unit: 'scoop', baseQty: 1, cal: 120, protein: 24.0, carbs: 3.0, fat: 1.5, fiber: 0),
  FoodItem(id: 'oats', keys: ['oatmeal', 'oats'], name: 'Oats', unit: '50g', baseQty: 50, cal: 190, protein: 6.5, carbs: 33.0, fat: 3.5, fiber: 5.0),
  FoodItem(id: 'milk', keys: ['milk'], name: 'Milk', unit: '250ml', baseQty: 250, cal: 150, protein: 8.2, carbs: 12.0, fat: 7.8, fiber: 0),
  FoodItem(id: 'curd', keys: ['greek yogurt', 'yogurt', 'curd', 'dahi'], name: 'Curd / Yogurt', unit: 'bowl', baseQty: 1, cal: 98, protein: 5.2, carbs: 7.0, fat: 5.0, fiber: 0),
  FoodItem(id: 'banana', keys: ['bananas', 'banana'], name: 'Banana', unit: 'pc', baseQty: 1, cal: 105, protein: 1.3, carbs: 27.0, fat: 0.3, fiber: 3.1),
  FoodItem(id: 'apple', keys: ['apples', 'apple'], name: 'Apple', unit: 'pc', baseQty: 1, cal: 95, protein: 0.5, carbs: 25.0, fat: 0.3, fiber: 4.4),
  FoodItem(id: 'bread', keys: ['wheat bread', 'bread slices', 'bread'], name: 'Bread Slice', unit: 'slice', baseQty: 1, cal: 80, protein: 4.0, carbs: 14.0, fat: 1.0, fiber: 2.0),
  FoodItem(id: 'pb', keys: ['peanut butter', 'pb'], name: 'Peanut Butter', unit: 'tbsp', baseQty: 1, cal: 95, protein: 4.0, carbs: 3.2, fat: 8.0, fiber: 1.0),
  FoodItem(id: 'almonds', keys: ['almonds', 'almond', 'badam'], name: 'Almonds (10 pcs)', unit: 'serving', baseQty: 1, cal: 70, protein: 2.5, carbs: 2.6, fat: 6.0, fiber: 1.5),
  FoodItem(id: 'peanuts', keys: ['groundnuts', 'peanuts', 'peanut'], name: 'Peanuts (30g)', unit: '30g', baseQty: 30, cal: 170, protein: 7.7, carbs: 4.8, fat: 14.8, fiber: 2.5),
  FoodItem(id: 'coffee', keys: ['filter coffee', 'black coffee', 'coffee'], name: 'Coffee', unit: 'cup', baseQty: 1, cal: 75, protein: 2.2, carbs: 10.5, fat: 2.4, fiber: 0),
  FoodItem(id: 'tea', keys: ['milk tea', 'chai', 'tea'], name: 'Tea / Chai', unit: 'cup', baseQty: 1, cal: 70, protein: 2.0, carbs: 10.0, fat: 2.2, fiber: 0),
  FoodItem(id: 'sweet_potato', keys: ['sweet potatoes', 'sweet potato'], name: 'Sweet Potato', unit: 'pc', baseQty: 1, cal: 112, protein: 2.0, carbs: 26.0, fat: 0.1, fiber: 3.9),
];

class ParseResult {
  final List<FoodLogEntry> matched;
  final List<String> unmatched;
  const ParseResult(this.matched, this.unmatched);
}

ParseResult parseFoodNote(String raw) {
  final cleaned = raw
      .toLowerCase()
      .replaceAll(
        RegExp(r'\b(today|yesterday|i|have|has|had|ate|eat|eaten|for|breakfast|lunch|dinner|snack|my|some|of|plus|also)\b'),
        ' ',
      )
      .replaceAll(RegExp(r'\bhalf\b'), '0.5')
      .replaceAll(RegExp(r'\b(a|an)\b'), '1')
      .replaceAll(RegExp(r'\s+'), ' ')
      .trim();

  if (cleaned.isEmpty) return const ParseResult([], []);

  final chunks = cleaned
      .split(RegExp(r'[,+\n;&]|\band\b|\bwith\b'))
      .map((s) => s.trim())
      .where((s) => s.isNotEmpty)
      .toList();

  final now = DateTime.now();
  final timeStr =
      '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}';

  final matched = <FoodLogEntry>[];
  final unmatched = <String>[];
  final gRegex = RegExp(r'(\d+(?:\.\d+)?)\s*(g|gm|gms|gram|grams)\b');
  final mlRegex = RegExp(r'(\d+(?:\.\d+)?)\s*ml\b');
  final numRegex = RegExp(r'(\d+(?:\.\d+)?)');

  for (var i = 0; i < chunks.length; i++) {
    final chunk = chunks[i];
    FoodItem? bestFood;
    String bestKey = '';

    for (final food in kFoodCatalog) {
      for (final key in food.keys) {
        final rx = RegExp('\\b${key.replaceAll(' ', r'\s+')}\\b');
        if (rx.hasMatch(chunk) && key.length > bestKey.length) {
          bestFood = food;
          bestKey = key;
        }
      }
    }

    if (bestFood == null) {
      if (chunk.length >= 3) unmatched.add(chunk);
      continue;
    }

    double qty = 1.0;
    final gm = gRegex.firstMatch(chunk);
    final mlm = mlRegex.firstMatch(chunk);
    final nm = numRegex.firstMatch(chunk);

    if (gm != null && (bestFood.unit == '100g' || bestFood.unit == '50g' || bestFood.unit == '30g')) {
      qty = (double.tryParse(gm.group(1) ?? '100') ?? 100) / bestFood.baseQty;
      if (qty < 0.1) qty = 0.1;
    } else if (mlm != null && bestFood.unit == '250ml') {
      qty = (double.tryParse(mlm.group(1) ?? '250') ?? 250) / bestFood.baseQty;
      if (qty < 0.1) qty = 0.1;
    } else if (nm != null) {
      qty = double.tryParse(nm.group(1) ?? '1') ?? 1;
      if (qty < 0.25) qty = 0.25;
    }

    qty = (qty * 10).round() / 10;
    matched.add(FoodLogEntry(
      id: now.millisecondsSinceEpoch + i * 7 + matched.length,
      name: bestFood.name,
      unit: bestFood.unit,
      qty: qty,
      cal: (bestFood.cal * qty).roundToDouble(),
      protein: ((bestFood.protein * qty) * 10).round() / 10,
      carbs: ((bestFood.carbs * qty) * 10).round() / 10,
      fat: ((bestFood.fat * qty) * 10).round() / 10,
      fiber: ((bestFood.fiber * qty) * 10).round() / 10,
      time: timeStr,
    ));
  }

  return ParseResult(matched, unmatched);
}
