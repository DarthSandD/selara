/// Full recipe detail for every catalog dish, split across four files.
/// Quantities in steps are per serving and match catalog ingredients.
library;

import '../models.dart';
import 'recipes_1.dart';
import 'recipes_2.dart';
import 'recipes_3.dart';
import 'recipes_4.dart';

final Map<String, RecipeInfo> recipeInfo = {
  ...recipes1,
  ...recipes2,
  ...recipes3,
  ...recipes4,
};

RecipeInfo? recipeFor(Dish d) => recipeInfo[d.id];
