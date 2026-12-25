# What the 16 videos teach, and what Dustline has of it
The player sent 16 pages (25 December) with a description of each video and 3,828 screenshots. The descriptions were read completely.
The screenshots come in parts. **Seen so far:** the close-ups, video 01 part 1, 02, 03, 05 and 07 complete (section F). **Missing:** video 06 (three parts, drones) and 04. Parts 2 to 4 of video 01 can be skipped. 01 to 07 are about Defilade, 08 about AI voices,
09 to 16 about Zero Hour. These are ideas in our own words. No picture, model, text or sound from those games goes into this project.

## A. Already in Dustline
Wounded men with a bleeding time, medics, medical tent, rescue helicopter; FPV drones you fly yourself, scout drones, jammers, nets; soldiers in houses,
trenches and bunkers; cover behind walls and wrecks; supply drops; wrecks that builders recycle; smoke; mines, wire, tank traps; reverse, final
direction, vision view, armour by side; pause with orders (alone); groups; rally points; map generator with towns, rivers and woods.

## B. Missing, most useful first
| | Idea | Seen in | How it would work here |
|---|---|---|---|
| 1 | **Trenches as lines** | 05, 01 | **Done in 6.2** (`dig.gd`): drag a line, zigzag, straight, free or ring; pieces join at any angle, men walk inside; fire trench and narrow communication trench |
| 2 | **Things joined to a trench** | 05 | Real round foxholes and nets over trenches: done in 6.2. Open: dugout room at the edge; machine gun nest with sandbags; bunker on the line; net over it that stops one drone and is then torn |
| 3 | **Tank position** | 05, 03 | A ramp for one vehicle: hull hidden, good against rockets, but it is a fixed target for artillery |
| 4 | **Wounds you can see** | 07 | **Done in 6.5** (`care.gd`): limping below 40 % health, crawling to cover with a trail, bandaging oneself, a comrade helps (10 s, a medic 5 s). The bleeding clock stops while someone helps |
| 5 | **Rescue under fire** | 07 | **Done in 6.5:** smoke towards the enemy first, then the man is dragged into cover; two stretcher teams from the medical tent. **6.6:** an ambulance with a waiting place and room for four |
| 6 | **Soldiers with their own head** | 03, 01 | Move from cover to cover under fire, pinned for some seconds, different reaction times, smoke before an assault. Must stay quick to obey: the player likes Generals more than slow orders |
| 7 | **Select everything** | 10 | One key for all army units on the screen, twice for the whole map; the same for aircraft and for one type |
| 8 | **Waypoints** | 10, 11 | Hold a key and click a route; at the end guard an area |
| 9 | **Hold fire** | 06 | Drone operators and hidden soldiers save their shot |
| 10 | **Drones with a limit** | 06 | A few per operator, more from a truck; signal gets weak near jammers and far away; the target stays outlined while flying |
| 11 | **Forward base and outpost** | 01, 02 | A small base near the front that brings income along a visible truck route; an outpost with gun, observer, mortar, medic |
| 12 | **Report after the battle** | 03 | Map with routes and land held over time |
| 13 | **Riding on vehicles** | 01 | Soldiers sit on top and shoot |
| 14 | **Roof and floors** | 01 | R sends men to the roof: they see further |
| 15 | **Help inside the game** | 03 | A page with the hidden rules, short |

## C. Lessons about play and armies
- 03: the most common complaint is that the game does not explain itself, and that men do not obey at once. Show why an order is delayed.
- 04, 16: each army needs one clear idea and a way back after losing. Ours have an idea each; the way back is weak (idea: a builder can always be bought).
- 09 to 15: seconds matter in the opening. Trucks should load without moving when the depot stands well: show good places when building.
- 09, 11: a full production queue locks money. Ours should say so, or take the money when each unit starts.
- 12: a plain army that is second best at everything is weak. Check our four plain armies against their sub-armies.
- 13 to 15: hotkeys are the same thing on every page. Ours are on every button: keep.

## D. What to look for in the screenshots
Ground: size of stones and tufts, mix of colours, tracks, puddles, edges of roads. Trenches: boards, sandbags, thrown-up earth, depth of the shadow.
Buildings: dirt under windows, broken plaster, roofs, inside visible through holes. Light: sun height, length and softness of shadows, haze, colour of
shade. Soldiers: size on the screen, gear, poses. Vehicles: mud, stowage, dust behind. Effects: shape and colour of smoke, explosion, burning wreck,
craters. Interface: size and place of panels, thickness of lines. For each: compare with the same view in Dustline side by side, then write the difference here.

## E. Order of work (proposal, waits for the pictures)
1. Compare pictures with our own at the same camera angle; list the ten largest differences; fix ground, light and trenches first.
2. Trench lines with everything of B1 to B3. 3. Wounds and rescue (B4, B5). 4. Keys (B7 to B9), small. 5. The rest.
Ultra must stay quick on a GTX 1650: measure each step with `test=perf`.

## F. What the pictures show (studied, nothing copied)
- **Trench** (05): a narrow dark cut, about 1.6 m wide and as deep as a man's chest, never a wide box. Bends every few metres, round dead ends,
  junctions. Dark boards and posts, slats on the floor, some boards missing. Rim of brown crumbly earth about a metre wide, clods scattered beyond it,
  sandbags only here and there. Built so in 6.2. The plan is a flat outline on the ground, like ours.
- **Ground** (05, 01): grass is thick and tall almost everywhere and changes from yellow to green in patches; tracks stay as dark lines for the whole
  battle; furrows show through snow. Since 6.2 our green maps are meadows too
  (`meadow.gdshaderinc`: one colour rule for ground and grass, `mead` in `seasons.gd` sets how dry it is), worn earth is dark brown. Since 6.3: desert is golden sand
  with wind ripples and few dry stalks, snow is clean and smooth, and wheels, belts and boots leave marks that stay (`tracks.gd`).
- **Sand and snow** (03): one calm warm colour with large soft light and dark areas, ripples about a metre apart, hardly any plants; thin double wheel
  lines cross everywhere, every man leaves a row of footprints; in snow the ruts have a light raised edge. Telephone poles give scale and long shadows.
- **Town** (03): blocks of flats with open top floor show rooms, furniture, burnt corners; yards with fences, garden beds, playground; craters stay as dark holes.
- **Town and fight** (02, seen for 6.4): flats have visible panel seams, dark streaks, some red brick with mended places, flat dark roofs with moss, huts and
  vents; houses have tiled or metal roofs in orange, green, blue, dark red with chimneys; between them fenced beds in rows, sheds, a roundabout and a seesaw,
  poles, parked cars. A hit is a bright fireball of many orange and black lumps, white smoke arcs behind flying pieces, debris, dust along the ground; a wreck
  gives a tall leaning black column with flames at two openings. Smoke grenades are dense and white. Done in 6.4. Still missing here: long rows of trees along
  fields, ploughed brown fields, dirt lanes with rounded crossings, furniture in open rooms, big dust behind a rocket launcher, round outpost with a mast.
- **Wounded** (07, parts 1 and 2): a weak man limps; at zero he lies, bleeds (about 104 s there, 60 s here), crawls to the nearest wall or trench and leaves a dark red
  trail and a pool. Short words appear over the men. A comrade throws a small, very thick white smoke, pulls him backwards behind a wall and then treats him.
  Men in a trench pull a wounded man in. A direct hit of a big weapon leaves nobody to save.
- **Medical tent** (07): half-round olive tent with ribs, white patches with a green cross on roof and awning, stretchers in rows, boxes, flag pole,
  sandbags, a net beside it. Stretcher men cannot be ordered, they fetch wounded up to 170 m away (120 m here). Done in 6.5, own design. We use a green cross: the red one is
  a protected sign.
- **Winter village** (07): wooden houses painted blue, green, yellow, with white carved window frames, dark shutters, white edge boards, brick chimneys, patchy snow on
  the roof. Done in 6.5 (`Models._carve`, `_izba`). Still missing: black sheds, dry reeds, plough lines through snow, firs with snow on the branches.
- **Ambulance** (07, parts 3 and 4): a tracked armoured box, white patch with a green cross on the roof, one per tent. A point on the ground is its waiting place; it lays
  two smokes towards the enemy, a medic pulls the man in. Done in 6.6, own design. Healed men come back a little better there: not done here.
- **Autumn ground** (07): bright gold and green grass whose blades show from high above, orange and yellow trees with pale birch trunks, brown ploughed strips with clear
  rows, lanes of two wheel marks with grass between, round holes with a dark middle and a crumbly rim. Done in 6.6. Missing: wooden fences and poles along the fields.
- **Winter ground** (07): creamy snow with grey-brown ground in small flakes, a third bare in places and nearly clean in others, thick clumps of dry reeds and brush, furrows
  through the snow. Done in 6.6. Missing: fences with missing boards, sheds with rusty roofs, low squares of stone walls.
- **Rooms** (07): cut-open rooms with tiled floors, torn wallpaper, furniture, stairs, radiators. **Desert** (07): walls of pale stone blocks with broken tops, striped awnings,
  square outposts of earth-filled barriers with a mast and a flag. Not done yet.
- **Buildings** (01, 05): stains, cracks, moss on roofs, balconies, rooms with floors and furniture where a wall is gone.
- **Explosions** (close-ups): flash, sparks, dark smoke, grey dust and debris one after the other, not one cloud.
- **Light:** low warm sun, long soft shadows, blue shade. **Interface:** small dark see-through panels, thin lines.
- Joined to trenches in 05 and still missing here: dugout under a board roof, concrete bunker with trench arms, tank ramp under a net, digger that scoops along the line.
