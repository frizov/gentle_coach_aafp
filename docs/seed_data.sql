START TRANSACTION;

-- ============================================================================
-- 1. PHYSICAL ACTIVITY CATEGORIES (4 categories)
-- ============================================================================
SET @cat_mindful  = UNHEX(REPLACE('11111111-1111-4111-8111-111111111101', '-', ''));
SET @cat_everyday = UNHEX(REPLACE('11111111-1111-4111-8111-111111111102', '-', ''));
SET @cat_cardio   = UNHEX(REPLACE('11111111-1111-4111-8111-111111111103', '-', ''));
SET @cat_strength = UNHEX(REPLACE('11111111-1111-4111-8111-111111111104', '-', ''));

INSERT INTO `physical_activity_categories` (`id`, `name`) VALUES
  (@cat_mindful,  'Mindful & Mobility'),
  (@cat_everyday, 'Everyday Movement'),
  (@cat_cardio,   'Cardio & Flow'),
  (@cat_strength, 'Strength & Core');

-- ============================================================================
-- 2. PHYSICAL ACTIVITY SUBCATEGORIES (11 subcategories)
-- ============================================================================
SET @sub_stretch   = UNHEX(REPLACE('22222222-2222-4222-8222-222222222201', '-', ''));
SET @sub_yoga      = UNHEX(REPLACE('22222222-2222-4222-8222-222222222202', '-', ''));
SET @sub_taichi    = UNHEX(REPLACE('22222222-2222-4222-8222-222222222203', '-', ''));
SET @sub_walk_easy = UNHEX(REPLACE('22222222-2222-4222-8222-222222222204', '-', ''));
SET @sub_walk_brsk = UNHEX(REPLACE('22222222-2222-4222-8222-222222222205', '-', ''));
SET @sub_garden    = UNHEX(REPLACE('22222222-2222-4222-8222-222222222206', '-', ''));
SET @sub_cycling   = UNHEX(REPLACE('22222222-2222-4222-8222-222222222207', '-', ''));
SET @sub_swimming  = UNHEX(REPLACE('22222222-2222-4222-8222-222222222208', '-', ''));
SET @sub_jog       = UNHEX(REPLACE('22222222-2222-4222-8222-222222222209', '-', ''));
SET @sub_pilates   = UNHEX(REPLACE('22222222-2222-4222-8222-222222222210', '-', ''));
SET @sub_strength  = UNHEX(REPLACE('22222222-2222-4222-8222-222222222211', '-', ''));

INSERT INTO `physical_activity_subcategories` (`id`, `name`, `zen_grade`, `calorie_burn`, `category_id`) VALUES
  (@sub_stretch,   'Morning Stretch',       9,  150, @cat_mindful),
  (@sub_yoga,      'Restorative Yoga',      10, 180, @cat_mindful),
  (@sub_taichi,    'Breathwork & Tai Chi',  10, 160, @cat_mindful),
  (@sub_walk_easy, 'Leisurely Walk',        8,  240, @cat_everyday),
  (@sub_walk_brsk, 'Brisk Walk',            7,  360, @cat_everyday),
  (@sub_garden,    'Active Gardening',      6,  220, @cat_everyday),
  (@sub_cycling,   'Easy Cycling',          6,  420, @cat_cardio),
  (@sub_swimming,  'Swimming',              8,  480, @cat_cardio),
  (@sub_jog,       'Light Jog',             5,  540, @cat_cardio),
  (@sub_pilates,   'Pilates & Core',        7,  280, @cat_strength),
  (@sub_strength,  'Resistance Training',   5,  380, @cat_strength);

-- ============================================================================
-- 3. FOOD GROUPS (8 groups)
-- ============================================================================
SET @fg_proteins = UNHEX(REPLACE('44444444-4444-4444-8444-444444444401', '-', ''));
SET @fg_grains   = UNHEX(REPLACE('44444444-4444-4444-8444-444444444402', '-', ''));
SET @fg_veggies  = UNHEX(REPLACE('44444444-4444-4444-8444-444444444403', '-', ''));
SET @fg_fruits   = UNHEX(REPLACE('44444444-4444-4444-8444-444444444404', '-', ''));
SET @fg_dairy    = UNHEX(REPLACE('44444444-4444-4444-8444-444444444405', '-', ''));
SET @fg_fats     = UNHEX(REPLACE('44444444-4444-4444-8444-444444444406', '-', ''));
SET @fg_drinks   = UNHEX(REPLACE('44444444-4444-4444-8444-444444444407', '-', ''));
SET @fg_treats   = UNHEX(REPLACE('44444444-4444-4444-8444-444444444408', '-', ''));

INSERT INTO `food_groups` (`id`, `name`) VALUES
  (@fg_proteins, 'Proteins & Legumes'),
  (@fg_grains,   'Grains & Starches'),
  (@fg_veggies,  'Vegetables & Greens'),
  (@fg_fruits,   'Fruits & Berries'),
  (@fg_dairy,    'Dairy & Alternatives'),
  (@fg_fats,     'Nuts, Seeds & Oils'),
  (@fg_drinks,   'Drinks & Infusions'),
  (@fg_treats,   'Treats & Bakery');

-- ============================================================================
-- 4. FOODS (32 items sourced from fr.openfoodfacts.org per 100g)
-- ============================================================================
INSERT INTO `foods` (
  `id`, `name`, `health_grade`, `counting_unit_name`, `counting_unit_in_g`,
  `proteins_per_100g`, `sugars_per_100g`, `fats_per_100g`, `calories_per_100g`, `food_group_id`
) VALUES
  -- Proteins & Legumes
  (UNHEX(REPLACE('55555555-5555-4555-8555-555555555501', '-', '')), 'Free-Range Eggs',          4, 'egg',     60,  13,  0, 10, 141, @fg_proteins),
  (UNHEX(REPLACE('55555555-5555-4555-8555-555555555502', '-', '')), 'Chicken Breast Fillet',    5, 'fillet',  150, 23,  0,  3, 119, @fg_proteins),
  (UNHEX(REPLACE('55555555-5555-4555-8555-555555555503', '-', '')), 'Atlantic Salmon Fillet',   4, 'fillet',  140, 20,  0, 15, 216, @fg_proteins),
  (UNHEX(REPLACE('55555555-5555-4555-8555-555555555504', '-', '')), 'Green Puy Lentils (Dry)',  5, 'portion', 80,  25,  1,  1, 331, @fg_proteins),
  (UNHEX(REPLACE('55555555-5555-4555-8555-555555555505', '-', '')), 'Firm Organic Tofu',        5, 'block',   125, 13,  1,  7, 126, @fg_proteins),

  -- Grains & Starches
  (UNHEX(REPLACE('55555555-5555-4555-8555-555555555506', '-', '')), 'Whole Rolled Oats',        5, 'bowl',    50,  11,  2,  7, 362, @fg_grains),
  (UNHEX(REPLACE('55555555-5555-4555-8555-555555555507', '-', '')), 'Cooked Basmati Rice',      4, 'bowl',    150,  3,  0,  0, 130, @fg_grains),
  (UNHEX(REPLACE('55555555-5555-4555-8555-555555555508', '-', '')), 'Wholemeal Bread (T150)',   4, 'slice',   40,   9,  2,  1, 250, @fg_grains),
  (UNHEX(REPLACE('55555555-5555-4555-8555-555555555509', '-', '')), 'Cooked Quinoa',            5, 'bowl',    150,  4,  1,  2, 120, @fg_grains),
  (UNHEX(REPLACE('55555555-5555-4555-8555-555555555510', '-', '')), 'Roasted Sweet Potato',     5, 'piece',   180,  2,  6,  0,  90, @fg_grains),

  -- Vegetables & Greens
  (UNHEX(REPLACE('55555555-5555-4555-8555-555555555511', '-', '')), 'Fresh Baby Spinach',       5, 'handful', 50,   3,  0,  1,  21, @fg_veggies),
  (UNHEX(REPLACE('55555555-5555-4555-8555-555555555512', '-', '')), 'Steamed Broccoli',         5, 'cup',     120,  3,  2,  0,  36, @fg_veggies),
  (UNHEX(REPLACE('55555555-5555-4555-8555-555555555513', '-', '')), 'Hass Avocado',             4, 'half',    85,   2,  0, 20, 205, @fg_veggies),
  (UNHEX(REPLACE('55555555-5555-4555-8555-555555555514', '-', '')), 'Vine Tomatoes',            5, 'tomato',  120,  1,  3,  0,  19, @fg_veggies),

  -- Fruits & Berries
  (UNHEX(REPLACE('55555555-5555-4555-8555-555555555515', '-', '')), 'Ripe Banana',              5, 'banana',  120,  1, 12,  0,  89, @fg_fruits),
  (UNHEX(REPLACE('55555555-5555-4555-8555-555555555516', '-', '')), 'Crisp Apple',              5, 'apple',   150,  0, 10,  1,  55, @fg_fruits),
  (UNHEX(REPLACE('55555555-5555-4555-8555-555555555517', '-', '')), 'Fresh Blueberries',        5, 'handful', 75,   1, 10,  0,  57, @fg_fruits),
  (UNHEX(REPLACE('55555555-5555-4555-8555-555555555518', '-', '')), 'Sweet Orange',             5, 'orange',  160,  1,  9,  0,  47, @fg_fruits),

  -- Dairy & Alternatives
  (UNHEX(REPLACE('55555555-5555-4555-8555-555555555519', '-', '')), 'Plain Skyr 0%',            5, 'pot',     100,  9,  4,  1,  56, @fg_dairy),
  (UNHEX(REPLACE('55555555-5555-4555-8555-555555555520', '-', '')), 'Greek Style Yogurt',       4, 'pot',     125,  6,  4,  9, 118, @fg_dairy),
  (UNHEX(REPLACE('55555555-5555-4555-8555-555555555521', '-', '')), 'Greek Feta Cheese',        3, 'portion', 40,  14,  1, 21, 264, @fg_dairy),
  (UNHEX(REPLACE('55555555-5555-4555-8555-555555555522', '-', '')), 'Unsweetened Oat Drink',    4, 'glass',   200,  1,  4,  2,  46, @fg_dairy),

  -- Nuts, Seeds & Oils
  (UNHEX(REPLACE('55555555-5555-4555-8555-555555555523', '-', '')), 'Extra Virgin Olive Oil',   4, 'tbsp',    14,   0,  0, 92, 824, @fg_fats),
  (UNHEX(REPLACE('55555555-5555-4555-8555-555555555524', '-', '')), 'Raw Whole Almonds',        4, 'handful', 30,  21,  4, 54, 607, @fg_fats),
  (UNHEX(REPLACE('55555555-5555-4555-8555-555555555525', '-', '')), 'Walnut Halves',            4, 'handful', 30,  15,  3, 65, 654, @fg_fats),
  (UNHEX(REPLACE('55555555-5555-4555-8555-555555555526', '-', '')), 'Organic Chia Seeds',       5, 'tbsp',    15,  17,  0, 31, 486, @fg_fats),

  -- Drinks & Infusions
  (UNHEX(REPLACE('55555555-5555-4555-8555-555555555527', '-', '')), 'Brewed Green Tea',         5, 'mug',     250,  0,  0,  0,   1, @fg_drinks),
  (UNHEX(REPLACE('55555555-5555-4555-8555-555555555528', '-', '')), 'Black Espresso',           4, 'cup',     60,   0,  0,  0,   2, @fg_drinks),
  (UNHEX(REPLACE('55555555-5555-4555-8555-555555555529', '-', '')), '100% Pure Orange Juice',   3, 'glass',   200,  1,  9,  0,  45, @fg_drinks),

  -- Treats & Bakery
  (UNHEX(REPLACE('55555555-5555-4555-8555-555555555530', '-', '')), 'Dark Chocolate 70%',       3, 'square',  10,   8, 29, 44, 573, @fg_treats),
  (UNHEX(REPLACE('55555555-5555-4555-8555-555555555531', '-', '')), 'Pure Butter Croissant',    2, 'piece',   60,   8,  7, 22, 397, @fg_treats),
  (UNHEX(REPLACE('55555555-5555-4555-8555-555555555532', '-', '')), 'Lavender Blossom Honey',   2, 'tsp',     10,   0, 82,  0, 304, @fg_treats);

COMMIT;