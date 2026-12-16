# Traditional Preservation (Salt & Lime) — Build 42 prototype (v0.1.44)

**Status: experimental.** Back up your save before enabling.

Make your own salt from the land, with no power: dig saline soil at a salt lick or draw brine from its springs, and boil the brine down to Evaporated Salt. It counts as salt in every recipe that takes salt, refills the vanilla shaker for the ones that want the shaker itself, and packs into bags and boxes. With the optional LTP Bridge it also fills Long Term Preservation Extended's jars and sacks.

| Road | From | Station | Salt |
|---|---|---|---|
| Saline soil | A sack dug at a lick's soil tile, leached in water | Leaching Vat (outdoors), then a fire, stove or oven | 5 a sack, as weak or as strong a brine as you leach it |
| Spring brine | A bucket filled at a lick's brine spring | A fire, stove or oven | 1 a bucket (more if poured through the vat's soil) |

Either brine also boils in a **salt pan** on TP Core's Stone Hearth: 30 L at a time, topped up as it boils, for the same salt from less wood.

## Install

Copy this folder to `~/Zomboid/mods/TraditionalPreservationSalt`. The game does not follow a symlinked mod folder reliably, so use a real copy. If you use Long Term Preservation Extended, copy `TraditionalPreservationSaltLTP` there too.

Traditional Preservation (Salt & Lime) requires **TP Core** (`TraditionalPreservationCore`), the series' shared mod. **Traditional Preservation (Salt & Lime) - LTP Bridge** is optional and requires both.

## How it works

1. **Find a salt lick**: 3 to 7 tiles on natural ground, part dark mineral soil flecked with white, part **brine springs** (shallow blue-grey pools in a rim of salt). A lick of 3 or 4 tiles has 1 soil tile, one of 5 to 7 has 2; every tile touches one of its own kind. There are 15 in the world, one per region, in woodland, most of them near water. Every town has one within about 1,500 tiles.
2. **Dig Saline Soil** (right-click a soil tile): needs a shovel and an empty sack. Takes 3 in-game minutes and gives a 5 kg Sack of Saline Soil. Hovering the option shows how many diggings the spot has left. Each tile holds 5 diggings and regrows one a week by default, even while you are away. A tile with nothing left turns paler and loses most of its white flecks until it regrows.
   **Or fill at a spring** (right-click a spring tile, **Fill with Spring Brine**, about 1 in-game minute, no tools): fills the container in your hand, else a metal bucket, else any empty container, or one already holding spring brine. Spring brine is weak: a full 10 L bucket is 1 L of Brine and 9 L of tainted water, and boils to 1 Evaporated Salt. A spring holds 30 L (three buckets) and fills back 10 L a day by default, even while you are away; drawn dry, it shows mud until it refills. The soil is the cheap salt and runs out; the springs never do, but every salt from them costs a whole boil.
3. **Build a Leaching Vat** (Carpentry 3): 6 planks, 12 nails, a cloth filter, a hammer and a saw (both kept). Outdoors only, not under a roof: leaching is wet, muddy work. A wooden tub stands under its spout to catch the brine.
4. **Add Saline Soil** (right-click the vat): tips a sack onto the bed, on top, and gives the empty sack back. The bed holds 3 sacks, each 5 salt. Spent soil is thrown out when new soil goes on; no soil goes on while liquid is still soaking through.
5. **Pour onto the Soil**: any container holding water (clean or tainted) or brine and nothing else, part of a bucket or all of it, up to 30 L on the bed. It soaks through at 5 L an hour into the tub (a full 10 L in 2 in-game hours), even while you are away. Each litre picks up salt from every layer it runs through, by its strength: weak liquid 0.5 of a litre of Brine a layer, brine (5 to 7 in 10) 0.3, strong (8 or 9) 0.2, never past saturation. Salt it doesn't take stays in the soil for the next pour, so a sack always gives up its 5 salt in the end. One sack and 10 L of water give 5 L of Brine in 10 L; 2 sacks give 8; 3 sacks give saturated brine (10) and keep 5 salt for the next 10 L. Brine poured back over fresh soil comes out stronger: water 0 → 5 → 8 → 10 a sack at a time, spring brine 1 → 6 → 9 → 10. With the tub full (30 L, one salt pan) the bed waits. **Frozen, it waits too:** at -2 C and below where the vat stands (TP Core's places and frost record; a lit fire or banked embers within 2 tiles keep it from freezing while the fuel lasts; a basement never freezes), the bed and the drip stop and go on once thawed. The vat's record keeps its frost record (`frost`) in `tpsVat`.
   **Draw Off Brine**: fills any empty container, or one of brine, from the tub with what has dripped so far, at the tub's strength. Everything that drips mixes in the one tub: draw a strong batch off before pouring on weaker liquid. The Leaching Vat window (right-click) shows the place and three bars: Soil (the salt left in it), Soaking (litres and when they'll be through) and Tub (litres, Brine and the salt it boils to). Its Draw Off Brine button fills the fullest container you carry; right-click the Tub to choose the container. The vat shows dry, wet or spent soil and the tub empty, part-full or full.
6. **Boil the brine**: put the bucket of brine into a fire, stove or oven (drag it, or the loot window). Once that heat is on it becomes a Bucket of Boiling Brine and boils: at once if it already is, else within a game minute of lighting it (while you are within 8 tiles). In a cold stove it stays a bucket of brine; left in a heat that goes out, it waits as boiling brine. Any amount with a litre of Brine or more boils; taken off the heat unboiled it is the same bucket of brine again and the boil starts over. A bucket's tooltip shows its strength (Weak, Brine, Strong, Saturated) and the salt it boils to. Scraping gives 1 Evaporated Salt per litre of Brine (1 from a spring, up to 10 from a bucket of the vat's brine). It turns into a Bucket of Salt Crust in about 4 in-game hours on a fire and about 2 in an oven turned all the way up, and burns fuel as normal.
7. **Scrape Salt Crust**: needs a knife or meat cleaver (kept) and gives 1 Evaporated Salt per litre of Brine, the bucket that went in (plain or forged) and 10 Cooking XP. Building the vat gives 15 Carpentry XP, and refilling a shaker with Evaporated Salt 3 Cooking XP (refilling from a bag gives none).

**Soap, step 1: Potash Liquor from wood ash** (soap's chain, NewChains_Design section 4; the rest of the chain follows). The Leaching Vat takes **Wood Ash** (TP Core's, from a Stone Hearth's firebox) as well as soil, one kind at a time: **Add Wood Ash** lays 4 Wood Ash as a layer (3 layers, 12 Wood Ash, at most), each layer potash for 4 L of liquor; Wood Ash dragged onto the bed's cells goes on 4 at a time. **Pour onto the Ash** takes clean water only (or Potash Liquor and clean water, to run it through again); it leaches by the same rule as soil, so 12 Wood Ash and 20 L of water give about 12 L of Potash Liquor in the tub, good liquor (6 in 10), and the ash is spent. **Draw Off Potash Liquor** fills an empty container or one of liquor. Strength by the liquor's share in tenths: weak under 5, good, strong from 8. Soil and ash don't mix: the other kind goes on once the bed holds nothing live and the tub is drawn off, and **Throw Out Spent Ash** clears the bed. Potash Liquor (`PotashLiquor`, tea-brown) is Hazardous, a mild poison: not to drink. Vat Info's words follow the charge (Ash cells, Potash Liquor in the tub, the potash lore). An ash bed shows grey ash (pale dry, dark wet, grey-white spent) and the tub tea-brown. The record's charge is `charge` in `tpsVat` (none for soil, as before).

**Soap, step 2: Lye.** Right-click a carried container of Potash Liquor: **Stir In Slaked Lime** (TP Core's Slaked Lime, not gone to chalk) takes a lime for every 6 L of the liquor in it (its water doesn't count: 12 L of liquor in a 20 L bucket takes 2) and turns it into **Potash Liquor (Limed)**, cloudy with chalk. Short of limes, only their share is limed and the rest stays Potash Liquor for later. Left still a day it settles to clear **Lye** over the chalk, by the place it stands in as TP Core's Milk of Lime does (nothing in frost; its own ledger, `TraditionalPreservationSaltLye`, process `lyeSettle`); the item's tooltip says when. The chalk goes out with the last of it: nothing to wet again. Liming a container that already holds Lye stirs its chalk up, so the whole lot settles a day again; limed liquor poured into Lye clouds it the same way. Lye is as caustic as vanilla's Bleach (Hazardous, deadly to drink). Soap counts it as lye in whatever water it comes with.

**Soap, step 3: boiling.** Lye goes into a Cooking Pot or Forged Pot (1.5 L) or TP Core's cauldron (60 L; Lye comes in with its water, a blend there); **Add Fat** (the pot's menu; the cauldron's, and a button in Stone Hearth Info; Cooking 3, 2 Cooking XP a block) puts in vanilla Lard, or Fish & Meat's Tallow when it is on, as much as the lye takes and the vessel holds: each block (454 g of fat) takes 2.5 L of Lye, counted as Lye in whatever water it came with (the water steams off with it), and makes 3 L of **Soap Mixture**, 3 bars of soap to come. A part-used block goes in by its share, and the last block only as far as the lye goes (the rest of it stays a part block), so the lye is always used up exactly: 12 L of Lye takes 4.8 blocks, 14.4 bars. A pot takes half a block and 1.25 L of strong Lye (weak lye won't fit). While Lye is left nothing boils (the tank says how many blocks more it takes); once it is all taken up, Soap Mixture kept steaming 6 hours turns to **Soft Soap**, the same litres (in the cauldron by its heat: none under 60 C, slower up to the steam at 85 C, a kettle watcher; a pot only steaming); it never scorches. Fat added later starts the hours again. A pot counts only while you are near it, as every pot does (vanilla's heat); the cauldron goes on while you are away. Both fluids are Hazardous.

**Soap, step 4: salting out, the mold, Cut Soap.** On Soft Soap in a pot or the cauldron, **Stir In Salt** takes 3 salt a litre (any salt: shakers, Evaporated Salt, Bags of Salt) and makes it **Soft Soap (Salted)**; short of salt it salts its share, and nothing separates until it is all salted (the tank says how much salt more). Kept steaming 1 hour the hard curd rises: **Soap Curd and Spent Lye**, a litre a bar. **Take the Curd** (menu, and a button in Stone Hearth Info for the cauldron) fills each empty vanilla **Wooden Brick Mold** carried with up to 6 bars of curd: a **Mold of Soap** (weight by its bars); curd with no mold left for it stays for the next. Each bar taken leaves 0.5 L of **Spent Lye**, which nothing takes (empty it). A Mold of Soap sets 24 hours (its tooltip counts down); **Cut Soap** on it, with a knife or cleaver, gives a **Soap (Curing)** a bar and the last part bar with its share (2.4 bars: 2 and a 0.4), and the mold back. 14.4 bars of curd fill 2 molds and a part one. 

**Soap, step 5: curing.** Soap (Curing) bars (0.3 weight, a third water) cure on TP Core's **Drying Frame** only, laid on boards along its rails (**Lay Soap to Cure** in its menu, or drag them onto it; each bar on its own clock, the frame's soap rows giving the share cured and the time left): 28 days at 15 C or warmer, half as fast from 5 to 10 C, a quarter at 2.5 C, nothing at 0 C or below (straight between); still air (a shut room, a basement) halves it, so does damp outside air over 80 percent; in the open nothing cures while it rains; by a fire at the fire's heat, the fire drawing the air. It never spoils. The weather it reads past a temperature is this mod's own ledger (`TraditionalPreservationSaltSoap`, process `soapCure`). Off the frame (carried, in a crate) a bar cures a third as fast by the clock (84 days), looked at every hour carried and in the containers shown, its tooltip giving the share and the days left; hung again, that time counts first. Cured, a bar is **vanilla Soap** (Base.Soap2), full, or a part bar's share of its 20 uses (0.4: 8), so washing and cleaning work as with any soap. The frame shows the bars tan while curing and pale once cured.

**The salt pan**: a shallow 30 L pan of forged iron for TP Core's Stone Hearth.
- **Forge Salt Pan** at any forge, the Primitive Forge included (as vanilla's frying and roasting pans): 2 Steel Sheets, 2 Charcoal, a ball-peen hammer and metalworking pliers or tongs (kept), Blacksmith 2, 25 Blacksmithing XP. Learned from *Everyday Smithing - May 1993* (as the Forged Cauldron), researched from a pan, or known at Blacksmith 4 and Cooking 1 (vanilla's pans: Blacksmith 2, learned at 4).
- **Fit Salt Pan** from a bare, cold Stone Hearth's menu: the pan and 2 Clay, a mason's trowel kept, about 30 minutes. The pan sits over the hole bedded in clay; **Remove** gives the pan back, the clay is lost, and only when the pan is empty and below 40 C.
- **Pour Brine into the Salt Pan**: any container holding Brine and water only (a spring's bucket, the vat's, a part-used one), at any time, up to 30 L of liquid. The salt stays in the pan as the water boils off, so topping it up builds the salt up.
- On a lit fire it comes to the boil in about half an hour and boils off 6 L an hour; banked, a third of that. A full pan of spring brine is about 5.5 hours of fire for 3 salt, where three buckets one after another are about 12. Dry, it waits as a crust, even on the fire.
- **Scrape the Salt Pan** with a knife or meat cleaver (kept), about 10 minutes, any time it is dry: 1 Evaporated Salt per litre of Brine, whole portions only.
- **Empty the Salt Pan** while it holds brine: pours it all away, the salt in it too. Longer the more there is.
- The fire box under the pan stays open: one bucket of brine can boil in it at the same time. The Stone Hearth window shows the pan as a tank with a thin heat bar beside it, the salt coming out as a white layer under the brine once it has boiled down to saturated; its litres, salt and when it will be dry under them; drag buckets of brine onto it to pour them in, and right-click it to scrape it once dry.

**Packaging salt**: Make Bag of Salt turns 10 Evaporated Salt and an empty paper bag into a Bag of Salt, which holds all the salt from those 10 portions (50 uses) and counts as salt itself. Bags don't unpack, but they refill shakers (below), and a used-up bag leaves its paper bag behind (always a plain one). Pack Box of Salt Bags takes 5 full bags, and the box unpacks to 5 bags. The box itself isn't tagged as salt. Packaging saves weight: 10 loose salt weigh 1.0, a bag 0.8, and a box of 5 bags 3.5.

Evaporated Salt counts as salt in any recipe that takes salt, with no other mods needed.

**Where a Bag of Salt is found**: It is added to the loot lists a restaurant kitchen's sauce and baking shelves roll (`StoreKitchenSauce`, `StoreKitchenBaking`; restaurant, diner and chain kitchens use them) at weight 0.05, and to a house's kitchen dry food (`KitchenDryFood`) at weight 0.01. A bag is 50 uses of salt, five shakers, so finding one is meant to be an event like a Sledgehammer (0.01 to 0.1 in its lists) or a Generator Magazine (0.1 to 2). Vanilla's own salt shaker sits at 4 on the sauce shelf and 20 in a house's dry food: a bag is 1 in 80 of the shaker's chance on a shelf and 1 in 2000 in a house. A found bag is full and counts as salt. The loot is in `TraditionalPreservationSaltLoot.lua`.

**Salt Lick Map**: a found map, as rare as vanilla's Generator Magazine: weight 1 in a ranger station's desk and magazines (`RangerDesk`, `RangerMagazines`) and a camping store's books (`CampingStoreBooks`), 0.5 in a library's books and magazines, 0.1 in an office desk. Read it like any found map: it shows the woods around the lick nearest where it was found, with a pencil ring 120 tiles across over its area. The ring's centre is up to 20 tiles off the lick, so the lick is inside it but not at its middle. A map with no spot (from a vehicle, or spawned) takes the lick nearest where it is first read. The ring is on the map only, so keep the map: reading it reveals just 100 by 100 tiles round the ring's centre on your world map (vanilla would reveal all the map shows; a wrap of `MapUtils.revealKnownArea` narrows it for this map only). The map is drawn by `client/TraditionalPreservationSaltMap.lua`; the lists are in `TraditionalPreservationSaltLoot.lua`.

**Refilling shakers**: vanilla bread, pizza, pie dough, biscuits, guacamole and jarring ask for the vanilla Salt shaker itself, not just any salt, so they refuse Evaporated Salt. A used-up vanilla Salt shaker now leaves a Shaker (Empty) behind, and **Refill Salt Shaker with Evaporated Salt** turns it and 2 full Evaporated Salt into a real vanilla shaker that works in all of them. **Refill Salt Shaker from a Bag of Salt** does the same with 10 of the bag's 50 uses, from a full or part-used bag. A part-used shaker can't be refilled until it is used up.

## With the LTP Bridge

LTP's filling recipes ask for LTP's own crushed salt, not just any salt, so the bridge adds its own versions that take Evaporated Salt. They use the same amounts and give the same items. Evaporated Salt can be part-used and crushed salt can't, so all three refuse part-used salt. LTP's empty shaker is the same item as this mod's, so LTP's refill recipes take it too:

- **Make Jar of Evaporated Salt**: jar, lid, label, a writing tool and 2 Evaporated Salt, to a jar of salt.
- **Pack Salt Sack**: 50 evaporated or crushed salt + an empty sack, to a sack of crushed salt. A sack with items in it is refused.
- **Make Bag of Salt (Mixed)**: 10 evaporated or crushed salt in any mix + an empty paper bag, to a Bag of Salt. Bags don't unpack, so crushed salt put in a bag can't be turned back into crushed salt.

There is no direct recipe from Evaporated Salt to crushed salt, but LTP's own unpack recipes still give crushed salt from those jars and sacks.

LTP's curing recipe takes any salt, so salt from opened jars and sacks cures meat through LTP's own recipe.

## Tuning

**Salt lick regrowth (days)** is under Traditional Preservation (Salt & Lime) in the sandbox options: days for a soil tile to regrow one digging (7), and it scales a spring's refill with it (10 L a day at 7). Deposit and spring values are at the top of `42/media/lua/shared/TraditionalPreservationSalt.lua`. Recipe values are in `42/media/scripts/TraditionalPreservationSalt.txt`.

`tools/find_regions.py` recomputes salt-lick regions from the vanilla world map (needs Pillow and numpy). `tools/draw_map_ring.py` draws the Salt Lick Map's ring (needs Pillow). `tools/build_tileset.py` repaints the vat, the mineral patch, the brine springs (running and drawn dry), the Stone Hearth with the salt pan (`tools/salt_pan_tiles.py`, on TP Core's stone painter), the item icons, the empty shaker and the bucket model textures (needs Pillow and the game files). `tools/build_model.py` builds the Salt Pan's ground model and its texture on TP Core's model code (needs Pillow and numpy). It also writes the generated `42/media/lua/shared/TraditionalPreservationSalt/Tiles.lua`, the tile numbers the Lua reads (don't edit it by hand), and `luajit tests/test_tiles.lua` checks the entity scripts against it. `luajit tests/test_deposits.lua` checks the deposit maths, `luajit tests/test_patches.lua` patch placement and the soil and spring split, `luajit tests/test_leach.lua` the vat timer, `luajit tests/test_loot.lua` where a Bag of Salt and a Salt Lick Map are found, `luajit tests/test_map.lua` the map's lick and ring, `luajit tests/test_shaker.lua` the empties a used-up shaker or bag leaves, `luajit tests/test_salt_pan.lua` the pan's boil and `luajit tests/test_salt_pan_attachment.lua` its tiles, Fit, pour and scrape, and `luajit tests/test_console.lua` the debug commands.

## Debug commands

In debug mode, `TPS.help()` in the Lua console lists commands for testing this mod. They are described in `DEVHELP.md`.

## Known prototype caveats

- The tiledef number 5171 must be unique among your active mods.
- Vat and deposit art is generated. The soil sack reuses the vanilla sandbag icon. Evaporated Salt uses vanilla's poultice mesh with a salt texture.
- Scraping gives back the bucket that went in, plain or forged. A crust with no bucket noted on it (one spawned from the Item List) gives a plain metal bucket.
- The empty shaker is vanilla's mesh and icon with the salt painted out, and keeps that look with LTP loaded. A shaker used up in a station's recipe, rather than by hand, leaves no empty shaker, and no station uses vanilla salt in these mods.
- The Salt Pan item has no ground model yet: dropped, it shows its icon.
- Multiplayer is not supported. This mod is singleplayer only for now.

## Test plan

Already passed: deposit maths and vat timer (offline), world load with and without LTP, and seed and site records surviving a restart (headless server). The steps below need the real game. Steps 12 and 15 are expected to pass from reading the engine, but have not been seen running.

**Deposits**
1. In a debug or test save, teleport to a region in `REGIONS`. A patch of 3 to 7 touching tiles appears within a minute of the ground loading, on natural ground with no building, road, tree or water.
2. Leave until the chunk unloads, then return: same squares, exactly one patch.
3. Save, quit, reload: same squares, same remaining counts.
4. Load an existing save where the area has been visited: the patch still appears.
5. Dig one tile 5 times: its option then greys out and says the spot is worked out, the tile turns paler with fewer flecks and the same outline within an in-game minute, and the other tiles can still be dug.
6. Advance 7 in-game days: that tile gets one digging back and its dark colour and flecks return. Advance 3 more weeks away from the site: three more, with no double counting after a reload.
7. Each dig consumes one empty sack and gives one soil sack. A sack with items in it is refused. Cancelling mid-dig costs nothing.
8. The dig takes 3 in-game minutes at your Day Length.

**Vat**

9. Vat appears in the build menu at Carpentry 3 and consumes the listed materials. It can't be built indoors or under a roof, and an empty vat picked up outdoors can't be put down indoors either. Rotating while placing switches between its two facings, and each one blocks the square.
10. Add Saline Soil tips a sack on and gives the empty sack back; three sacks with salt fill the bed; it is refused while liquid soaks. Throw Out Spent Soil (n) digs out the soil with no salt left (not while liquid soaks); fresh soil throws it out on its own. Pour onto the Soil lists each container of water or brine and is greyed with no soil; in the Leaching Vat window the holdings read in the order the liquid goes (Soaking, Soil, Tub); sacks dragged onto the soil's cells go on, and containers dragged onto the Soaking tank pour.
11. Pour 10 L of water on one sack: the Leaching Vat window's Soaking bar runs down in 2 in-game hours as the Tub bar fills, and Draw Off Brine part way gives what has dripped so far. `TPS.buckets()` on a full draw: 5 L Brine. Wet soil and the tub's level show on both facings.
12. Save and reload mid-run: the bed and the tub are kept. Walk away until the chunk unloads and come back after 2 in-game hours: it has drained.
13. Three sacks and 10 L of water give saturated brine, and the next 10 L 5 L of Brine (`TPS.vat()` shows each layer). A full tub stops the bed until drawn off. A vat holding soil with salt in it, liquid or brine cannot be picked up; with only spent soil it can, and still works on either facing.

**Boiling and salt**

14. The Bucket of Boiling Brine and Bucket of Salt Crust show their contents in their icons and when dropped on the ground. Boiling brine cooks only on a lit, fuelled heat source, and pauses when the heat goes out.
15. It turns into Bucket of Salt Crust: about 4 in-game hours on a campfire, less in a hot oven.
16. Scraping needs a knife or meat cleaver, which is kept and may wear slightly, and gives 5 Evaporated Salt and an empty bucket.
17. Evaporated Salt works in a soup or stew as seasoning.

**Salt packaging**

18. Make Bag of Salt uses 10 full Evaporated Salt and one paper bag (plain, Jays or Spiffos), and refuses part-used salt and a paper bag with items in it. The bag shows its icon and model, seasons a soup and cures meat. Pack Box of Salt Bags uses 5 full bags and refuses a part-used bag. The box shows a parcel, is not accepted as salt, and double-clicking it unpacks 5 bags.

**Salt shakers**

19. Using up a vanilla Salt shaker by seasoning food, and in a hand craft such as Make Bread Dough or Pack Fish in Salt, leaves exactly one Shaker (Empty). A shaker with uses left leaves nothing. Refill Salt Shaker with Evaporated Salt uses 2 full salt and the empty shaker, gives a full shaker that Make Bread Dough accepts, and refuses part-used salt. Refill Salt Shaker from a Bag of Salt takes 10 uses from a full bag (40 left) and from a part-used one; a bag with fewer than 10 left isn't enough on its own (whether two such bags combine is the engine's call: note what it does). Using up a Bag of Salt, by seasoning or in a hand craft (the last shaker refill, Pack Fish in Salt), leaves exactly one plain Paper Bag. With LTP loaded, curing that uses up a shaker gives one empty shaker, not two, and LTP's own refill accepts it.

**LTP bridge**

20. Make Jar of Evaporated Salt uses the jar, lid, label and 2 salt, keeps the writing tool, and gives a jar that opens and unpacks like LTP's own. It refuses part-used salt, but still accepts a used pen and a worn lid.
21. Pack Salt Sack gives a sack that opens and unpacks to 50 crushed salt, and refuses part-used salt and a sack with items in it. Make Bag of Salt (Mixed) accepts 10 crushed salt, and a mix of both, and gives a Bag of Salt.
22. Cure meat from an opened jar and an opened sack. Also check whether Evaporated Salt counts directly for `item 5 tags[Salt]`, and how many it takes.

**Regression**

23. `console.txt` shows no repeating Lua errors after an hour of play.
24. No vanilla or LTP recipe has changed. The only loot changes are the Bag of Salt (see **Where a Bag of Salt is found**) and the Salt Lick Map: the lists they join still give what they gave, with one more, rare entry. A found bag is full (50 uses) and counts as salt.
25. `TPS.give("map")`, then read the Salt Lick Map: it opens like a town map, centred near the nearest lick, with a red pencil ring 120 tiles across. Walk to the ring: the lick is inside it. Read it again somewhere else: the same ring. Reading it reveals a 100 by 100 patch round the ring on the world map, not the whole view; the ring stays on the found map.

**Salt pan**

26. `TPS.kit("forge")` at a Primitive Forge: Forge Salt Pan gives a Salt Pan. On a cold bare Stone Hearth with `TPS.kit("fit")`: Fit Salt Pan uses the pan and 2 clay and shows the pan, on either facing. Pour three spring buckets: 30 L, a fourth is refused as full. Light it: steam in about half an hour, the boiling surface, dry in about 5.5 more hours (`TPS.panInfo()`). Scrape gives 3 Evaporated Salt. Remove is refused with brine in, with a crust, while burning and while hot; then gives the pan back, no clay. Empty the Salt Pan on a part-boiled pan: brine and salt gone, Remove waits for it to cool. Save and reload mid-boil: the pan keeps its brine and catches up.
