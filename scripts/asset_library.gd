class_name AssetLibrary
extends RefCounted
## Modelos gratuitos de assets_sourced/ e materiais PBR do ambientCG.
## v2 (F0, 18/12/2026): MODELS (chaves antigas, PBR) + MODELS_V2 (packs novos do
## Apêndice A do PLANO-INTEGRACAO-ASSETS-SALAS: Isberg/Asylum/Military/Ashveil,
## Cordatix, psx_bunker, Poly Haven novo, Lowbit, Vuena e nós do
## Backrooms_Vol2_1k). place() generaliza place_fit/place_prop com fit/anchor/
## colisão/nearest; as funções antigas continuam funcionando.

const MODELS := {
	"desk": "res://assets_sourced/polyhaven/metal_office_desk/metal_office_desk_1k.gltf",
	"bookshelf": "res://assets_sourced/polyhaven/wooden_bookshelf_worn/wooden_bookshelf_worn_1k.gltf",
	"cabinet": "res://assets_sourced/polyhaven/modern_wooden_cabinet/modern_wooden_cabinet_1k.gltf",
	"notepads": "res://assets_sourced/polyhaven/office_notepads/office_notepads_1k.gltf",
	"binder": "res://assets_sourced/polyhaven/binder_notebook/binder_notebook_1k.gltf",
	"books": "res://assets_sourced/polyhaven/book_encyclopedia_set_01/book_encyclopedia_set_01_1k.gltf",
	"clipboard": "res://assets_sourced/polyhaven/clipboard/clipboard_1k.gltf",
	"stationery": "res://assets_sourced/polyhaven/stationery_supplies/stationery_supplies_1k.gltf",
	"box": "res://assets_sourced/polyhaven/cardboard_box_01/cardboard_box_01_1k.gltf",
	"desk_lamp": "res://assets_sourced/polyhaven/desk_lamp_arm_01/desk_lamp_arm_01_1k.gltf",
	"wall_clock": "res://assets_sourced/polyhaven/wall_clock/wall_clock_1k.gltf",
	"radio": "res://assets_sourced/polyhaven/vintage_radio_transceiver/vintage_radio_transceiver_1k.gltf",
	"security_camera": "res://assets_sourced/polyhaven/security_camera_01/security_camera_01_1k.gltf",
	"crt": "res://assets_sourced/polyhaven/television_02/television_02_1k.gltf",
	"plant": "res://assets_sourced/polyhaven/potted_plant_01/potted_plant_01_1k.gltf",
	"armchair": "res://assets_sourced/polyhaven/armchair/armchair_1k.gltf",
	"wooden_chair": "res://assets_sourced/polyhaven/wooden_chair/wooden_chair_1k.gltf",
	"old_bed": "res://assets_sourced/polyhaven/old_bed_frame/old_bed_frame_1k.gltf",
	"barrel": "res://assets_sourced/polyhaven/barrel/barrel_1k.gltf",
	"wooden_crate": "res://assets_sourced/polyhaven/wooden_crate/wooden_crate_1k.gltf",
	"vintage_cabinet": "res://assets_sourced/polyhaven/vintage_cabinet/vintage_cabinet_1k.gltf",
	"steel_shelves": "res://assets_sourced/polyhaven/steel_shelves/steel_shelves_1k.gltf",
	"camcorder": "res://assets_sourced/mint/camcorder.glb",
	"office_safe": "res://assets_sourced/tevy/double-door-office-safe-final.glb",
	"steel_door": "res://assets_sourced/tevy/steel-security-door-final.glb",
	"interior_door_wall": "res://assets_sourced/tevy/interior-door-wall-2-m-final.glb",
	"hotel_door_wall": "res://assets_sourced/tevy/hotel-corridor-door-wall-final.glb",
	"panel_door": "res://assets_sourced/vinish/panel-door.glb",
	"vinish_steel_door": "res://assets_sourced/vinish/steel-security-door.glb",
	"fire_exit": "res://assets_sourced/vinish/fire-exit-doors.glb",
	"vault_door": "res://assets_sourced/vinish/vault-door.glb",
	# Aliases: os nomes usados pelo world_builder para os mesmos arquivos.
	"metal_office_desk": "res://assets_sourced/polyhaven/metal_office_desk/metal_office_desk_1k.gltf",
	"desk_lamp_arm_01": "res://assets_sourced/polyhaven/desk_lamp_arm_01/desk_lamp_arm_01_1k.gltf",
	"binder_notebook": "res://assets_sourced/polyhaven/binder_notebook/binder_notebook_1k.gltf",
	"wooden_bookshelf_worn": "res://assets_sourced/polyhaven/wooden_bookshelf_worn/wooden_bookshelf_worn_1k.gltf",
	"vintage_radio_transceiver": "res://assets_sourced/polyhaven/vintage_radio_transceiver/vintage_radio_transceiver_1k.gltf",
	"television_02": "res://assets_sourced/polyhaven/television_02/television_02_1k.gltf",
	"old_bed_frame": "res://assets_sourced/polyhaven/old_bed_frame/old_bed_frame_1k.gltf",
	"cardboard_box_01": "res://assets_sourced/polyhaven/cardboard_box_01/cardboard_box_01_1k.gltf",
}

const MODELS_V2 := {
	# -- asy
	"asy_pew": {"path": "res://assets_sourced/isberg_labs/psx_asylum_pack/PSX_Asylum_Pack/props/asylum/asy_pew.glb", "nearest": true},
	"asy_altar": {"path": "res://assets_sourced/isberg_labs/psx_asylum_pack/PSX_Asylum_Pack/props/asylum/asy_altar.glb", "nearest": true},
	"asy_candelabra": {"path": "res://assets_sourced/isberg_labs/psx_asylum_pack/PSX_Asylum_Pack/props/asylum/asy_candelabra.glb", "nearest": true},
	"asy_harmonium": {"path": "res://assets_sourced/isberg_labs/psx_asylum_pack/PSX_Asylum_Pack/props/asylum/asy_harmonium.glb", "nearest": true},
	"asy_ledger_stand": {"path": "res://assets_sourced/isberg_labs/psx_asylum_pack/PSX_Asylum_Pack/props/asylum/asy_ledger_stand.glb", "nearest": true},
	"asy_bed_crib": {"path": "res://assets_sourced/isberg_labs/psx_asylum_pack/PSX_Asylum_Pack/props/asylum/asy_bed_crib.glb", "nearest": true},
	"asy_bed_iron": {"path": "res://assets_sourced/isberg_labs/psx_asylum_pack/PSX_Asylum_Pack/props/asylum/asy_bed_iron.glb", "nearest": true},
	"asy_screen_folding": {"path": "res://assets_sourced/isberg_labs/psx_asylum_pack/PSX_Asylum_Pack/props/asylum/asy_screen_folding.glb", "nearest": true},
	"asy_card_index": {"path": "res://assets_sourced/isberg_labs/psx_asylum_pack/PSX_Asylum_Pack/props/asylum/asy_card_index.glb", "nearest": true},
	"asy_gown_rail": {"path": "res://assets_sourced/isberg_labs/psx_asylum_pack/PSX_Asylum_Pack/props/asylum/asy_gown_rail.glb", "nearest": true},
	"asy_trunk_patient": {"path": "res://assets_sourced/isberg_labs/psx_asylum_pack/PSX_Asylum_Pack/props/asylum/asy_trunk_patient.glb", "nearest": true},
	"asy_music_box": {"path": "res://assets_sourced/isberg_labs/psx_asylum_pack/PSX_Asylum_Pack/props/asylum/asy_music_box.glb", "nearest": true},
	"asy_rocking_horse": {"path": "res://assets_sourced/isberg_labs/psx_asylum_pack/PSX_Asylum_Pack/props/asylum/asy_rocking_horse.glb", "nearest": true},
	"asy_pram": {"path": "res://assets_sourced/isberg_labs/psx_asylum_pack/PSX_Asylum_Pack/props/asylum/asy_pram.glb", "nearest": true},
	"asy_camera_bellows": {"path": "res://assets_sourced/isberg_labs/psx_asylum_pack/PSX_Asylum_Pack/props/asylum/asy_camera_bellows.glb", "nearest": true},
	"asy_safe_iron": {"path": "res://assets_sourced/isberg_labs/psx_asylum_pack/PSX_Asylum_Pack/props/asylum/asy_safe_iron.glb", "nearest": true},
	"asy_typewriter": {"path": "res://assets_sourced/isberg_labs/psx_asylum_pack/PSX_Asylum_Pack/props/asylum/asy_typewriter.glb", "nearest": true},
	"asy_medical_cabinet_glass": {"path": "res://assets_sourced/isberg_labs/psx_asylum_pack/PSX_Asylum_Pack/props/asylum/asy_medical_cabinet_glass.glb", "nearest": true},
	"asy_mattress_floor": {"path": "res://assets_sourced/isberg_labs/psx_asylum_pack/PSX_Asylum_Pack/props/asylum/asy_mattress_floor.glb", "nearest": true},
	"asy_gas_sconce": {"path": "res://assets_sourced/isberg_labs/psx_asylum_pack/PSX_Asylum_Pack/props/asylum/asy_gas_sconce.glb", "nearest": true},
	"asy_gasolier": {"path": "res://assets_sourced/isberg_labs/psx_asylum_pack/PSX_Asylum_Pack/props/asylum/asy_gasolier.glb", "nearest": true},
	"asy_wall_observation_4m": {"path": "res://assets_sourced/isberg_labs/psx_asylum_pack/PSX_Asylum_Pack/props/asylum/asy_wall_observation_4m.glb", "nearest": true},
	"asy_apothecary_cabinet": {"path": "res://assets_sourced/isberg_labs/psx_asylum_pack/PSX_Asylum_Pack/props/asylum/asy_apothecary_cabinet.glb", "nearest": true},
	"asy_bench_ward": {"path": "res://assets_sourced/isberg_labs/psx_asylum_pack/PSX_Asylum_Pack/props/asylum/asy_bench_ward.glb", "nearest": true},
	"asy_exam_chair": {"path": "res://assets_sourced/isberg_labs/psx_asylum_pack/PSX_Asylum_Pack/props/asylum/asy_exam_chair.glb", "nearest": true},
	"asy_gurney_wood": {"path": "res://assets_sourced/isberg_labs/psx_asylum_pack/PSX_Asylum_Pack/props/asylum/asy_gurney_wood.glb", "nearest": true},
	"asy_anatomy_chart": {"path": "res://assets_sourced/isberg_labs/psx_asylum_pack/PSX_Asylum_Pack/props/asylum/asy_anatomy_chart.glb", "nearest": true},
	"asy_bedside_cabinet": {"path": "res://assets_sourced/isberg_labs/psx_asylum_pack/PSX_Asylum_Pack/props/asylum/asy_bedside_cabinet.glb", "nearest": true},
	"asy_laundry_basket": {"path": "res://assets_sourced/isberg_labs/psx_asylum_pack/PSX_Asylum_Pack/props/asylum/asy_laundry_basket.glb", "nearest": true},
	# -- mrf
	"mrf_lab_containment_tank": {"path": "res://assets_sourced/isberg_labs/psx_military_base_pack/PSX_Military_Base_Pack/props/mrf_lab/mrf_lab_containment_tank.glb", "nearest": true},
	"mrf_lab_bench_2m": {"path": "res://assets_sourced/isberg_labs/psx_military_base_pack/PSX_Military_Base_Pack/props/mrf_lab/mrf_lab_bench_2m.glb", "nearest": true},
	"mrf_lab_bench_island": {"path": "res://assets_sourced/isberg_labs/psx_military_base_pack/PSX_Military_Base_Pack/props/mrf_lab/mrf_lab_bench_island.glb", "nearest": true},
	"mrf_lab_terminal_desk": {"path": "res://assets_sourced/isberg_labs/psx_military_base_pack/PSX_Military_Base_Pack/props/mrf_lab/mrf_lab_terminal_desk.glb", "nearest": true},
	"lab_reception_desk": {"path": "res://assets_sourced/isberg_labs/psx_labs_pack/PSX_Labs_Pack/psx_labs/models/lab_furniture/lab_reception_desk.glb", "nearest": true},
	"mrf_lab_surgical_lamp": {"path": "res://assets_sourced/isberg_labs/psx_military_base_pack/PSX_Military_Base_Pack/props/mrf_lab/mrf_lab_surgical_lamp.glb", "nearest": true},
	"mrf_lab_incubator": {"path": "res://assets_sourced/isberg_labs/psx_military_base_pack/PSX_Military_Base_Pack/props/mrf_lab/mrf_lab_incubator.glb", "nearest": true},
	"mrf_lab_restraint_chair": {"path": "res://assets_sourced/isberg_labs/psx_military_base_pack/PSX_Military_Base_Pack/props/mrf_lab/mrf_lab_restraint_chair.glb", "nearest": true},
	"mrf_lab_stasis_tubes_row": {"path": "res://assets_sourced/isberg_labs/psx_military_base_pack/PSX_Military_Base_Pack/props/mrf_lab/mrf_lab_stasis_tubes_row.glb", "nearest": true},
	"mrf_lab_cryo_pod": {"path": "res://assets_sourced/isberg_labs/psx_military_base_pack/PSX_Military_Base_Pack/props/mrf_lab/mrf_lab_cryo_pod.glb", "nearest": true},
	"mrf_lab_autopsy_table": {"path": "res://assets_sourced/isberg_labs/psx_military_base_pack/PSX_Military_Base_Pack/props/mrf_lab/mrf_lab_autopsy_table.glb", "nearest": true},
	"mrf_lab_operating_table": {"path": "res://assets_sourced/isberg_labs/psx_military_base_pack/PSX_Military_Base_Pack/props/mrf_lab/mrf_lab_operating_table.glb", "nearest": true},
	"mrf_lab_morgue_cabinet": {"path": "res://assets_sourced/isberg_labs/psx_military_base_pack/PSX_Military_Base_Pack/props/mrf_lab/mrf_lab_morgue_cabinet.glb", "nearest": true},
	"mrf_lab_first_aid_cabinet": {"path": "res://assets_sourced/isberg_labs/psx_military_base_pack/PSX_Military_Base_Pack/props/mrf_lab/mrf_lab_first_aid_cabinet.glb", "nearest": true},
	"mrf_lab_geiger_counter": {"path": "res://assets_sourced/isberg_labs/psx_military_base_pack/PSX_Military_Base_Pack/props/mrf_lab/mrf_lab_geiger_counter.glb", "nearest": true},
	"mrf_lab_microscope": {"path": "res://assets_sourced/isberg_labs/psx_military_base_pack/PSX_Military_Base_Pack/props/mrf_lab/mrf_lab_microscope.glb", "nearest": true},
	"mrf_lab_lab_chair": {"path": "res://assets_sourced/isberg_labs/psx_military_base_pack/PSX_Military_Base_Pack/props/mrf_lab/mrf_lab_lab_chair.glb", "nearest": true},
	"mrf_lab_lab_cart": {"path": "res://assets_sourced/isberg_labs/psx_military_base_pack/PSX_Military_Base_Pack/props/mrf_lab/mrf_lab_lab_cart.glb", "nearest": true},
	"mrf_gp_valve_wheel": {"path": "res://assets_sourced/isberg_labs/psx_military_base_pack/PSX_Military_Base_Pack/props/mrf_gameplay/mrf_gp_valve_wheel.glb", "nearest": true},
	"mrf_gp_breaker_panel": {"path": "res://assets_sourced/isberg_labs/psx_military_base_pack/PSX_Military_Base_Pack/props/mrf_gameplay/mrf_gp_breaker_panel.glb", "nearest": true},
	"mrf_gp_fuse_box": {"path": "res://assets_sourced/isberg_labs/psx_military_base_pack/PSX_Military_Base_Pack/props/mrf_gameplay/mrf_gp_fuse_box.glb", "nearest": true},
	"mrf_gp_freight_lift": {"path": "res://assets_sourced/isberg_labs/psx_military_base_pack/PSX_Military_Base_Pack/props/mrf_gameplay/mrf_gp_freight_lift.glb", "nearest": true},
	"mrf_gp_elevator_car": {"path": "res://assets_sourced/isberg_labs/psx_military_base_pack/PSX_Military_Base_Pack/props/mrf_gameplay/mrf_gp_elevator_car.glb", "nearest": true},
	"mrf_gp_elevator_landing_4m": {"path": "res://assets_sourced/isberg_labs/psx_military_base_pack/PSX_Military_Base_Pack/props/mrf_gameplay/mrf_gp_elevator_landing_4m.glb", "nearest": true},
	"mrf_gp_keypad_door_4m": {"path": "res://assets_sourced/isberg_labs/psx_military_base_pack/PSX_Military_Base_Pack/props/mrf_gameplay/mrf_gp_keypad_door_4m.glb", "nearest": true},
	"mrf_gp_door_barricade": {"path": "res://assets_sourced/isberg_labs/psx_military_base_pack/PSX_Military_Base_Pack/props/mrf_gameplay/mrf_gp_door_barricade.glb", "nearest": true},
	"mrf_gp_secret_bookshelf_4m": {"path": "res://assets_sourced/isberg_labs/psx_military_base_pack/PSX_Military_Base_Pack/props/mrf_gameplay/mrf_gp_secret_bookshelf_4m.glb", "nearest": true},
	"mrf_gp_security_monitors": {"path": "res://assets_sourced/isberg_labs/psx_military_base_pack/PSX_Military_Base_Pack/props/mrf_gameplay/mrf_gp_security_monitors.glb", "nearest": true},
	"mrf_gp_fuse": {"path": "res://assets_sourced/isberg_labs/psx_military_base_pack/PSX_Military_Base_Pack/props/mrf_gameplay/mrf_gp_fuse.glb", "nearest": true},
	"mrf_gp_dumbwaiter": {"path": "res://assets_sourced/isberg_labs/psx_military_base_pack/PSX_Military_Base_Pack/props/mrf_gameplay/mrf_gp_dumbwaiter.glb", "nearest": true},
	"mrf_st_catwalk_4m": {"path": "res://assets_sourced/isberg_labs/psx_military_base_pack/PSX_Military_Base_Pack/props/mrf_structure/mrf_st_catwalk_4m.glb", "nearest": true},
	"mrf_st_railing_4m": {"path": "res://assets_sourced/isberg_labs/psx_military_base_pack/PSX_Military_Base_Pack/props/mrf_structure/mrf_st_railing_4m.glb", "nearest": true},
	"mrf_st_ladder_4m": {"path": "res://assets_sourced/isberg_labs/psx_military_base_pack/PSX_Military_Base_Pack/props/mrf_structure/mrf_st_ladder_4m.glb", "nearest": true},
	"mrf_mil_generator": {"path": "res://assets_sourced/isberg_labs/psx_military_base_pack/PSX_Military_Base_Pack/props/mrf_military/mrf_mil_generator.glb", "nearest": true},
	"mrf_mil_locker_row": {"path": "res://assets_sourced/isberg_labs/psx_military_base_pack/PSX_Military_Base_Pack/props/mrf_military/mrf_mil_locker_row.glb", "nearest": true},
	"mrf_mil_locker_single": {"path": "res://assets_sourced/isberg_labs/psx_military_base_pack/PSX_Military_Base_Pack/props/mrf_military/mrf_mil_locker_single.glb", "nearest": true},
	"mrf_mil_filing_cabinet": {"path": "res://assets_sourced/isberg_labs/psx_military_base_pack/PSX_Military_Base_Pack/props/mrf_military/mrf_mil_filing_cabinet.glb", "nearest": true},
	"mrf_mil_footlocker": {"path": "res://assets_sourced/isberg_labs/psx_military_base_pack/PSX_Military_Base_Pack/props/mrf_military/mrf_mil_footlocker.glb", "nearest": true},
	"mrf_mil_ammo_crate": {"path": "res://assets_sourced/isberg_labs/psx_military_base_pack/PSX_Military_Base_Pack/props/mrf_military/mrf_mil_ammo_crate.glb", "nearest": true},
	"mrf_an_swinging_lamp": {"path": "res://assets_sourced/isberg_labs/psx_military_base_pack/PSX_Military_Base_Pack/props/mrf_anomaly/mrf_an_swinging_lamp.glb", "nearest": true},
	# -- ash
	"ash_bench": {"path": "res://assets_sourced/isberg_labs/ashveil_ps2_fog_town_pack/Ashveil_PS2_Fog_Town_Pack/props/ashveil/ash_bench.glb", "nearest": true},
	"ash_hospital_bed": {"path": "res://assets_sourced/isberg_labs/ashveil_ps2_fog_town_pack/Ashveil_PS2_Fog_Town_Pack/props/ashveil/ash_hospital_bed.glb", "nearest": true},
	"ash_gurney": {"path": "res://assets_sourced/isberg_labs/ashveil_ps2_fog_town_pack/Ashveil_PS2_Fog_Town_Pack/props/ashveil/ash_gurney.glb", "nearest": true},
	"ash_lockers": {"path": "res://assets_sourced/isberg_labs/ashveil_ps2_fog_town_pack/Ashveil_PS2_Fog_Town_Pack/props/ashveil/ash_lockers.glb", "nearest": true},
	"ash_armchair": {"path": "res://assets_sourced/isberg_labs/ashveil_ps2_fog_town_pack/Ashveil_PS2_Fog_Town_Pack/props/ashveil/ash_armchair.glb", "nearest": true},
	"ash_writing_desk": {"path": "res://assets_sourced/isberg_labs/ashveil_ps2_fog_town_pack/Ashveil_PS2_Fog_Town_Pack/props/ashveil/ash_writing_desk.glb", "nearest": true},
	"ash_wheelchair": {"path": "res://assets_sourced/isberg_labs/ashveil_ps2_fog_town_pack/Ashveil_PS2_Fog_Town_Pack/props/ashveil/ash_wheelchair.glb", "nearest": true},
	"ash_grandfather_clock": {"path": "res://assets_sourced/isberg_labs/ashveil_ps2_fog_town_pack/Ashveil_PS2_Fog_Town_Pack/props/ashveil/ash_grandfather_clock.glb", "nearest": true},
	"ash_mod_wall_parlor": {"path": "res://assets_sourced/isberg_labs/ashveil_ps2_fog_town_pack/Ashveil_PS2_Fog_Town_Pack/props/ashveil/ash_mod_wall_parlor.glb", "nearest": true},
	"ash_mod_wall_parlor_door": {"path": "res://assets_sourced/isberg_labs/ashveil_ps2_fog_town_pack/Ashveil_PS2_Fog_Town_Pack/props/ashveil/ash_mod_wall_parlor_door.glb", "nearest": true},
	"ash_trash_can": {"path": "res://assets_sourced/isberg_labs/ashveil_ps2_fog_town_pack/Ashveil_PS2_Fog_Town_Pack/props/ashveil/ash_trash_can.glb", "nearest": true},
	"ash_flashlight": {"path": "res://assets_sourced/isberg_labs/ashveil_ps2_fog_town_pack/Ashveil_PS2_Fog_Town_Pack/props/ashveil/ash_flashlight.glb", "nearest": true},
	"ash_crt_tv": {"path": "res://assets_sourced/isberg_labs/ashveil_ps2_fog_town_pack/Ashveil_PS2_Fog_Town_Pack/props/ashveil/ash_crt_tv.glb", "nearest": true},
	"ash_file_cabinet": {"path": "res://assets_sourced/isberg_labs/ashveil_ps2_fog_town_pack/Ashveil_PS2_Fog_Town_Pack/props/ashveil/ash_file_cabinet.glb", "nearest": true},
	"ash_payphone": {"path": "res://assets_sourced/isberg_labs/ashveil_ps2_fog_town_pack/Ashveil_PS2_Fog_Town_Pack/props/ashveil/ash_payphone.glb", "nearest": true},
	"ash_radiator": {"path": "res://assets_sourced/isberg_labs/ashveil_ps2_fog_town_pack/Ashveil_PS2_Fog_Town_Pack/props/ashveil/ash_radiator.glb", "nearest": true},
	# -- cor
	"cor_candle": {"path": "res://assets_sourced/cordatix/_extract/candle.glb", "nearest": true},
	"cor_candle_lit": {"path": "res://assets_sourced/cordatix/_extract/candle__lit.glb", "nearest": true},
	"cor_hanging_coat": {"path": "res://assets_sourced/cordatix/_extract/hanging_coat.glb", "nearest": true},
	"cor_light_bulb": {"path": "res://assets_sourced/cordatix/_extract/light_bulb.glb", "nearest": true},
	"cor_key": {"path": "res://assets_sourced/cordatix/_extract/key.glb", "nearest": true},
	"cor_cold_steel_table": {"path": "res://assets_sourced/cordatix/_extract/cold_steel_table.glb", "nearest": true},
	"cor_fuse_cartridge": {"path": "res://assets_sourced/cordatix/_extract/fuse_cartridge.glb", "nearest": true},
	"cor_data_cassette": {"path": "res://assets_sourced/cordatix/_extract/data_cassette.glb", "nearest": true},
	"cor_cryo_dewar": {"path": "res://assets_sourced/cordatix/_extract/cryo_dewar.glb", "nearest": true},
	"cor_containment_crate": {"path": "res://assets_sourced/cordatix/_extract/containment_crate.glb", "nearest": true},
	"cor_wall_window_obs": {"path": "res://assets_sourced/cordatix/_extract/wall_window_obs.glb", "nearest": true},
	"cor_bench_run": {"path": "res://assets_sourced/cordatix/_extract/bench_run.glb", "nearest": true},
	"cor_fume_hood": {"path": "res://assets_sourced/cordatix/_extract/fume_hood.glb", "nearest": true},
	"cor_biohazard_bin": {"path": "res://assets_sourced/cordatix/_extract/biohazard_bin.glb", "nearest": true},
	"cor_chemical_drum": {"path": "res://assets_sourced/cordatix/_extract/chemical_drum.glb", "nearest": true},
	"cor_door_lab": {"path": "res://assets_sourced/cordatix/_extract/door_lab.glb", "nearest": true},
	"cor_decal_blood_handprint": {"path": "res://assets_sourced/cordatix/_extract/decal_blood_handprint.glb", "nearest": true},
	"cor_decal_crack_branch": {"path": "res://assets_sourced/cordatix/_extract/decal_crack_branch.glb", "nearest": true},
	"cor_decal_damp_rising": {"path": "res://assets_sourced/cordatix/_extract/decal_damp_rising.glb", "nearest": true},
	"cor_decal_notice_evacuation": {"path": "res://assets_sourced/cordatix/_extract/decal_notice_evacuation.glb", "nearest": true},
	"cor_decal_scratches_wall": {"path": "res://assets_sourced/cordatix/_extract/decal_scratches_wall.glb", "nearest": true},
	"cor_decal_water_stain_wall": {"path": "res://assets_sourced/cordatix/_extract/decal_water_stain_wall.glb", "nearest": true},
	"cor_decal_writing_let_me_out": {"path": "res://assets_sourced/cordatix/_extract/decal_writing_let_me_out.glb", "nearest": true},
	"cor_desk_phone": {"path": "res://assets_sourced/cordatix/liminal_psx_office_props_free/Cordatix_LiminalPSXOfficeProps_FreeSampler_v1.0/GLB/desk_phone.glb", "nearest": true},
	"cor_trash_can": {"path": "res://assets_sourced/cordatix/liminal_psx_office_props_free/Cordatix_LiminalPSXOfficeProps_FreeSampler_v1.0/GLB/trash_can.glb", "nearest": true},
	# -- pb
	"pb_pipe_run": {"path": "res://assets_sourced/psx_bunker/GLB/SM_Env_PipeRun_01.glb", "nearest": true},
	"pb_pipe_run_h": {"path": "res://assets_sourced/psx_bunker/GLB/SM_Env_PipeRunH_01.glb", "nearest": true},
	"pb_pipe_valve": {"path": "res://assets_sourced/psx_bunker/GLB/SM_Env_PipeValve_01.glb", "nearest": true},
	"pb_cable_run": {"path": "res://assets_sourced/psx_bunker/GLB/SM_Env_CableRun_01.glb", "nearest": true},
	"pb_floor_drain": {"path": "res://assets_sourced/psx_bunker/GLB/SM_Env_FloorDrain_01.glb", "nearest": true},
	"pb_wall_vent": {"path": "res://assets_sourced/psx_bunker/GLB/SM_Env_WallVent_01.glb", "nearest": true},
	"pb_fuse_box": {"path": "res://assets_sourced/psx_bunker/GLB/SM_Env_FuseBox_01.glb", "nearest": true},
	"pb_ladder_metal": {"path": "res://assets_sourced/psx_bunker/GLB/SM_Env_LadderMetal_01.glb", "nearest": true},
	"pb_door_metal": {"path": "res://assets_sourced/psx_bunker/GLB/SM_Env_DoorMetal_01.glb", "nearest": true},
	"pb_door_frame": {"path": "res://assets_sourced/psx_bunker/GLB/SM_Env_DoorFrame_01.glb", "nearest": true},
	"pb_map_board": {"path": "res://assets_sourced/psx_bunker/GLB/SM_Env_MapBoard_01.glb", "nearest": true},
	"pb_fire_extinguisher": {"path": "res://assets_sourced/psx_bunker/GLB/SM_Prop_FireExtinguisher_01.glb", "nearest": true},
	"pb_lamp_hanging": {"path": "res://assets_sourced/psx_bunker/GLB/SM_Prop_LampHanging_01.glb", "nearest": true},
	"pb_carton_box": {"path": "res://assets_sourced/psx_bunker/GLB/SM_Prop_CartonBox_01.glb", "nearest": true},
	"pb_crate_wood": {"path": "res://assets_sourced/psx_bunker/GLB/SM_Prop_CrateWood_01.glb", "nearest": true},
	"pb_pallet_wood": {"path": "res://assets_sourced/psx_bunker/GLB/SM_Prop_PalletWood_01.glb", "nearest": true},
	"pb_footlocker": {"path": "res://assets_sourced/psx_bunker/GLB/SM_Prop_Footlocker_01.glb", "nearest": true},
	"pb_dustbin": {"path": "res://assets_sourced/psx_bunker/GLB/SM_Prop_Dustbin_01.glb", "nearest": true},
	"pb_toolbox": {"path": "res://assets_sourced/psx_bunker/GLB/SM_Prop_Toolbox_01.glb", "nearest": true},
	"pb_papers": {"path": "res://assets_sourced/psx_bunker/GLB/SM_Prop_Papers_01.glb", "nearest": true},
	"pb_shelf_metal": {"path": "res://assets_sourced/psx_bunker/GLB/SM_Prop_ShelfMetal_01.glb", "nearest": true},
	"pb_file_cabinet": {"path": "res://assets_sourced/psx_bunker/GLB/SM_Prop_FileCabinet_01.glb", "nearest": true},
	"pb_cot": {"path": "res://assets_sourced/psx_bunker/GLB/SM_Prop_Cot_01.glb", "nearest": true},
	# -- classic
	"classic_laptop": {"path": "res://assets_sourced/polyhaven/classic_laptop/classic_laptop.gltf", "nearest": false},
	# -- camera
	"camera_01": {"path": "res://assets_sourced/polyhaven/Camera_01/Camera_01.gltf", "nearest": false},
	# -- vintage
	"vintage_video_camera": {"path": "res://assets_sourced/polyhaven/vintage_video_camera/vintage_video_camera.gltf", "nearest": false},
	# -- wooden
	"wooden_table_01": {"path": "res://assets_sourced/polyhaven/WoodenTable_01/WoodenTable_01.gltf", "nearest": false},
	"wooden_table_02": {"path": "res://assets_sourced/polyhaven/WoodenTable_02/WoodenTable_02.gltf", "nearest": false},
	# -- school
	"school_desk_01": {"path": "res://assets_sourced/polyhaven/SchoolDesk_01/SchoolDesk_01.gltf", "nearest": false},
	# -- rollershutter
	"rollershutter_door": {"path": "res://assets_sourced/polyhaven/rollershutter_door/rollershutter_door.gltf", "nearest": false},
	# -- cassette
	"cassette_player": {"path": "res://assets_sourced/polyhaven/cassette_player/cassette_player.gltf", "nearest": false},
	# -- vintage
	"vintage_flashlight": {"path": "res://assets_sourced/polyhaven/vintage_flashlight/vintage_flashlight.gltf", "nearest": false},
	# -- wheelchair
	"wheelchair_01": {"path": "res://assets_sourced/polyhaven/wheelchair_01/wheelchair_01.gltf", "nearest": false},
	# -- lb
	"lb_teddy_bear": {"path": "res://assets_sourced/lowbitlab/psx_90s_house_free_sample/PSX_90s_House_FREE_Sample/teddy_bear.glb", "nearest": true},
	"lb_crt_tv": {"path": "res://assets_sourced/lowbitlab/psx_90s_house_free_sample/PSX_90s_House_FREE_Sample/crt_tv.glb", "nearest": true},
	"lb_rotary_phone": {"path": "res://assets_sourced/lowbitlab/psx_90s_house_free_sample/PSX_90s_House_FREE_Sample/rotary_phone.glb", "nearest": true},
	# -- ap
	"ap_pillow_square": {"path": "res://assets_sourced/vuena/apartment_props_cc0/free-apartment-props-cc0-main/GLB/Clutter/ap_pillow_square.glb", "nearest": true},
	"ap_side_table": {"path": "res://assets_sourced/vuena/apartment_props_cc0/free-apartment-props-cc0-main/GLB/Living/ap_side_table.glb", "nearest": true},
	"ap_table_lamp": {"path": "res://assets_sourced/vuena/apartment_props_cc0/free-apartment-props-cc0-main/GLB/Living/ap_table_lamp.glb", "nearest": true},
	"ap_mug": {"path": "res://assets_sourced/vuena/apartment_props_cc0/free-apartment-props-cc0-main/GLB/Clutter/ap_mug.glb", "nearest": true},
	"ap_book_stack": {"path": "res://assets_sourced/vuena/apartment_props_cc0/free-apartment-props-cc0-main/GLB/Clutter/ap_book_stack.glb", "nearest": true},
	"ap_kettle": {"path": "res://assets_sourced/vuena/apartment_props_cc0/free-apartment-props-cc0-main/GLB/Kitchen/ap_kettle.glb", "nearest": true},
	# -- oxygen
	"oxygen_Telephone": {"path": "res://assets_sourced/oxygen3d/backrooms_vol2_1k/Backrooms_Vol2_1k.glb", "node": "Telephone", "nearest": true},
	"oxygen_VHS_Tape": {"path": "res://assets_sourced/oxygen3d/backrooms_vol2_1k/Backrooms_Vol2_1k.glb", "node": "VHS_Tape", "nearest": true},
	"oxygen_VHS_Mini_Tape": {"path": "res://assets_sourced/oxygen3d/backrooms_vol2_1k/Backrooms_Vol2_1k.glb", "node": "VHS_Mini_Tape", "nearest": true},
	"oxygen_Recorder": {"path": "res://assets_sourced/oxygen3d/backrooms_vol2_1k/Backrooms_Vol2_1k.glb", "node": "Recorder", "nearest": true},
	"oxygen_CRT_Monitor": {"path": "res://assets_sourced/oxygen3d/backrooms_vol2_1k/Backrooms_Vol2_1k.glb", "node": "CRT_Monitor", "nearest": true},
	"oxygen_ON_CRT_Monitor": {"path": "res://assets_sourced/oxygen3d/backrooms_vol2_1k/Backrooms_Vol2_1k.glb", "node": "ON_CRT_Monitor", "nearest": true},
	"oxygen_Broken_CRT_Monitor": {"path": "res://assets_sourced/oxygen3d/backrooms_vol2_1k/Backrooms_Vol2_1k.glb", "node": "Broken_CRT_Monitor", "nearest": true},
	"oxygen_Office_Table": {"path": "res://assets_sourced/oxygen3d/backrooms_vol2_1k/Backrooms_Vol2_1k.glb", "node": "Office_Table", "nearest": true},
	"oxygen_Broken_Office_Table": {"path": "res://assets_sourced/oxygen3d/backrooms_vol2_1k/Backrooms_Vol2_1k.glb", "node": "Broken_Office_Table", "nearest": true},
	"oxygen_Filing_Cabinet": {"path": "res://assets_sourced/oxygen3d/backrooms_vol2_1k/Backrooms_Vol2_1k.glb", "node": "Filing_Cabinet", "nearest": true},
	"oxygen_Office_Chair": {"path": "res://assets_sourced/oxygen3d/backrooms_vol2_1k/Backrooms_Vol2_1k.glb", "node": "Office_Chair", "nearest": true},
	"oxygen_Broken_Office_Chair_1": {"path": "res://assets_sourced/oxygen3d/backrooms_vol2_1k/Backrooms_Vol2_1k.glb", "node": "Broken_Office_Chair_1", "nearest": true},
	"oxygen_Broken_Office_Chair_2": {"path": "res://assets_sourced/oxygen3d/backrooms_vol2_1k/Backrooms_Vol2_1k.glb", "node": "Broken_Office_Chair_2", "nearest": true},
	"oxygen_Cardboard_1": {"path": "res://assets_sourced/oxygen3d/backrooms_vol2_1k/Backrooms_Vol2_1k.glb", "node": "Cardboard_1", "nearest": true},
	"oxygen_Cardboard_2": {"path": "res://assets_sourced/oxygen3d/backrooms_vol2_1k/Backrooms_Vol2_1k.glb", "node": "Cardboard_2", "nearest": true},
	"oxygen_Cardboard_3": {"path": "res://assets_sourced/oxygen3d/backrooms_vol2_1k/Backrooms_Vol2_1k.glb", "node": "Cardboard_3", "nearest": true},
	"oxygen_Cardboard_4": {"path": "res://assets_sourced/oxygen3d/backrooms_vol2_1k/Backrooms_Vol2_1k.glb", "node": "Cardboard_4", "nearest": true},
	"oxygen_Drawer_1": {"path": "res://assets_sourced/oxygen3d/backrooms_vol2_1k/Backrooms_Vol2_1k.glb", "node": "Drawer_1", "nearest": true},
	"oxygen_Drawer_2": {"path": "res://assets_sourced/oxygen3d/backrooms_vol2_1k/Backrooms_Vol2_1k.glb", "node": "Drawer_2", "nearest": true},
	"oxygen_Drawer_3": {"path": "res://assets_sourced/oxygen3d/backrooms_vol2_1k/Backrooms_Vol2_1k.glb", "node": "Drawer_3", "nearest": true},
	"oxygen_Drawer_4": {"path": "res://assets_sourced/oxygen3d/backrooms_vol2_1k/Backrooms_Vol2_1k.glb", "node": "Drawer_4", "nearest": true},
	"oxygen_Printer": {"path": "res://assets_sourced/oxygen3d/backrooms_vol2_1k/Backrooms_Vol2_1k.glb", "node": "Printer", "nearest": true},
	"oxygen_Computer_Case": {"path": "res://assets_sourced/oxygen3d/backrooms_vol2_1k/Backrooms_Vol2_1k.glb", "node": "Computer_Case", "nearest": true},
	"oxygen_Computer_Mouse": {"path": "res://assets_sourced/oxygen3d/backrooms_vol2_1k/Backrooms_Vol2_1k.glb", "node": "Computer_Mouse", "nearest": true},
	"oxygen_Keyboard": {"path": "res://assets_sourced/oxygen3d/backrooms_vol2_1k/Backrooms_Vol2_1k.glb", "node": "Keyboard", "nearest": true},
	"oxygen_Water_Cooler": {"path": "res://assets_sourced/oxygen3d/backrooms_vol2_1k/Backrooms_Vol2_1k.glb", "node": "Water_Cooler", "nearest": true},
	"oxygen_Wall_CCTV_Camera": {"path": "res://assets_sourced/oxygen3d/backrooms_vol2_1k/Backrooms_Vol2_1k.glb", "node": "Wall_CCTV_Camera", "nearest": true},
	"oxygen_Quadro_CCTV_Monitor": {"path": "res://assets_sourced/oxygen3d/backrooms_vol2_1k/Backrooms_Vol2_1k.glb", "node": "Quadro_CCTV_Monitor", "nearest": true},
	"oxygen_Single_CCTV_Monitor": {"path": "res://assets_sourced/oxygen3d/backrooms_vol2_1k/Backrooms_Vol2_1k.glb", "node": "Single_CCTV_Monitor", "nearest": true},
	"oxygen_Crumpled_Paper": {"path": "res://assets_sourced/oxygen3d/backrooms_vol2_1k/Backrooms_Vol2_1k.glb", "node": "Crumpled_Paper", "nearest": true},
	"oxygen_Stack_Of_Paper": {"path": "res://assets_sourced/oxygen3d/backrooms_vol2_1k/Backrooms_Vol2_1k.glb", "node": "Stack_Of_Paper", "nearest": true},
	"oxygen_Paper": {"path": "res://assets_sourced/oxygen3d/backrooms_vol2_1k/Backrooms_Vol2_1k.glb", "node": "Paper", "nearest": true},
	"oxygen_Trash_Can": {"path": "res://assets_sourced/oxygen3d/backrooms_vol2_1k/Backrooms_Vol2_1k.glb", "node": "Trash_Can", "nearest": true},
	"oxygen_Emergency_EXIT_Door": {"path": "res://assets_sourced/oxygen3d/backrooms_vol2_1k/Backrooms_Vol2_1k.glb", "node": "Emergency_EXIT_Door", "nearest": true},
	"oxygen_Door_Single_Handle": {"path": "res://assets_sourced/oxygen3d/backrooms_vol2_1k/Backrooms_Vol2_1k.glb", "node": "Door_Single_Handle", "nearest": true},
}

const MATS := {
	"wall": "res://assets/sourced_materials/ambientcg/PaintedPlaster017/PaintedPlaster017_2K-JPG_",
	"concrete": "res://assets/sourced_materials/ambientcg/Concrete034/Concrete034_2K-JPG_",
	"wood": "res://assets/sourced_materials/ambientcg/WoodFloor051/WoodFloor051_2K-JPG_",
	"metal": "res://assets/sourced_materials/ambientcg/MetalPlates006/MetalPlates006_2K-JPG_",
}

static var _scenes: Dictionary = {}
static var _sizes: Dictionary = {}

## ---- Política de efeitos `fx_*` dos packs (reforma 20/12/2026, pedido 8) ----
## Os GLBs trazem cones/halos de luz com alpha-scissor (alpha só 0 ou 1): na tela
## viram pirâmides brancas serrilhadas. Trocamos por material aditivo suave, com
## fade por distância à câmera. A geometria (e o AABB) não muda, então o
## posicionamento por `place()` continua idêntico. Chama de vela fica como está.
const FX_SOFT_SHADER := """
shader_type spatial;
render_mode blend_add, unshaded, cull_disabled, depth_draw_never;
uniform vec3 tint : source_color = vec3(1.0, 0.80, 0.52);
uniform float intensity = 0.16;
uniform float mode = 0.0;
uniform float near_start = 0.6;
uniform float near_end = 2.4;
void fragment() {
	float a;
	if (mode < 0.5) {
		// cone: UV.y 0 no topo (lâmpada) -> 1 na base; largura cresce com v
		float v = clamp(UV.y, 0.0, 1.0);
		float half_w = mix(0.05, 0.5, pow(v, 0.8));
		float edge = 1.0 - smoothstep(half_w * 0.30, half_w, abs(UV.x - 0.5));
		float along = pow(1.0 - v, 1.4) * smoothstep(0.0, 0.06, v);
		a = edge * along;
	} else {
		float r = length(UV - vec2(0.5)) * 2.0;
		a = pow(clamp(1.0 - r, 0.0, 1.0), 2.2);
	}
	a *= smoothstep(near_start, near_end, -VERTEX.z);
	ALBEDO = tint;
	ALPHA = a * intensity;
}
"""
static var _fx_scan: Dictionary = {}
static var _fx_cone_mat: ShaderMaterial
static var _fx_halo_mat: ShaderMaterial

const OXYGEN_PATH := "res://assets_sourced/oxygen3d/backrooms_vol2_1k/Backrooms_Vol2_1k.glb"


## Entrada unificada: MODELS_V2 tem prioridade, depois MODELS (chaves antigas).
static func key_info(key: String) -> Dictionary:
	if MODELS_V2.has(key):
		return MODELS_V2[key]
	if MODELS.has(key):
		return {"path": str(MODELS[key]), "nearest": false}
	return {}


static func v2_keys() -> Array:
	return MODELS_V2.keys()


static func has_model(key: String) -> bool:
	var info := key_info(key)
	return not info.is_empty() and ResourceLoader.exists(str(info.get("path", "")))


static func _scene_of_path(path: String) -> PackedScene:
	if _scenes.has(path):
		return _scenes[path]
	if path.is_empty() or not ResourceLoader.exists(path):
		return null
	var res: Resource = load(path)
	if res is PackedScene:
		_scenes[path] = res
		return res
	return null


static func _scene(key: String) -> PackedScene:
	var info := key_info(key)
	if info.is_empty():
		return null
	return _scene_of_path(str(info.get("path", "")))


static func _relative_transform(node: Node3D, root: Node3D) -> Transform3D:
	var t := node.transform
	var p := node.get_parent()
	while p != null and p != root:
		if p is Node3D:
			t = (p as Node3D).transform * t
		p = p.get_parent()
	return t


## Nós de `oxygen_*`: instancia a cena do Backrooms uma vez por chamada, extrai o
## nó pedido (com a transformação relativa à raiz) e libera o resto.
static func _instantiate_oxygen(path: String, node_name: String) -> Node3D:
	var sc := _scene_of_path(path)
	if sc == null:
		return null
	var root := sc.instantiate() as Node3D
	if root == null:
		return null
	var target := find_node(root, node_name)
	if target == null:
		push_warning("[ASSET] nó oxygen ausente: " + node_name)
		root.free()
		return null
	var dup := target.duplicate() as Node3D
	if dup == null:
		root.free()
		return null
	dup.transform = _relative_transform(target, root)
	dup.name = node_name
	root.free()
	return dup


static func instantiate(key: String) -> Node3D:
	var info := key_info(key)
	if info.is_empty():
		return null
	var node_name := str(info.get("node", ""))
	if node_name != "":
		return _instantiate_oxygen(str(info["path"]), node_name)
	var path := str(info.get("path", ""))
	var sc := _scene_of_path(path)
	if sc == null:
		return null
	var inst := sc.instantiate() as Node3D
	if inst != null and bool(_fx_scan.get(path, true)):
		_fx_scan[path] = _tame_fx(inst)
	return inst


static func _fx_material(kind: String) -> ShaderMaterial:
	var is_cone := kind == "cone"
	var cached: ShaderMaterial = _fx_cone_mat if is_cone else _fx_halo_mat
	if cached != null:
		return cached
	var sh := Shader.new()
	sh.code = FX_SOFT_SHADER
	var m := ShaderMaterial.new()
	m.shader = sh
	m.resource_name = "fx_soft_" + kind
	m.set_shader_parameter("mode", 0.0 if is_cone else 1.0)
	m.set_shader_parameter("intensity", 0.16 if is_cone else 0.30)
	m.set_shader_parameter("tint", Color(1.0, 0.80, 0.52))
	if is_cone:
		_fx_cone_mat = m
	else:
		_fx_halo_mat = m
	return m


## Troca cone e halo de luz alpha-scissor por material aditivo suave. Devolve
## true se a cena tem qualquer superfície `fx_*` (o resultado é cacheado por
## arquivo para não varrer de novo a cada instância).
static func _tame_fx(root: Node) -> bool:
	var found := false
	if root is MeshInstance3D:
		var mi := root as MeshInstance3D
		if mi.mesh != null:
			for i in mi.mesh.get_surface_count():
				var m := mi.get_active_material(i)
				if m == null:
					continue
				var nm := m.resource_name
				if nm.begins_with("fx_"):
					found = true
				if nm == "fx_light_cone":
					mi.set_surface_override_material(i, _fx_material("cone"))
				elif nm == "fx_glow_halo":
					mi.set_surface_override_material(i, _fx_material("halo"))
	for ch in root.get_children():
		if _tame_fx(ch):
			found = true
	return found


## Filtro Nearest nos materiais (packs PSX/PS1) sem alterar o material original.
static func apply_nearest(root: Node) -> void:
	if root is MeshInstance3D:
		var mi := root as MeshInstance3D
		if mi.mesh != null:
			for i in mi.mesh.get_surface_count():
				var m := mi.get_active_material(i)
				if m is BaseMaterial3D:
					var d := (m as BaseMaterial3D).duplicate() as BaseMaterial3D
					d.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
					mi.set_surface_override_material(i, d)
	for ch in root.get_children():
		apply_nearest(ch)


## AABB local (metros) de uma chave, com cache (a tabela não guarda tamanho).
static func measure(key: String) -> Vector3:
	if _sizes.has(key):
		return _sizes[key]
	var inst := instantiate(key)
	if inst == null:
		_sizes[key] = Vector3.ZERO
		return Vector3.ZERO
	var box := _aabb(inst)
	inst.free()
	_sizes[key] = box.size
	return box.size


## Coloca uma chave e devolve o holder (Node3D). opts:
##   fit: "height" (default) | "width" | "native"
##   size: metros (altura ou largura alvo; ignorado em native)
##   anchor: "floor" (default) | "ceiling" | "wall" | "center"
##   collide: bool — AABB automática (StaticBody3D layer 1, como place_prop)
##   label: String, nearest: bool (sobrepõe a tabela), y: float,
##   pitch/roll: radianos (aplicados depois do yaw)
static func place(parent: Node3D, key: String, pos: Vector3, yaw := 0.0, opts := {}) -> Node3D:
	var info := key_info(key)
	var inst := instantiate(key)
	if inst == null:
		push_warning("[ASSET] chave inexistente: " + key)
		return null
	if bool(opts.get("nearest", bool(info.get("nearest", false)))):
		apply_nearest(inst)
	var box := _aabb(inst)
	var size0 := box.size
	var center0 := box.get_center()
	var fit := str(opts.get("fit", "height"))
	var target := float(opts.get("size", 0.0))
	var s := 1.0
	if fit == "height" and target > 0.0 and size0.y > 0.001:
		s = target / size0.y
	elif fit == "width" and target > 0.0 and size0.x > 0.001:
		s = target / size0.x
	inst.scale = Vector3.ONE * s
	var sz := size0 * s
	var anchor := str(opts.get("anchor", "floor"))
	var offset := Vector3.ZERO
	match anchor:
		"ceiling":
			offset = Vector3(-center0.x * s, -(box.position.y + box.size.y) * s, -center0.z * s)
		"wall", "center":
			offset = -center0 * s
		_:
			offset = Vector3(-center0.x * s, -box.position.y * s, -center0.z * s)
	inst.position = offset
	var holder := Node3D.new()
	var label := str(opts.get("label", ""))
	holder.name = label if not label.is_empty() else key
	holder.add_child(inst)
	if bool(opts.get("collide", false)):
		var body := StaticBody3D.new()
		body.collision_layer = 1
		var cs := CollisionShape3D.new()
		var shape := BoxShape3D.new()
		shape.size = sz
		cs.shape = shape
		cs.position = offset + center0 * s
		body.add_child(cs)
		holder.add_child(body)
	holder.position = pos + Vector3(0.0, float(opts.get("y", 0.0)), 0.0)
	holder.rotation = Vector3(float(opts.get("pitch", 0.0)), yaw, float(opts.get("roll", 0.0)))
	parent.add_child(holder)
	return holder

static func place_prop(parent: Node3D, key: String, pos: Vector3, yaw := 0.0, scale := 1.0, collide := false, label := "") -> Node3D:
	var inst := instantiate(key)
	if inst == null:
		push_warning("[ASSET] chave inexistente: " + key)
		return null
	var holder := Node3D.new()
	holder.name = label if not label.is_empty() else key
	inst.scale = Vector3.ONE * scale
	holder.add_child(inst)
	var box := _aabb(inst)
	if box.size != Vector3.ZERO:
		var center := box.get_center()
		inst.position -= Vector3(center.x, box.position.y, center.z)
		if collide:
			var body := StaticBody3D.new()
			body.collision_layer = 1
			var cs := CollisionShape3D.new()
			var shape := BoxShape3D.new()
			shape.size = box.size
			cs.shape = shape
			cs.position = Vector3(0, box.size.y * 0.5, 0)
			body.add_child(cs)
			holder.add_child(body)
	holder.position = pos
	holder.rotation.y = yaw
	parent.add_child(holder)
	return holder


static func place_raw(parent: Node3D, key: String, pos: Vector3, yaw := 0.0, scale := 1.0, label := "") -> Node3D:
	var inst := instantiate(key)
	if inst == null:
		return null
	inst.name = label if not label.is_empty() else key
	inst.position = pos
	inst.rotation.y = yaw
	inst.scale = Vector3.ONE * scale
	parent.add_child(inst)
	return inst


static func find_node(root: Node, wanted: String) -> Node3D:
	if root == null:
		return null
	if root.name == wanted and root is Node3D:
		return root as Node3D
	for child in root.get_children():
		var found := find_node(child, wanted)
		if found != null:
			return found
	return null


static func apply_material(root: Node, mat: Material) -> void:
	if root == null:
		return
	if root is MeshInstance3D:
		(root as MeshInstance3D).material_override = mat
	for child in root.get_children():
		apply_material(child, mat)


static func aabb_of(root: Node3D) -> AABB:
	return _aabb(root)


static func model_size(key: String) -> Vector3:
	return measure(key)


static func place_fit(parent: Node3D, key: String, pos: Vector3, yaw: float, height: float, collide := false, label := "") -> Node3D:
	var size := model_size(key)
	if size.y <= 0.001:
		push_warning("[ASSET] modelo ausente ou altura zero: " + key)
		return null
	return place(parent, key, pos, yaw, {"fit": "height", "size": height, "collide": collide, "label": label})

static func _aabb(node: Node, xform := Transform3D.IDENTITY) -> AABB:
	var t := xform
	if node is Node3D:
		t = xform * (node as Node3D).transform
	var box := AABB()
	var has := false
	if node is MeshInstance3D:
		var mi := node as MeshInstance3D
		if mi.mesh != null:
			box = _transform_aabb(t, mi.mesh.get_aabb())
			has = true
	for child in node.get_children():
		var cb := _aabb(child, t)
		if cb.size == Vector3.ZERO:
			continue
		if not has:
			box = cb
			has = true
		else:
			box = box.merge(cb)
	return box if has else AABB()


static func _transform_aabb(t: Transform3D, box: AABB) -> AABB:
	var p := box.position
	var s := box.size
	var pts := [
		t * p,
		t * (p + Vector3(s.x, 0, 0)),
		t * (p + Vector3(0, s.y, 0)),
		t * (p + Vector3(0, 0, s.z)),
		t * (p + Vector3(s.x, s.y, 0)),
		t * (p + Vector3(s.x, 0, s.z)),
		t * (p + Vector3(0, s.y, s.z)),
		t * (p + s),
	]
	var out := AABB(pts[0], Vector3.ZERO)
	for v: Vector3 in pts:
		out = out.expand(v)
	return out


static func pbr_material(kind: String, tint: Color, uv_scale := 1.0, roughness := 0.9, metallic := 0.0, normal_scale := 0.8, triplanar := false) -> StandardMaterial3D:
	var prefix := str(MATS.get(kind, MATS["wall"]))
	var m := StandardMaterial3D.new()
	m.albedo_color = tint
	m.roughness = roughness
	m.metallic = metallic
	m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST_WITH_MIPMAPS_ANISOTROPIC
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	var col := prefix + "Color.jpg"
	var nrm := prefix + "NormalGL.jpg"
	var rgh := prefix + "Roughness.jpg"
	var mtl := prefix + "Metalness.jpg"
	var ao := prefix + "AmbientOcclusion.jpg"
	if ResourceLoader.exists(col):
		m.albedo_texture = load(col)
	if ResourceLoader.exists(nrm):
		m.normal_enabled = true
		m.normal_texture = load(nrm)
		m.normal_scale = normal_scale
	if ResourceLoader.exists(rgh):
		m.roughness_texture = load(rgh)
	if ResourceLoader.exists(mtl):
		m.metallic_texture = load(mtl)
	if ResourceLoader.exists(ao):
		m.ao_enabled = true
		m.ao_texture = load(ao)
	m.uv1_scale = Vector3(uv_scale, uv_scale, uv_scale)
	if triplanar:
		m.uv1_triplanar = true
		m.uv1_world_triplanar = true
		m.uv1_triplanar_sharpness = 3.0
	return m
