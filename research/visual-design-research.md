# Visual / UI Design Language for a Near-Future Military Strategy Game

**Date read:** 2026-12-19 · **Evidence type:** web index (search + fetched page text), not live-browser verified; no price/availability claims are made.  
**Brief:** turn-based, modern-military, Civ-style hex grand strategy + XCOM-like tactical squad battles, digital-board-game feel, 2D top-down, touch-first phone/tablet/PC, ultra-light, Godot. Gritty war-room/command-centre, near-future “cutting edge of today” not over-the-top sci-fi, clean and fully featured, dynamic imagery even on utilitarian screens. **Designer weighting:** *“I really want the user to feel like they're the commander of a near-future military faction.”*

## Summary

The winning formula in the comparables is **not** “more military decoration.” It is:

1. **A situation display, not a menu screen.** The player sits in front of a common operating picture (COP): a large map/globe/table, flanked by smaller status, feed and decision panels. Real C2 and the best games (XCOM’s Geoscape/Avenger, Command: Modern Operations’ globe, Steel Division 2’s Army General map table) all frame the player as the person the room is built for.
2. **Authority cues in language and hierarchy.** XCOM never shows your face; everyone addresses you as “Commander,” a named chief of staff briefs you, and your decisions are the only ones that move the war. That, plus faction insignia/colour carried everywhere, does more for commander-feeling than any amount of brushed metal.
3. **Dark matte neutrals + one disciplined signal colour + semantic red/amber/green/blue, with shape redundancy.** Bright saturated blue panels (early WARNO), colourless minimalism (Broken Arrow) and dense tiny text (Hearts of Iron IV, Steel Division 2, Gates of Hell) are the recurring failures.
4. **Readability is the aesthetic.** Civ VI, Advance Wars and Into the Breach prove that strong silhouette, colour-coding by function, telegraphed intent and numbers on the board beat realism. For a phone-first hex game this is non-negotiable.
5. **Near-future = today’s best C2, slightly cleaner.** ATAK / Lattice / Maven-style map-first, entity-first, decision-point-not-noise interfaces, plus restrained FUI grammar (chamfers, brackets, hairlines, mono telemetry). It tips into sci-fi when everything glows cyan, holograms float without a physical source, and micro-text is decoration rather than data.

Concrete palette, type, panel, icon, imagery, motion and main-menu specification are in **Recommendations** at the end, designed to be applied directly in Godot.

---

## Findings

### 1. Comparable games — what works, what fails

#### Table: at a glance

| Game | Palette / panels | Iconography / map | Imagery / menu | Lesson for this game |
|---|---|---|---|---|
| WARNO | Translucent minimal HUD praised; early bright-blue UI + white/grey text criticised as cluttered/hard to read | Optional RTS silhouettes vs NATO icons; LOS tool, overlays | Army General strategic layer like board wargame | Offer icon-style choice; never bright-blue panels under white text |
| Broken Arrow | “Colourless, minimalist… nothing special”; functional but unpolished, limited feedback | Long-range legibility better than Wargame lineage; missing LOS/range tools criticised in demo | Deck-builder / hangar is the triumph — customising real hardware | Hangar/armoury as commander’s toybox; minimalism without identity feels unfinished |
| Command: Modern Operations | Dark-grey dialogues, white text, easier on eyes; earlier Windows/Office look criticised | Satellite/relief/terrain layers, range rings, targeting vectors, message balloons | “Gorgeous” blue spinning globe start screen | Map layers + dark panels + globe = instant command centre; Office chrome kills it |
| XCOM: Enemy Unknown | Minimalist pared-down UI vs 1994 original | Blue movement radius, shield cover icons (full/half/flanked) | “Ant farm” base cross-section, blue holographic globe in Mission Control | Diegetic base + hologlobe = commander’s room; cover as icon+colour |
| XCOM 2 | Contemporary style to match realistic graphics; consistent HUD layout across rooms | Segmented unit-flag meters, smaller flags to reduce overlap; Geoscape 3D icons + 2D flags, bottom quick-nav | Avenger cutaway, staffed rooms, post-mission squad lineup not spreadsheet; alerts differentiated by palette **and edge shape** | Consistent HUD grammar + staffed spaces + shape-coded alerts |
| Phoenix Point | Familiar post-XCOM design language, consistent creepy aesthetic | Simulated ballistics, body-part damage | — | Bad UI + thin tutorials bury systems; white-on-red accuracy shade criticised |
| Company of Heroes 3 | Brighter, less grit than predecessor, “a hundred times more readable”; also “busy UI”, overlapping info | Tactical pause dotted order lines; cover yellow=partial / green=full | Colourful Italy/North Africa, campaign map mirrors tactical layer | Trade grit for readability deliberately; colour-only cover wants symbols |
| Hearts of Iron IV | Dense, tiny text, “dozens of crazy buttons”, intimidating; UI scaling blurry at 1440p/4K in mods’ description | Map counters, notification field at top, flag opens politics/leader portrait | Leader portraits, ideology, focus trees give faction identity | Faction identity strong, density is the anti-pattern for phone |
| Civilization VI | Bright stylised colour+form, silhouette, readable at distance/zoom ranges | District colour-coding (blue campus, magenta theatre, gold commercial), hand-drawn cartographic fog | Animated stylised leaders with personality; UI scaling >1080p criticised | Colour-code function, theme the fog/map, leaders carry identity |
| Tom Clancy’s EndWar | Streamlined voice-command tree top-left; sitrep map visually unappealing, poor enemy identification without hover | No classic satellite view; camera attached to units/UAVs, sitrep as quick info | Theatre of War turn-based global map; near-future WW3 superpowers | Commander fantasy via voice/orders; withholding overview hurts strategy readability |
| Advance Wars / Re-Boot Camp | Pop-bright saturated, toy-soldier; UI “super clean”, menus sleek, transitions fun | Grid easy to digest; remake tanks harder to tell apart than chunky GBA sprites with black outlines | Animated CO portraits/cutscenes, tabletop board look | Board-game clarity + menu motion; silhouette/outline matters more than detail |
| Wargroove | Chunky bright sprites, medieval reskin of Advance Wars | Numbers next to sprites = unit strength at a glance | Charming characters | Strength numerals on board; “awkward interface leads to mistakes” is the warning |
| Into the Breach | Merciless clarity, no hiding behind percentages | Enemy attacks telegraphed, exact attack tile on inspect, numbered attack-order overlays, single-digit maths | 8×8 grid fits mobile, preview prevents accidental input | Telegraph intent on the board itself — ideal for touch tactics |
| Steel Division 2 | UI “woefully unequipped”, text-swamped menus, clunky deployment | Coloured frontline overlay forming pockets/salients; LOS/range tool “a joy”; maps from period aerial recon | Army General: transparency taped over planimetric map, metal Monopoly-like markers — favourite map in any game for one reviewer | Frontline overlay + physical map-table metaphor; never bury state in text |
| Regiments | Serviceable, clearly distinguished terrain zones; most time zoomed out so models rarely seen | Platoon-level control, less micro than WARNO | Operations cards, task-force packages | Design for the zoomed-out command view first, detail second |
| Call to Arms / Gates of Hell | Complex interface, small text, no resolution scaling, desktop KBM assumed | Top-down RTS ↔ direct control | Historical authenticity over cinematic presentation | Authenticity ≠ readability; scaling is a feature |
| Door Kickers | Clean top-down planning diagram, touch-specific interface on mobile | Drawn routes, doors/corners/LOS read together | Briefing before mission | Touch-first top-down can be precise; overlapping path editing on phone frustrates |
| Mobile: Polytopia / Northgard / Into the Breach | Simple controls, short matches, no large screen needed (Polytopia); Northgard better on large phone/tablet | Tap unit → tap destination feels natural for turn-based | — | Phone = fewer, larger decisions per screen; tablet/PC add panels, not smaller text |

#### Detail and sources

**WARNO.** A later review praises “translucency and minimalistic HUD” keeping the battlefield in focus, side panel unit stats, interactive role cards, LOS tool and overlays (https://www.realityremake.com/articles/warno-review-a-deep-dive-into-cold-war-tactics). An early Steam review (pre-Oudinot, self-described outdated) attacks the opposite state: “bright blue color of the UI does not go well with the white color of the text,” multiple unnecessary text greys, clutter, and missing multi-unit info panel (https://steamcommunity.com/profiles/76561198207817052/recommended/1611600/). Interface guides note the RTS-silhouette vs NATO icon toggle, label aggregation and HUD/label size as separate readability controls (https://guides-factory.com/guides/warno-interface-and-hud-settings). **Takeaway:** give players NATO vs silhouette choice if budget allows; default to silhouettes for newcomers.

**Broken Arrow.** Demo feedback: “Colorless, minimalist, it’s nothing special but it works” functionally, but lacking information — no planned-order arrows, no detailed pop-ups, no range-finder, tiny status squares (https://steamcommunity.com/app/1604270/discussions/0/3759978783512661352/?l=russian). Release reviews repeat “functional, but lacks polish and intuitiveness… limited visual feedback” while calling deck-building/customisation of 200+ modern vehicles/aircraft/infantry a triumph (https://www.ngohq.com/2025/06/23/broken-arrow-review/; https://roundtablecoop.com/reviews/broken-arrow-review-addictive-but-has-some-rough-edges/). **Commander lesson:** the hangar/arsenal where you configure *your* force is where ownership is felt; the battle HUD is where it is lost if feedback is thin.

**Command: Modern Operations (CMO).** Wargamer: start screen “fills your monitor with a blue spinning globe,” Sentinel-2 satellite layer, relief, Stamen terrain/roads, LOS tool; dialogues changed from “Microsoft grey” to dark grey/white, “much easier on the eyes… easier to glance at panels” (https://www.wargamer.com/command-modern-operations/review). The developer’s own history acknowledges the “looks more like an Office application than a game” criticism of standard Windows UI (https://command.matrixgames.com/?cat=126&paged=64). Another review calls the dark interface an attempt “to mimic the tension and atmosphere of a command and control room,” with colour-coded function groupings and categorised message logs whose pop-ups locate events on the map (https://avidwargamer.com/command-modern-operations-review-commanding-from-a-dark-room-max-chee/). **Takeaway:** map-layer switching (satellite / terrain / schematic) is a cheap, powerful commander verb; log entries must be tappable-to-location.

**XCOM: Enemy Unknown / XCOM 2 — the commander template.** In Enemy Unknown the base is a vertical “ant farm” cross-section with the blue holographic globe in Mission Control; tactical UI was deliberately pared down/minimalist versus 1994, with shield icons for cover (http://pc.gamespy.com/pc/xcom-enemy-unknown/1216147p1.html; https://xcom.fandom.com/wiki/XCOM_Headquarters). Lead UI designer Hannah Montgomery states XCOM 2’s goals explicitly: “Create a new contemporary style… Remove standard 2D UI while communicating the same information,” consistent HUD layout across all Avenger rooms, quick menu added after playtesting so players need not interact with the environment, Geoscape mixing 3D icons and 2D flags with bottom-centre quick navigation, alerts differentiated by “color palette and edge shapes” (XCOM blue, alien “evil”, Ruler sinister green), shot HUD reorganised to take less vertical space, unit flags changed to segmented meters packed smaller to reduce overlap, and post-mission flow changed from spreadsheet to squad lineup to build attachment (https://jamuidesign.com/xcom-2/). Crucially for commander-feeling: the player *is* the Commander, name/appearance unspecified, addressed only as “Commander” in voiceover/cutscenes, first-person viewpoint, staff and soldiers showing reverence/obedience (https://xcom.fandom.com/wiki/Commander); Bradford (“Central”) briefs missions and reports outcomes (https://giantbomb.com/wiki/Characters/John_Bradford). **This is the single most transferable pattern:** a named chief of staff + direct address + staffed rooms + your insignia everywhere.

**Phoenix Point.** PC Gamer: interface design language “very familiar to anyone who played a game released since Firaxis' XCOM,” consistent aesthetic, but technical execution/bugs mar it (https://www.pcgamer.com/phoenix-point-review/). CGMagazine blames “bad user interface and far too limited tutorials” for systems taking 10+ hours to learn (https://www.cgmagonline.com/review/game/phoenix-point-review/). Forum feedback notes shot-accuracy white-on-red shading is a poor indicator across screens (https://forums.snapshotgames.com/t/gamepad-control-suggestions-more/15153). **Takeaway:** familiarity is not usability; never encode accuracy/health as a subtle shade.

**Company of Heroes 3.** Preview: visuals “lack a certain amount of the grit and darkness” of the predecessor but are “a hundred times more readable,” tactical pause aiding accessibility (https://www.wargamer.com/company-of-heroes-3/preview). Empire: “busy UI,” overlapping information, inconsistent hover-text (https://www.empireonline.com/gaming/reviews/company-of-heroes-3/). Console review: cover denoted yellow/green, reviewer would prefer “a symbol system rather than colours as they’re easier to see” (https://www.jumpdashroll.com/article/company-of-heroes-3-console-edition-review). **Takeaway:** grit vs readability is a dial to set consciously per layer — gritty menus/imagery, readable board.

**Hearts of Iron IV.** New-player threads and Steam discussion describe an “extremely dense and complex” UI, small text, “dozens and dozens of crazy buttons. No help” (https://steamcommunity.com/app/394360/discussions/0/1621724915790479613/). A mod listing notes the interface is tiny at 1440p/4K and built-in scaling blurry (https://www.nexusmods.com/games/heartsofironiv). Yet faction identity is strong: flag in top-left opens politics, leader portrait, ideology/government/ruling party, focus tree (https://www.vizzed.com/games/hearts-of-iron-iv-steam-steam-96801-game). **Takeaway:** steal the persistent faction/leader anchor; reject the density.

**Civilization VI.** Art Director Brian Busatti: “strong use of color and form… easily recognized on the screen from a distance,” silhouette for units/buildings, hand-drawn fog-of-war driving the Age of Exploration/cartography theme, hardest problem was readability “at a variety of view ranges” (https://store.steampowered.com/news/posts/?appids=289070&enddate=1468936810). Producer Dennis Shirk via PC Gamer/PCGamesN: districts themed by colour (blue campus roofs tied to blue icon, magenta theatre, gold commercial) so function reads zoomed out without tooltip-clickfest, terrain noise removed (https://www.pcgamer.com/new-looks-and-classic-gameplay-60-turns-of-civilization-6/; https://www.pcgamesn.com/civilization-vi/civilization-6s-new-world-order-hes-always-a-dick-but-now-he-might-be-a-dick-somewhere-else). Criticism: UI not scaling above 1080p, sepia fog hurting legibility for some (https://hubcityreview.com/2016/10/29/civilization-vi-tells-a-new-tale-of-human-history/). **Takeaway for hex grand strategy:** colour+silhouette per installation type, themed fog (here: satellite-static / un-surveyed hatch), design at three zoom ranges.

**EndWar.** IGN: voice-command tree shown upper-left, camera down at action, sitrep map as limited classic view used only as quick info (https://openweb-ign.cdn.zephr.com/articles/2008/11/04/tom-clancys-endwar-review-3). GamesRadar: interface “does a poor job of telling you which enemy is which unless you mouse over them,” sitrep doesn’t display unit info, global Theatre screen limits choices (https://www.gamesradar.com/tom-clancys-endwar-11/). GameSpot: sitrep “visually unappealing,” bland textures (https://www.gamespot.com/reviews/tom-clancys-endwar-review/1900-6205359/). **Commander lesson:** issuing orders as orders (voice then; here: order verbs, acknowledgements, “order confirmed” states) creates authority — but never withhold the overview a commander would actually have.

**Advance Wars / Wargroove / Into the Breach — board clarity.** Re-Boot Camp: pop-bright saturated colours, easy to read/utilitarian, toy-soldier/tabletop look, UI more approachable/readable, menus “sleek and practically pop,” transitions fun enough to linger in (https://www.pocket-lint.com/advance-wars-1-2-re-boot-camp-review/; https://www.inverse.com/gaming/advance-wars-re-boot-camp-review; https://www.destructoid.com/reviews/review-advance-wars-12-re-boot-camp/; https://www.nintendolife.com/reviews/nintendo-switch/advance-wars-1plus2-re-boot-camp). Counterpoint: GBA sprites’ chunky definition/inky outlines read better; remake tanks harder to tell apart without highlighting (https://nichegamer.com/reviews/advance-wars-12-re-boot-camp/). Wargroove: chunky bright sprites, numbers next to sprites indicate strength, but “awkward interface leads to mistakes” (https://www.trustedreviews.com/reviews/wargroove). Into the Breach: telegraphed enemy attacks, exact attack tile on inspect, numbered attack-order overlays, low single-digit values (https://thecsguide.com/games/into-the-breach/). **Takeaway:** outline + numeral + telegraph beats detail; preview/undo prevents touch mistakes.

**Steel Division 2 / Regiments / Gates of Hell.** SD2: coloured frontline overlay pushing/pulling into pockets and salients, LOS tool joy, but “UI is also woefully unequipped to direct you,” no tutorial/manual, Army General interface “terrible” (https://www.pcgamer.com/steel-division-2-review/); yet Army General’s transparency-over-planimetric-map with metal markers is praised as a favourite game map, with newsreel/strategic-map briefings (https://www.wargamer.com/steel-division-2/review). Regiments: clearly distinguished terrain zones, most time zoomed out, platoon control reducing micro (https://culturedvultures.com/regiments-pc-review/). Gates of Hell: complex interface, small text, precise control, desktop assumed; UI/text not scaling to 4K (https://steamcommunity.com/id/xxadonisxx/recommended/400750; https://steam-free-games-tw.com/en/game/call-to-arms-gates-of-hell-ostfront-400750). **Takeaway:** frontline/zone overlay is a superb grand-strategy read; physical-map metaphor (table, transparency, markers) sells board-game + war-room simultaneously.

**Door Kickers + mobile.** Door Kickers mobile has “an all-new interface designed specifically for touch,” top-down for tactical analysis, drawn routes (https://apps.apple.com/sg/app/door-kickers/id975683986; https://play.google.com/store/apps/details?id=com.khg.doorkickers&gl=do&hl=en); complaints centre on overlapping paths and accidental tap-drag resetting plans, requests for larger fonts/UI. Mobile strategy roundups: turn-based tap-unit→tap-destination feels natural; Polytopia works on any phone via simplicity/short matches, Northgard/Total War/CoH-class density wants large phone/tablet/stylus; Into the Breach’s 8×8 grid and preview fit mobile naturally (https://bytewirenews.com/best-strategy-games-for-mobile/).

### 2. Real war-room / C2 references — what translates

**Common operating picture (COP) as composition.** “Walk into any military command center and you will likely see large wall-mounted screens and rows of laptops showing colorful symbols moving across digital maps” — schematic depiction of operating area, friendly locations, enemy when intel allows; COP must be clear, complete, common (https://www.usni.org/magazines/proceedings/2012/november/improving-command-and-control-assessing-common-operational). Research on shared displays warns COPs are “often too cluttered, yet lack useful information,” and repeater displays showing operator menus obstruct the picture (http://www.dodccrp.org/events/12th_ICCRTS/CD/html/papers/116.pdf). Briefing-room design puts a continuous display wall front-of-room, classification/status indicator in view, multi-zone clock strips flanking the wall, and in one EOC design the map surface *inside the table ring* so staff read one picture without turning (https://www.securebine.com/capabilities/av-vtc-command-environments). USEUCOM’s JOC/Senior Decision Cell video walls consolidate geospatial data, maps, UAV/aircraft feeds and telemetry into a correlated COP with instantly changeable layouts (https://www.rgb.com/resources/case-studies/galileo-video-wall-processor-supports-mission-critical-operations-united).

*Translates directly:* main menu = briefing wall + map table; HUD = COP with clutter budget; status/classification strip and clock strip are authentic, cheap commander cues. *Does not translate:* repeater clutter, tiny multi-feed walls on a phone — one primary feed, others as tappable thumbnails.

**Anduril Lattice.** Official framing: “intelligent common operating picture, all in a single pane of glass,” “presenting decision points -- not noise,” recommended decision support, tasking assets across domains, deployable laptop→tablet→headset (https://www.anduril.com/lattice/command-and-control). **Game translation:** every screen should answer “what decision is in front of the commander?” — End Turn / Commit / Authorise as decision points, not buried buttons.

**Palantir Gotham / Maven Smart System.** Public descriptions: dark-mode enterprise/geospatial interface, maps with GIS overlays *or* kanban-style columns for targeting stages, targets moving left→right, ranked course-of-action options, red threat-range circles / blue sensor cones, bounding-box detections (https://hackers.pub/@adfichter@infosec.exchange/019d1fd9-d26a-7b9b-94e9-1f24850e383c/quotes; https://github.com/joshuafuller-labs/target-workspace/blob/HEAD/docs/research/02-commercial-defense-tech.md). **Translation:** operations board as columns (Detected → Tracked → Engaged → Assessed) is a perfect turn-based mission/operations screen; red range rings + blue sensor cones are instantly legible map grammar. Avoid glamourising real targeting UI verbatim — fictionalise labels.

**ATAK.** Android Team Awareness Kit: shared map with own teams, hazard areas, photos, video, messages, live and offline; positions/markers/routes/chats on one map; plugin-extensible (drones, sensors, radios) (https://takhub.de/en/introduction-to-the-android-team-awareness-kit-atak/; https://chaoskoalas.com/atak/). **Translation:** map-first, marker+route+chat/feed on one surface, offline/rugged mindset (big touch targets, high contrast in sunlight) — exactly the phone brief.

**NATO APP-6 / MIL-STD-2525 symbology.** Frame shape+colour = affiliation (friendly blue rectangle, hostile red diamond, neutral green square, unknown yellow quatrefoil), icon inside = function (infantry X, armour oval, recon diagonal, artillery dot, medical cross), marker above = echelon; solid = confirmed, dashed = planned/suspected; shape is primary cue so it reads in B&W, coloured light, or colour-blindness (https://milmap.nl/military-map-maker/unit-symbols-for-map-makers/; https://en.wikipedia.org/wiki/NATO_Joint_Military_Symbology). **Translation:** use simplified APP-6 on grand-strategy map and as unit-flag frames in tactics; teach with a legend; dashed = fog-of-war last-known / planned move. This is authenticity that *improves* accessibility.

**Status boards / tickers.** The transferable elements are: persistent top strip (time, turn, resources, alert state), left/right situation panels, bottom feed/log, classification banner, clock strip. The non-transferable: real-world density. In game terms the feed must be *your* war: “2nd Platoon reports contact — grid F6” tappable to jump.

### 3. Near-future tropes: cutting-edge-of-today vs sci-fi

Fictional UI (FUI) in film is “made to be watched for a few seconds, not used”: glowing cyan/amber hairlines on black/glass, concentric rings, targeting brackets, wireframes, maps, dense micro-text in tracked capitals/monospace packed around an open centre, from Minority Report/Bourne to Iron Man (https://stylogeny.com/combinations/fantasy-ui-and-swiss-international/). A HUD style guide summarises the disciplined version: chamfered panels, corner brackets, monospace telemetry, radar sweeps, cyan on near-black with amber/red reserved for meaning; “if everything glows, nothing is an instrument”; data is the decoration; colour means status; glow 1–2px on chrome only, text passes contrast with glow off; motion is telemetry — slow sweeps, 200ms state snaps, no bounce (https://skillmd.com/skills/izynu/ochrelle-futuristic-hud). Territory Studio’s Marti Romances: cinematic interfaces must be understood instantly with no training; in aerospace, if people cannot read the system they cannot trust/operate it (https://www.aerosociety.com/news/from-hollywood-to-aerospace/).

**Reads as cutting-edge-of-today:** dark matte panels that look like real displays in a dim room; satellite/terrain/schematic map layers; sensor cones, range rings, track trails; drone/ISR feed thumbnails with timestamp/coordinate burn-in; mono telemetry that is *real game data* (grid, turn, supply %); chamfer/bracket framing; restrained cyan/blue for friendly systems, amber caution, red alert; physical sources for light (screen glow on table edge, status LEDs).

**Tips into over-the-top sci-fi:** everything cyan and glowing including body text; floating holograms with no projector/table; concentric rings/reticles with no target; invented micro-text/gibberish; purple gradients, lens flares, hex-grid wallpaper everywhere; stencil + distress + skulls on every surface; “AI” orbs/voice assistants; scanlines so heavy text shimmers. **Rule:** every futuristic element must answer “what present-day system is this, cleaned up?” — Lattice/ATAK/Maven, F-35 HMD symbology, ISR feed, digital map table. If it answers “Iron Man,” cut or tone down.

### 4. Practical design-system specifics

**Palette construction.** Base neutrals near-black blue-grey (not pure black, not bright blue); panels one step lighter; hairlines one step lighter again. One faction signal colour for *your* faction (player-chosen/assigned) used sparingly: insignia, selection, primary action, friendly frame. Semantic colours fixed across factions: friendly blue, hostile red, neutral green/grey, unknown amber/yellow — APP-6 above. Warning amber, positive/confirmed green, danger red, info cyan/blue. Civ VI shows function colour-coding works when tied to icon colour; WARNO/Broken Arrow show bright-blue panels and colourless minimalism both fail identity/readability.

**Typography.** Stencil is display-only: titles, operation names, crate/vehicle markings, rank/class labels; small HUD text needs plainer condensed sans because stencil gaps break up at 14–18px, bridges clog under ~24px; pair stencil headline with plain sans subhead, never two stencils fighting (https://pixarts.store/blog/free-stencil-fonts; https://cssauthor.com/free-stencil-fonts/). Body/UI: clean humanist or grotesque sans, tabular numerals for resources/coordinates/timers so columns don’t jitter. Tracked capitals for panel headers/labels (FUI grammar), sentence case for briefing/body text. Minimums: see Pitfalls.

**Texture/material.** Matte panel + 1px hairline + subtle top-edge highlight reads “display hardware” at zero cost. Brushed metal, heavy grain, vignette and scanlines are full-screen overdraw on mobile GPUs — use baked into background imagery/menu art, not as live overlays over the board. Godot docs: mobile GPUs struggle with overdraw/tile-based rendering; minimise draw calls/state changes, batch 2D, reuse materials/shaders (https://docs.godotengine.org/en/3.4/tutorials/performance/gpu_optimization.html). One static grain/vignette texture on menus only; none in tactical view.

**Corners/edges.** Chamfer one corner (top-right) on panels/buttons, corner brackets on selection/target/feed frames, tick marks on sliders/timelines, dashed frames for planned/suspected (APP-6). Consistent edge-shape coding per source (XCOM 2 alerts) — friendly square chamfer, hostile notched/diamond accent, neutral plain.

**Icons.** Two families, one stroke weight: (a) APP-6-derived unit symbols, (b) silhouette unit/vehicle icons for cards/hangar (WARNO toggle logic). UI icons bold, simple, recognisable small; test at 16–24px. Always icon + label for primary actions on touch (no hover to rescue meaning).

**Imagery direction.** Photography/illustration hybrid: desaturated, high-contrast, blue-grey graded stills of modern hardware, ISR/drone top-down, map-table/briefing-room environments, faction personnel in near-future kit (plate carriers, comms, tablets — today’s kit, cleaner). Illustration for leaders/commanders (Civ VI personality, HOI4 portrait anchor) and unit cards. Every utilitarian screen gets one image: settings = comms room, load = operations board, codex = hangar. Broken Arrow’s hangar and XCOM’s staffed rooms prove imagery *is* the menu.

**Motion.** Instruments don’t bounce: 120–200ms snaps/fades/slides, staggered panel build on menu entry, slow ambient only (map pan drift, feed timestamp, radar sweep on minimap, blinking status LED ≤3 flashes/sec). Button feedback within ~100–150ms; transitions reinforce, not distract; prefer alpha+translation over blur on low-end devices (https://androidexperto.com/best-video-game-menus/; https://abratabia.com/game-ui-design/game-menus.php). Advance Wars menu transitions are praised precisely because they’re quick and characterful. Provide reduce-motion toggle.

**Godot implementation.** One project Theme resource cascading to all controls; StyleBoxFlat for panels/buttons; theme items for colour/font/icon/StyleBox; focus StyleBox as outline overlay (http://docs.godotengine.org/en/latest/tutorials/ui/gui_skinning.html). Semantic colour tokens in theme (friendly/hostile/warning…) so colour-blind palette swap is one override — build token architecture day one (https://guide.coherent-labs.com/polishing/localization--accessibility/accessibility/color-blindness/). Atlas icons/unit sprites, share materials, avoid unique material per node, avoid screen-texture blur/glow shaders on Android.

### 5. Main-menu patterns — and making the player the commander from screen one

Generic best practice: visual backdrop (animated scene/illustration), logo, 3–5 clearly labelled options, primary action dominant, vertical stack scales to mobile, load menu assets first (https://abratabia.com/game-ui-design/game-menus.php); main menus can afford atmosphere because players browse, pause menus must read instantly (https://androidexperto.com/best-video-game-menus/).

Commander-specific patterns from comparables/C2:

- **You are addressed, not marketed to.** XCOM: “Commander” direct address, Bradford briefing. Menu copy in orders/briefing voice: “CONTINUE OPERATION”, “NEW CAMPAIGN — AUTHORISE”, not “Play!”.
- **Your faction is already yours.** HOI4 flag+leader anchor; Art of War 3 faction-select redesign split red/blue with portraits, emblems, unit grids, lore, animated SELECT to make “first impression more striking for new commanders” (https://www.facebook.com/reel/913798698388361/). Even before faction select, default insignia/colour frames the menu; after, it recolours.
- **Situation display composition.** CMO globe, XCOM hologlobe/ant-farm, SD2 map table, real briefing wall + clock strip + status indicator. Menu background is a live COP, not key art alone.
- **Live feeds/ticker.** ISR thumbnail, unit feed, scrolling situation ticker with *your* campaign state (or fictionalised pre-campaign intel). USEUCOM wall consolidates maps/feeds/telemetry; Maven shows detections→kanban.
- **Authority cues.** Classification banner (“UNCLASSIFIED // TRAINING” fictionalised), commander’s intent panel, signature/authority block on Continue (“Authorised: CDR”), decision-point primary button.
- **Staff presence.** One chief-of-staff portrait + one-line briefing (“Morning, Commander. Situation unchanged. 2nd Battalion awaiting orders.”) — cheap text, huge role effect. XCOM 2 staffed rooms / post-mission lineup.
- **Continue as a situation card.** Last operation name, map thumbnail with frontline, turn/date, force state, one alert — not just a save slot. Menu guidance likewise recommends a continue card with last mission+timestamp (https://androidexperto.com/best-video-game-menus/).

### 6. Pitfalls

- **Small phone screens:** touch targets ≥48×48dp Android / 44×44pt iOS, ≥8dp spacing, contrast ≥4.5:1 text <18pt, ≥3:1 large text (https://developers.google.com/youtube/gaming/playables/certification/best_practices_design; https://toziagency.com/blog/mobile-game-ui-art-checklist/). Safe areas/notches, tablet ≠ zoomed phone, 9-slice panels, live text for localisation. HOI4/SD2/Gates of Hell density and Phoenix Point shade-encoding are the failures; Door Kickers overlapping-path editing shows touch needs preview/undo/confirm.
- **Colour-vision:** ~1 in 12 men, ~1 in 200 women; red-green deficiency most common, making red/green friendly/enemy “the single most dangerous design choice”; never encode by colour alone — add shape, icon, pattern, label (https://wizuslabs.com/blog/designing-games-for-colorblind-players/). APP-6 frame shapes already solve affiliation; territory needs hatch/pattern + border + label, health needs segments + numeral, cover needs shield shape + colour (XCOM/CoH lesson).
- **Performance:** overdraw, unique materials, screen-texture effects, realtime lights/shadows, large uncompressed imagery. Bake grain/vignette, atlas, batch, cap menu ambient animation, pause off-screen feeds (Godot GPU optimisation, above).
- **Clichés to avoid:** all-cyan glow, stencil paragraphs, skulls/eagles on everything, “tacticool” gibberish micro-text, fake classified stamps on every panel, lens-flare key art, purple sci-fi gradients, distressed grunge over body text, radio-static transitions between every screen. Also ethical/design cliché: copying real targeting UI labels verbatim — fictionalise.
- **Commander-feeling killers:** generic “Play/Settings/Quit” on key art, colourless minimalism, Office/Windows chrome, spreadsheet results screens, silent menus with no staff/faction/situation, forcing overview withholding (EndWar sitrep), alerts that don’t jump to location.

---

## Recommendations — actionable design language

### A. Design principles (pin these)

1. **Every screen is a room in your HQ.** Menu = briefing wall, grand strategy = map table, tactics = ISR/COP, armoury = hangar, results = after-action board.
2. **Decision points, not noise** (Lattice). One primary decision per screen, visually dominant.
3. **Data is the decoration.** Telemetry shown is real game state; no fake micro-text.
4. **Shape + colour + label, always.** APP-6 logic everywhere.
5. **Grit in imagery, clarity on the board.** Menus/portraits/feeds carry texture; hex/tactical board stays clean.

### B. Palette (starting tokens — test contrast, then lock)

| Token | Hex | Use |
|---|---|---|
| `bg/deep` | `#0B0F14` | App background, letterbox |
| `panel` | `#141B23` | Panels, cards |
| `panel/raised` | `#1C2631` | Raised cards, selected row |
| `hairline` | `#2E3D4D` | 1px borders, grid |
| `text/primary` | `#E8EEF2` | Body, values |
| `text/secondary` | `#9FB0BE` | Labels, metadata |
| `text/disabled` | `#5C6B78` | Disabled (with icon/label change too) |
| `signal/faction` | player faction, default `#3FA7D6` | Insignia, selection, primary action — sparingly |
| `friendly` | `#4DA3FF` | APP-6 friendly frame/fill tint |
| `hostile` | `#E5484D` | Hostile frame, danger |
| `neutral` | `#7FB069` desaturated to `#6E9A6B` on dark | Neutral frame |
| `unknown/warning` | `#E8B33C` | Unknown, caution |
| `positive` | `#3FB97F` | Confirmed, supply OK (always + ✓/label) |
| `map/land` | `#232B26`–`#2E3A30` muted olive-grey | Grand-strategy land base |
| `map/water` | `#12222E` | Water |
| `map/fog` | `#0E141A` + hatch | Un-surveyed |

Faction colours (ownership): choose 6–8 hues separated in lightness as well as hue, each paired with insignia + territory hatch pattern + border style. Never red-vs-green as the only pair in a match; colour-blind token swap (hostile→orange `#E67E22`, positive→blue) via theme override.

### C. Typography

- **Display:** condensed stencil or squared extended sans, caps, tracked +40 — game title, operation names, faction name only. ≥24px.
- **UI/headings:** condensed grotesque (e.g. Big Shoulders / Saira class), caps tracked +60 for panel headers, 13–16px labels.
- **Body/briefing:** clean sans, sentence case, 15–17px phone minimum, line-height 1.35.
- **Data:** same sans with tabular numerals, or mono for coordinates/timestamps/grid refs only.
- Numerals on board (strength, HP segments) bold, outlined/plate-backed.

### D. Panels, buttons, HUD

- Panel: `panel` fill 92–96% opacity over map, 1px `hairline`, top-right chamfer 8px, header strip with tracked-caps label + small faction tick, corner brackets only on focused/feed/target frames.
- Primary button: faction signal fill, dark text or white with contrast check, chamfer, icon+label, ≥52px tall phone. Secondary: raised panel + hairline. Destructive: hostile outline + label, confirm step.
- States distinct: default / pressed (fill shift + 1px inset) / selected (signal bar left + brackets) / disabled (desaturated + lock/label, not just grey).
- HUD edge-docked, centre board clear: top situation strip (faction insignia, turn/date, resources tabular, alert), bottom command bar (context actions centre, End Turn/Commit far right dominant), left/right drawers on tablet/PC, bottom sheet on phone. Objectives stacked above End Turn.
- Alerts: edge-shape + colour + icon + text, tap jumps camera to location (CMO log lesson). Feed/log bottom, categorised (Contact / Logistics / Command).

### E. Icons & map treatment

- Grand strategy: simplified APP-6 counters (frame shape = affiliation, icon = type, echelon dots/bars, strength numeral), dashed = last-known/planned, frontline/zone overlay with hatch, installation colour+silhouette coding (Civ VI), map layers toggle: Schematic / Terrain / Satellite-style (CMO) — schematic default for readability.
- Tactical: top-down silhouettes with dark outline (Advance Wars lesson), unit flag = APP-6 frame chip + segmented HP + status icons, telegraphed enemy intent arrows/tiles + numbered order (Into the Breach), cover shield icon full/half/flanked (XCOM), movement radius + path preview + confirm/undo (touch).
- Icon style: 2px stroke, filled silhouettes for units, line icons for UI, one atlas.

### F. Imagery

- One graded image per screen: menu COP, faction portraits (illustrated, near-future kit), unit/vehicle cards (3/4 silhouette render/illustration on dark hangar backdrop), ISR feed stills with timestamp/grid burn-in, briefing-room/map-table environment for settings/load/codex.
- Grade: desaturate −30%, blue-grey shadows, warm practical highlights, grain baked in. No lens flare, no purple.
- Dynamic: slow pan/zoom (Ken Burns 20–30s), feed thumbnails crossfade, ticker updates, frontline on continue-card reflects save. All pausable, reduce-motion off switch, static fallback.

### G. Motion

- Entry: panels build staggered 40ms, 160ms ease-out slide/fade. Selection: brackets snap in 120ms. Order issued: unit flag pulse once + acknowledgement tick in feed (“2 PLT: WILCO”). End Turn: situation strip sweeps, ticker updates. Ambient: clock, LED, minimap sweep only. No bounce, no blur transitions on Android.

### H. Main menu — concrete composition (commander from first screen)

**Layout (landscape; portrait stacks same blocks):**

```
┌──────────────────────────────────────────────────────────────┐
│ [INSIGNIA] FACTION NAME        UNCLASSIFIED // COMMAND NET   │  ← status strip
│ SITUATION DISPLAY — THEATRE MAP        14:32Z  TURN 12       │     clock strip
├──────────────────────────────────┬───────────────────────────┤
│                                  │  CHIEF OF STAFF           │
│   LIVE COP MAP (slow drift)      │  [portrait] “Morning,     │
│   frontline, APP-6 counters,     │   Commander. 2nd Bn       │
│   sensor cones, range rings      │   awaiting orders.”       │
│                                  ├───────────────────────────┤
│   [ISR FEED thumb  F6  14:31Z]   │  CONTINUE OPERATION       │
│                                  │  Op. IRON HARVEST — T12   │
│   GAME TITLE (stencil, large)    │  [map thumb] Force 82% ⚠  │
│   subtitle: faction motto        │  AUTHORISE ▸              │
├──────────────────────────────────┴───────────────────────────┤
│  NEW CAMPAIGN   OPERATIONS   ARMOURY   CODEX   SETTINGS      │  ← command bar
├──────────────────────────────────────────────────────────────┤
│ TICKER: ▸ Contact reported grid F6 ▸ Supply convoy arrived…  │
└──────────────────────────────────────────────────────────────┘
```

Elements checklist:
1. Status/classification strip + Zulu clock + turn/date (briefing-room authenticity).
2. Faction insignia + name + signal colour framing everything; recolours on faction select.
3. Live COP background (your save’s map if present, else fictional theatre) with frontline/counters/cones, slow drift, dimmed behind panels.
4. Chief-of-staff portrait + one-line briefing addressed to “Commander,” changes with save state/alerts.
5. Continue as situation card: operation name, map thumbnail, force/supply state, one alert, primary “AUTHORISE / RESUME COMMAND” button.
6. Title in stencil display type over map table edge, subtitle = faction motto/doctrine line.
7. ISR feed thumbnail with timestamp/grid, crossfading stills.
8. Bottom command bar (not centred list): New Campaign, Operations, Armoury/Hangar, Codex, Settings — icon+label, ≥52px.
9. Situation ticker with real campaign events; tap item → continue/operations.
10. Authority footer microcopy: “Command authority: CDR [player name/callsign]” + version/build as “systems check” line.

Phone portrait: status strip, title, chief-of-staff line, Continue card, command buttons stacked, ticker bottom; COP map as background, feed thumb collapses into Continue card.

### I. Faction identity system

Insignia (simple geometric mark, works 16px), signal colour, motto, leader/commander portrait, doctrine tag, unit silhouette accents (antenna/kit shapes), territory hatch, alert edge-shape. Carry insignia+colour into HUD strip, unit flags, territory borders, loading/briefing screens, results board. Player callsign/name entered once, used in authority blocks and staff address.

### J. Godot / ultra-light checklist

Single Theme + semantic tokens; StyleBoxFlat panels (9-slice textures only where chamfer/bracket needs it); atlased icons/sprites; shared materials; no screen-texture blur/glow, no realtime 2D lights in board view; baked grain/vignette on menu art only; cap background image 2048px, feed thumbs 512px; ambient animation via shader-free transform/opacity; test 360×800 phone, tablet, 1080p/1440p PC scaling with UI scale setting (100/115/130%).

---

## Could not verify / open questions

- Exact current UI states of live-service titles (WARNO, Broken Arrow, HOI4) beyond cited reviews/guides; early WARNO criticism is explicitly pre-patch.
- Regiments and Gates of Hell visual detail beyond review-level description; no designer UI breakdowns found in index.
- Real Lattice/Maven/ATAK-MIL interfaces are not fully public; descriptions rely on vendor/public reporting — fictionalise, do not copy.
- Font licensing for specific named families must be checked before shipping; families named are style classes/examples.
- No live-browser verification was performed; this is design research, not availability/pricing.

## Sources

All read 2026-12-19 via web index (search/fetch). Key sources cited inline above; full list:

- XCOM 2 UI designer: https://jamuidesign.com/xcom-2/
- XCOM Commander / Bradford: https://xcom.fandom.com/wiki/Commander · https://giantbomb.com/wiki/Characters/John_Bradford · https://xcom.fandom.com/wiki/XCOM_Headquarters · http://pc.gamespy.com/pc/xcom-enemy-unknown/1216147p1.html
- Civ VI art director / producer: https://store.steampowered.com/news/posts/?appids=289070&enddate=1468936810 · https://www.pcgamer.com/new-looks-and-classic-gameplay-60-turns-of-civilization-6/ · https://www.pcgamesn.com/civilization-vi/civilization-6s-new-world-order-hes-always-a-dick-but-now-he-might-be-a-dick-somewhere-else · https://hubcityreview.com/2016/10/29/civilization-vi-tells-a-new-tale-of-human-history/
- WARNO: https://www.realityremake.com/articles/warno-review-a-deep-dive-into-cold-war-tactics · https://steamcommunity.com/profiles/76561198207817052/recommended/1611600/ · https://guides-factory.com/guides/warno-interface-and-hud-settings
- Broken Arrow: https://www.ngohq.com/2025/06/23/broken-arrow-review/ · https://roundtablecoop.com/reviews/broken-arrow-review-addictive-but-has-some-rough-edges/ · https://steamcommunity.com/app/1604270/discussions/0/3759978783512661352/?l=russian
- Command: Modern Operations: https://www.wargamer.com/command-modern-operations/review · https://command.matrixgames.com/?cat=126&paged=64 · https://avidwargamer.com/command-modern-operations-review-commanding-from-a-dark-room-max-chee/
- Phoenix Point: https://www.pcgamer.com/phoenix-point-review/ · https://www.cgmagonline.com/review/game/phoenix-point-review/ · https://forums.snapshotgames.com/t/gamepad-control-suggestions-more/15153
- Company of Heroes 3: https://www.wargamer.com/company-of-heroes-3/preview · https://www.empireonline.com/gaming/reviews/company-of-heroes-3/ · https://www.jumpdashroll.com/article/company-of-heroes-3-console-edition-review
- Hearts of Iron IV: https://steamcommunity.com/app/394360/discussions/0/1621724915790479613/ · https://www.nexusmods.com/games/heartsofironiv · https://www.vizzed.com/games/hearts-of-iron-iv-steam-steam-96801-game
- EndWar: https://openweb-ign.cdn.zephr.com/articles/2008/11/04/tom-clancys-endwar-review-3 · https://www.gamesradar.com/tom-clancys-endwar-11/ · https://www.gamespot.com/reviews/tom-clancys-endwar-review/1900-6205359/
- Advance Wars / Wargroove / Into the Breach: https://www.pocket-lint.com/advance-wars-1-2-re-boot-camp-review/ · https://www.inverse.com/gaming/advance-wars-re-boot-camp-review · https://www.destructoid.com/reviews/review-advance-wars-12-re-boot-camp/ · https://www.nintendolife.com/reviews/nintendo-switch/advance-wars-1plus2-re-boot-camp · https://nichegamer.com/reviews/advance-wars-12-re-boot-camp/ · https://www.trustedreviews.com/reviews/wargroove · https://thecsguide.com/games/into-the-breach/
- Steel Division 2 / Regiments / Gates of Hell / Door Kickers: https://www.pcgamer.com/steel-division-2-review/ · https://www.wargamer.com/steel-division-2/review · https://culturedvultures.com/regiments-pc-review/ · https://steamcommunity.com/id/xxadonisxx/recommended/400750 · https://steam-free-games-tw.com/en/game/call-to-arms-gates-of-hell-ostfront-400750 · https://apps.apple.com/sg/app/door-kickers/id975683986 · https://play.google.com/store/apps/details?id=com.khg.doorkickers&gl=do&hl=en
- Mobile strategy: https://bytewirenews.com/best-strategy-games-for-mobile/
- C2 / COP / briefing rooms: https://www.anduril.com/lattice/command-and-control · https://www.usni.org/magazines/proceedings/2012/november/improving-command-and-control-assessing-common-operational · http://www.dodccrp.org/events/12th_ICCRTS/CD/html/papers/116.pdf · https://www.securebine.com/capabilities/av-vtc-command-environments · https://www.rgb.com/resources/case-studies/galileo-video-wall-processor-supports-mission-critical-operations-united
- Palantir/Maven, ATAK: https://hackers.pub/@adfichter@infosec.exchange/019d1fd9-d26a-7b9b-94e9-1f24850e383c/quotes · https://github.com/joshuafuller-labs/target-workspace/blob/HEAD/docs/research/02-commercial-defense-tech.md · https://takhub.de/en/introduction-to-the-android-team-awareness-kit-atak/ · https://chaoskoalas.com/atak/
- APP-6 symbology: https://milmap.nl/military-map-maker/unit-symbols-for-map-makers/ · https://en.wikipedia.org/wiki/NATO_Joint_Military_Symbology
- FUI / near-future: https://stylogeny.com/combinations/fantasy-ui-and-swiss-international/ · https://skillmd.com/skills/izynu/ochrelle-futuristic-hud · https://www.aerosociety.com/news/from-hollywood-to-aerospace/
- Typography: https://pixarts.store/blog/free-stencil-fonts · https://cssauthor.com/free-stencil-fonts/
- Menus / mobile / accessibility: https://abratabia.com/game-ui-design/game-menus.php · https://androidexperto.com/best-video-game-menus/ · https://developers.google.com/youtube/gaming/playables/certification/best_practices_design · https://toziagency.com/blog/mobile-game-ui-art-checklist/ · https://wizuslabs.com/blog/designing-games-for-colorblind-players/ · https://guide.coherent-labs.com/polishing/localization--accessibility/accessibility/color-blindness/
- Faction-select example: https://www.facebook.com/reel/913798698388361/
- Godot: https://docs.godotengine.org/en/3.4/tutorials/performance/gpu_optimization.html · http://docs.godotengine.org/en/latest/tutorials/ui/gui_skinning.html
