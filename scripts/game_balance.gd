extends Resource
class_name GameBalance

# ==============================================================================
# GAME BALANCE CONFIGURATION («99 Nights in the Forest»)
# All gameplay numerical parameters, calibrated tables, and prototype defaults.
# Separated from game logic for easy tweaking and balancing.
# ==============================================================================

# --- AXES & TREE CHOPPING ---
# Hits required to fell trees with each axe type (wiki confirmed values)
const AXE_HITS = {
	"old_axe": {
		"normal_tree": 13,    # Russian wiki: Старый топор валит обычное за 13 ударов
		"dry_tree": 9,        # Сухое за 9 ударов
		"giant_tree": 999     # Не рубится старым топором (показывает подсказку)
	},
	"good_axe": {
		"normal_tree": 5,     # Хороший топор валит обычное за 5 ударов
		"dry_tree": 3,
		"giant_tree": 999
	},
	"strong_axe": {
		"normal_tree": 1,     # Сильный топор валит обычное за 1 удар
		"dry_tree": 1,
		"giant_tree": 35      # Гигантское дерево за 35 ударов
	}
}

# Loot drops from trees
const TREE_DROPS = {
	"normal_tree": {
		"logs": 3,
		"sapling_chance": 0.5, # до одного саженца
		"max_saplings": 1
	},
	"dry_tree": {
		"logs": 2,
		"sapling_chance": 0.0,
		"max_saplings": 0
	},
	"giant_tree": {
		"logs": 8,
		"sapling_chance": 1.0,
		"max_saplings": 4      # до четырех саженцев
	}
}

# --- SACKS & INVENTORY CAPACITY ---
const SACK_CAPACITIES = {
	"old_sack": 5,      # Старый мешок: 5 объектов
	"good_sack": 15,    # Хороший мешок: 15 объектов
	"giant_sack": 25    # Гигантский мешок: 25 объектов
}

# --- CAMPFIRE FUEL VALUES (% towards 100% full scale at Level 1, solo) ---
# Russian wiki: ~6 брёвен или 1 уголь до уровня 2
const FUEL_VALUES = {
	"wood_log": {
		"fuel_seconds": 45.0,
		"gauge_percent_lvl1": 16.67 # 6 брёвен = 100%
	},
	"coal": {
		"fuel_seconds": 180.0,
		"gauge_percent_lvl1": 100.0 # 1 уголь = 100%
	},
	"fuel_canister": {
		"fuel_seconds": 120.0,
		"gauge_percent_lvl1": 50.0  # 2 канистры = 100%
	},
	"oil_barrel": {
		"fuel_seconds": 240.0,
		"gauge_percent_lvl1": 100.0 # 1 бочка = 100%
	}
}

# Fuel drain rate per second
const CAMPFIRE_BURN_RATE: float = 1.0 # 1.0% / s in normal conditions
const CAMPFIRE_RAIN_BURN_MULTIPLIER: float = 1.75 # Дождь ускоряет сгорание

# --- FLASHLIGHT SPECIFICATIONS ---
const FLASHLIGHT_SPECS = {
	"old_flashlight": {
		"name": "Старый фонарик",
		"range": 18.0,
		"spot_angle": 35.0,
		"energy": 2.2,
		"max_battery": 60.0,     # 60 секунд работы
		"recharge_rate": 8.0     # 8 с заряда за секунду у костра
	},
	"strong_flashlight": {
		"name": "Сильный фонарик",
		"range": 28.0,
		"spot_angle": 42.0,
		"energy": 3.6,
		"max_battery": 120.0,    # 120 секунд работы
		"recharge_rate": 14.0    # быстрая зарядка у костра
	}
}

# --- FOOD NUTRITION & COOKING ---
const FOOD_STATS = {
	"berries": {
		"name": "Ягоды",
		"hunger": 15.0,
		"health": 0.0,
		"damage": 0.0,
		"cookable": false
	},
	"carrot": {
		"name": "Морковь",
		"hunger": 25.0,
		"health": 5.0,
		"damage": 0.0,
		"cookable": false
	},
	"raw_morsel": {
		"name": "Сырой кусочек мяса",
		"hunger": 20.0,
		"health": 0.0,
		"damage": 5.0,          # Сырое мясо отнимает 5 HP
		"cookable": true,
		"cooked_id": "cooked_morsel",
		"cook_time": 6.0
	},
	"cooked_morsel": {
		"name": "Жареный кусочек мяса",
		"hunger": 40.0,
		"health": 12.0,
		"damage": 0.0,
		"cookable": false
	},
	"raw_steak": {
		"name": "Сырой стейк",
		"hunger": 35.0,
		"health": 0.0,
		"damage": 10.0,         # Сырой крупный стейк отнимает 10 HP
		"cookable": true,
		"cooked_id": "cooked_steak",
		"cook_time": 9.0
	},
	"cooked_steak": {
		"name": "Жареный стейк",
		"hunger": 85.0,
		"health": 25.0,
		"damage": 0.0,
		"cookable": false
	},
	"soup": {
		"name": "Сытный суп",
		"hunger": 100.0,
		"health": 35.0,
		"damage": 0.0,
		"cookable": false
	}
}

# --- SCRAP RECYCLING TABLE (1-4 bolts) ---
const SCRAP_VALUES = {
	"metal_sheet": {
		"name": "Лист металла",
		"bolts": 1,
		"scrap_yield": 1
	},
	"old_radio": {
		"name": "Старое радио",
		"bolts": 2,
		"scrap_yield": 3
	},
	"broken_fan": {
		"name": "Сломанный вентилятор",
		"bolts": 2,
		"scrap_yield": 3
	},
	"metal_chair": {
		"name": "Металлический стул",
		"bolts": 3,
		"scrap_yield": 5
	},
	"engine_block": {
		"name": "Блок двигателя",
		"bolts": 4,
		"scrap_yield": 8
	}
}

# --- WORKBENCH RECIPES & COSTS ---
const WORKBENCH_UPGRADES = {
	1: { "wood": 0, "scrap": 0, "cultist_stones": 0 },
	2: { "wood": 5, "scrap": 1, "cultist_stones": 0 },
	3: { "wood": 15, "scrap": 10, "cultist_stones": 0 },
	4: { "wood": 30, "scrap": 20, "cultist_stones": 2 }
}

const CRAFTING_RECIPES = {
	# Level 1
	"map": { "level": 1, "wood": 3, "scrap": 0, "cultist_stones": 0, "name": "Карта острова" },
	"old_bed": { "level": 1, "wood": 20, "scrap": 0, "cultist_stones": 0, "name": "Старая кровать" },
	"rabbit_trap": { "level": 1, "wood": 5, "scrap": 0, "cultist_stones": 0, "name": "Ловушка на кролика" },
	
	# Level 2
	"log_wall": { "level": 2, "wood": 12, "scrap": 0, "cultist_stones": 0, "name": "Бревенчатая стена" },
	"storage_shelf": { "level": 2, "wood": 0, "scrap": 2, "cultist_stones": 0, "name": "Полка для вещей" },
	"compass": { "level": 2, "wood": 0, "scrap": 3, "cultist_stones": 0, "name": "Компас" },
	"sundial": { "level": 2, "wood": 0, "scrap": 5, "cultist_stones": 0, "name": "Солнечные часы" },
	"normal_bed": { "level": 2, "wood": 0, "scrap": 5, "cultist_stones": 0, "name": "Обычная кровать" },
	"wood_shelter": { "level": 2, "wood": 0, "scrap": 5, "cultist_stones": 0, "name": "Крытый навес для дров" },
	"farm_plot": { "level": 2, "wood": 10, "scrap": 0, "cultist_stones": 0, "name": "Грядка для моркови" },

	# Level 3
	"cooking_pot": { "level": 3, "wood": 15, "scrap": 10, "cultist_stones": 0, "name": "Котёл для супа" },
	"biofuel_refiner": { "level": 3, "wood": 12, "scrap": 12, "cultist_stones": 0, "name": "Переработчик биотоплива" },
	"good_bed": { "level": 3, "wood": 10, "scrap": 10, "cultist_stones": 0, "name": "Хорошая кровать" },

	# Level 4
	"giant_bed": { "level": 4, "wood": 20, "scrap": 30, "cultist_stones": 1, "name": "Гигантская кровать" }
}

# --- THE DEER COMBAT & STATES ---
const DEER_DAMAGE: float = 34.0             # 3 удара убивают здорового игрока со 100 HP
const DEER_STARVED_DAMAGE: float = 48.0     # Голодная форма бьёт больнее
const DEER_STARVED_SPEED_MULT: float = 1.35 # Бег на 4 лапах быстрее
const DEER_STUN_DURATION: float = 1.6       # 1.6с непрерывного освещения
const DEER_SAFE_RADIUS_METERS: float = 9.8  # 35 studs ≈ 9.8м

# --- ANIMAL STATS ---
const ANIMAL_STATS = {
	"rabbit": { "hp": 15.0, "speed": 5.5, "flee_dist": 8.0, "paw_chance": 0.45 },
	"wolf": { "hp": 45.0, "speed": 6.8, "damage": 18.0, "pelt_chance": 0.5 },
	"alpha_wolf": { "hp": 85.0, "speed": 7.4, "damage": 28.0, "pelt_chance": 0.8 },
	"bear": { "hp": 160.0, "speed": 6.2, "damage": 42.0, "pelt_chance": 1.0 }
}
