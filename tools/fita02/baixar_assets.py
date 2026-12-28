#!/usr/bin/env python3
"""Baixa do Poly Haven (CC0) as texturas e os modelos da Fita 02 para assets/fita02/ph/.
A pasta fica fora do git; esta lista é o manifesto. Rodar de novo só baixa o que falta.
  python3.12 tools/fita02/baixar_assets.py [--listar]"""
import concurrent.futures as cf, json, os, sys, urllib.request
RAIZ = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
OUT = os.path.join(RAIZ, "assets/fita02/ph")
UA = {"User-Agent": "DreamMaze-Fita02/1.0"}

TEX = """
dark_brick_wall painted_worn_brick whitewashed_brick brick_wall_10 red_brick_03 mossy_brick cobblestone_floor_04 cobblestone_pavement roof_slates_02
wood_planks_dirt old_wood_floor old_wooden_floor_01 dark_wooden_planks weathered_planks wood_planks_grey raw_plank_wall plywood oriented_strand_board
decrepit_wallpaper worn_plaster_wall painted_plaster_wall white_plaster_rough_01 white_plaster_02 yellow_plaster blue_plaster_wall beige_wall_001 plastered_wall_04 worn_cracked_plaster patterned_plaster_wall
long_white_tiles square_tiles square_tiles_03 blue_floor_tiles_01 interior_tiles rounded_square_tiled_wall white_bricks marble_mosaic_tiles tiled_floor_001 floor_tiles_06 floor_tiles_08 checkered_pavement_tiles terracotta_floor_tiles worn_tile_floor
rubber_tiles running_track rubberized_track linoleum_brown old_linoleum_flooring_01 terrazzo_tiles granite_tile marble_01 marble_tiles
dirty_carpet velour_velvet wool_boucle floral_jacquard quatrefoil_jacquard_fabric gingham_check cotton_jersey denim_fabric rough_linen terry_cloth leather_red_02 fabric_pattern_05 book_pattern curly_teddy_natural
laminate_floor_02 laminate_floor_03 wood_floor wooden_floor_02 herringbone_parquet dark_paneled_wood dark_wood black_painted_planks kitchen_wood wood_table_001
asphalt_02 worn_asphalt road_damaged concrete_pavers pavement_02 concrete_pavement_02
painted_concrete painted_concrete_02 concrete_floor_02 concrete_floor_painted concrete_floor_worn_001 garage_floor concrete_wall_006 concrete_wall_008 concrete_panels concrete_block_wall patterned_concrete_wall concrete_tile_facade
corrugated_iron corrugated_iron_02 painted_metal_shutter metal_plate metal_plate_02 rusty_metal_02 rusty_painted_metal green_metal_rust blue_metal_plate metal_grate_rusty box_profile_metal_sheet
sand_01 coast_sand_01 damp_sand playground_sand bamboo_wall rock_wall_08 coral_stone_wall seaside_rock rock_boulder_dry stone_block_wall
leafy_grass sparse_grass grass_path_2 withered_grass farm_soil forest_ground_04 brown_mud_leaves_01 moss_wood gravel_floor bark_brown_02 dry_mud_field_001
ceiling_interior climbing_wall ribbed_concrete_wall slate_floor
""".split()
TEX2K = "dark_brick_wall sand_01 leafy_grass long_white_tiles rubber_tiles dirty_carpet".split()

MOD = """
rubber_duck_toy plastic_monobloc_chair_01 lifebuoy life_jacket lateral_sea_marker ocean_buoy modular_wooden_pier street_lamp_01 street_lamp_02 covered_car modular_urban_apartments_facade modular_electricity_poles
flower_gazania flower_empodium flower_heliophila flower_ursinia periwinkle_plant celandine_01 dandelion_01 grass_medium_01 grass_medium_02 grass_bermuda_01 shrub_01 shrub_02 shrub_03 shrub_04 shrub_sorrel_01 fern_02 nettle_plant weed_plant_02
calathea_orbifolia_01 anthurium_botany_01 pachira_aquatica_01 potted_plant_02 potted_plant_04 planter_box_01 planter_box_02 planter_box_03 planter_pot_clay ceramic_pot island_tree_01 island_tree_02 jacaranda_tree tree_small_02 fir_sapling tree_stump_01 dry_branches_medium_01
standing_chalkboard_01 SchoolChair_01 projector_screen filmstrip_projector_8mm chemistry_set bunsen_burner vintage_microscope
Chandelier_01 Chandelier_03 lantern_chandelier_01 fancy_picture_frame_01 fancy_picture_frame_02 hanging_picture_frame_01 hanging_picture_frame_02 standing_picture_frame_01 ornate_mirror_01 wooden_ladder ladder_sectioned_01 WetFloorSign_01
sofa_02 sofa_03 Sofa_01 Ottoman_01 ArmChair_01 modern_arm_chair_01 mid_century_lounge_chair Rockingchair_01 CoffeeTable_01 coffee_table_round_01 modern_coffee_table_01 round_wooden_table_01 dining_table dining_chair_02 WoodenChair_01 GreenChair_01
painted_wooden_chair_01 painted_wooden_chair_02 painted_wooden_table painted_wooden_bench painted_wooden_cabinet painted_wooden_nightstand painted_wooden_shelves painted_wooden_sofa painted_wooden_stool
ClassicNightstand_01 GothicBed_01 GothicCabinet_01 GothicCommode_01 vintage_day_bed throw_pillows_01 tea_set_01 mantel_clock_01 alarm_clock_01 vintage_grandfather_clock_01 vintage_telephone_wall_clock korean_public_payphone_01
BarberShopChair_01 CashRegister_01 ClassicConsole_01 gaming_console gamepad boombox portable_cassette_player Television_01 fishermans_hat Lantern_01 wooden_lantern_01 vintage_oil_lamp portable_searchlight flood_lights mounted_fluorescent_lights hanging_industrial_lamp modern_ceiling_lamp_01 caged_hanging_light industrial_wall_sconce industrial_pipe_lamp ceiling_fan
exterior_aircon_unit fire_alarm korean_fire_extinguisher_01 fire_hydrant security_camera_02 security_light metal_trash_can trashbag plastic_crate_01 plastic_crate_02 plastic_crate_03 wooden_crate_01 wooden_crate_02 hand_truck industrial_storage_cart
steel_frame_shelves_01 steel_frame_shelves_02 worn_metal_rack wooden_display_shelves_01 Shelf_01 decorative_book_set_01 drawer_cabinet vintage_suitcase
croissant hamburger_buns carrot_cake strawberry_chocolate_cake food_apple_01 bananas wooden_bowl_01 wooden_bowl_02 brass_pan_01 pot_enamel_01 electric_stove vintage_microwave vintage_electric_kettle wicker_basket_01 wicker_basket_02 all_purpose_cleaner bleach_bottle multi_cleaner_5_litre cleaner_tin_01 long_life_food russian_food_cans_01 wine_bottles_01 plastic_bottle_gallon CoffeeCart_01
football dirty_football baseball_bat garden_gnome watering_can_metal_01 seeding_tray_01 trowel_01 rusted_spade_01 garden_gloves_01 compost_bags garden_hose_wall_mounted_01 garden_sprinkler_01 cement_bag
outdoor_table_chair_set_01 wooden_picnic_table modular_street_seating bar_chair_round_01 metal_stool_01 metal_stool_02 wooden_stool_01 folding_wooden_stool
old_tyre concrete_road_barrier utility_box_01 power_box_01 modular_pipes modular_airduct_rectangular_01 modular_chainlink_fence large_iron_gate modular_fire_escape rollershutter_window_01
coast_rocks_01 coast_rocks_03 sand_rocks_small_01 boulder_01 stone_fire_pit rock_moss_set_01 lambis_shell binoculars medical_box spray_paint_bottles postcard_set_01 magnifying_glass_01 round_spectacles rubber_boots Ukulele_01 street_rat dartboard chess_set horse_statue_01 concrete_cat_statue plunger plastic_broom wooden_broom gallinera_table gallinera_chair propane_tank portable_generator
""".split()


def pega(url, dst):
    if os.path.exists(dst) and os.path.getsize(dst) > 0: return 0
    os.makedirs(os.path.dirname(dst), exist_ok=True)
    for t in range(4):
        try:
            with urllib.request.urlopen(urllib.request.Request(url, headers=UA), timeout=90) as r: b = r.read()
            open(dst + ".tmp", "wb").write(b); os.replace(dst + ".tmp", dst); return len(b)
        except Exception as e: err = e
    raise RuntimeError("%s: %s" % (url, err))


def api(i): return json.load(urllib.request.urlopen(urllib.request.Request("https://api.polyhaven.com/files/" + i, headers=UA), timeout=60))


def textura(i):
    d = api(i); n = 0
    for mapa, suf in (("Diffuse", "diff"), ("nor_gl", "nor"), ("arm", "arm")):
        if mapa in d: n += pega(d[mapa]["2k" if i in TEX2K and mapa != "arm" else "1k"]["jpg"]["url"], "%s/tex/%s_%s.jpg" % (OUT, i, suf))
    return i, n


def modelo(i):
    g = api(i)["gltf"]["1k"]["gltf"]; n = 0
    itens = [(g["url"], "%s/mod/%s/%s.gltf" % (OUT, i, i))] + [(v["url"], "%s/mod/%s/%s" % (OUT, i, k)) for k, v in g["include"].items()]
    for u, p in itens: n += pega(u, p)
    return i, n


if __name__ == "__main__":
    tot, ruins = 0, []
    with cf.ThreadPoolExecutor(12) as ex:
        fs = {ex.submit(textura, i): i for i in dict.fromkeys(TEX)}; fs.update({ex.submit(modelo, i): i for i in dict.fromkeys(MOD)})
        for k, f in enumerate(cf.as_completed(fs)):
            try: tot += f.result()[1]
            except Exception as e: ruins.append((fs[f], str(e)[:120]))
            if k % 40 == 0: print(k, "de", len(fs), "%.0f MB" % (tot / 1e6), flush=True)
    print("OK %d itens, %.0f MB novos" % (len(fs) - len(ruins), tot / 1e6)); [print("RUIM", r) for r in ruins]
