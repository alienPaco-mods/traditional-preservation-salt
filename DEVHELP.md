# Traditional Preservation (Salt & Lime): developer help

These console commands load only when the game runs in **debug mode** (launch option `-debug`). Type them into the in-game Lua console, the **Command Console** window, and press Enter. Output goes to the console and to `~/Zomboid/console.txt`.

`TPS.help()` prints this list in the game.

| Command | What it does |
|---|---|
| `TPS.licks()` | Lists all 15 licks without giving away where they are: whether each has been placed, its soil tiles and diggings left and its springs and litres left, or for an unplaced one its attempt count. A lick places the first time its ground loads. Safe to show on a stream or screenshot. |
| `TPS.licks(true)` | The same, plus each lick's coordinates and distance, an unplaced one's target square, its region and the nearest town. |
| `TPS.tp(n)` | Teleports you to lick `n`: its first tile if placed, or its target square if not, so it places as you arrive. |
| `TPS.nearest()` | The nearest lick, with distance and compass direction. |
| `TPS.tile()` | The lick tile under you: a soil tile's diggings left and hours until the next one regrows, or a spring's litres and how fast it refills. |
| `TPS.tiles(n)` | For each tile of lick `n` (or the nearest placed one): whether its ground object is there, which edge sprite it uses, soil or spring with its diggings or litres, and every other object on that square in drawing order. Use it when a lick looks wrong or tiles seem missing. |
| `TPS.refill(n)` | Fills every tile of lick `n` (or the lick you're standing on): soil to 5 diggings, springs to 30 L. |
| `TPS.empty(n)` | Digs every soil tile of lick `n` (or the one you're on) out to 0 and draws its springs dry, to test the worked-out and dry looks and regrowth. |
| `TPS.regrow(hours)` | Winds every lick's regrowth clock forward. `TPS.regrow(168)` is one week: one digging per soil tile, a spring full again. |
| `TPS.seed()` | This save's lick seed and the regrowth setting. |
| `TPS.brine(litres, clean, total, forged)` | Gives a bucket with `litres` of Brine (default 1, a spring's), the rest tainted water, or clean water with `clean` true; `total` litres in all for a part-used one (default 10); `forged` true for a Forged Bucket. Says its strength and the salt it boils to. |
| `TPS.give(name, n)` | Spawns `n` of: `sack` (Sack of Saline Soil), `salt` (Evaporated Salt), `bag` (Bag of Salt), `map` (Salt Lick Map, which picks the lick nearest where you first read it), `bucket` or `forgedBucket` (both empty), `pan` (Salt Pan). `TPS.give()` lists them. |
| `TPS.kit(kind)` | What the salt pan takes: `"fit"` (the default: the Salt Pan, 2 clay and a mason's trowel, for Fit Salt Pan; TP Core's `TPC.kit("stone")` builds the Stone Hearth) `"forge"` (2 Steel Sheets, 2 Charcoal, a ball-peen hammer, tongs and Smithing Magazine Vol. 2 for Forge Salt Pan at a forge, Blacksmith 2) or `"soap"` (12 Wood Ash, 2 empty buckets, 2 Slaked Lime, 5 Lard, a Cooking Pot, a Bag of Salt, 3 Wooden Brick Molds and a kitchen knife: the whole chain). |
| `TPS.panInfo()` | The nearest Stone Hearth with the salt pan (within 2 tiles): its fire and fuel, the pan's look, litres, Brine and the salt it scrapes to, its heat, and the hours to dry on a lit fire. |
| `TPS.pan(l, brine, c)` | Sets that pan: `l` litres (default 30) of which `brine` litres are Brine (default 3, three spring buckets), at `c` degrees (default 20). `TPS.pan(0)` empties it, salt too; `TPS.pan(0, 5)` leaves a dry crust of 5 salt to scrape. |
| `TPS.cureSoap(days)` | Carried Soap (Curing) bars cure that many days more at full speed (7 if left out), then are looked at: a cured one is vanilla Soap (a part bar with its share of the uses). |
| `TPS.vat(hours)` | The nearest Leaching Vat (within 10 tiles): its charge (soil or ash), each layer's salt or potash (top first), the liquid soaking through and the tub, with their Brine and whether tainted, and its frozen hours and whether it is frozen now; `hours` lets it drain that long at once (frost aside). |
| `TPS.buckets()` | For every bucket, boiling bucket and crust in your main inventory: litres of Brine, the rest's fluid and the bucket kind noted. |

Changes to tiles show on the ground within an in-game minute.

**Typical check of placement:** `TPS.licks(true)`, then `TPS.tp(3)` to an unplaced one, wait a moment, and run `TPS.licks()` again. It should now say PLACED with 3 to 7 tiles.

**Typical check of regrowth:** stand on a lick, `TPS.empty()`, `TPS.tile()`, then `TPS.regrow(168)` and `TPS.tile()` again. It should show 1 digging back.

**Typical check of the salt pan:** `TPC.kit("stone")`, build a Stone Hearth, `TPS.kit()`, Fit Salt Pan, `TPS.pan()`, light the fire and watch `TPS.panInfo()`; `TPS.pan(0, 5)` for a crust to scrape at once.

**Typical check of potash:** `TPS.kit("soap")`, Add Wood Ash three times (or drag the 12 onto the bed's cells), fill a bucket with clean water and Pour onto the Ash twice (20 L), `TPS.vat(4)`: the tub reads about 12 L of Potash Liquor in 20 L, good; Draw Off Potash Liquor into the other bucket. Right-click that bucket: **Stir In Slaked Lime** (2 limes); `TPC.weather()` aside, wait a day (or sleep): the bucket holds Lye and Water.

**Typical check of brine:** `TPS.give("sack")`, Add Saline Soil, `TPS.brine(1)`, Pour onto the Soil with it, `TPS.vat(2)`, Draw Off Brine into an empty bucket and `TPS.buckets()`: it should read 6 L Brine, rest TaintedWater.
