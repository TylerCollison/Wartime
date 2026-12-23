# Special Buildings Catalog — Real-World Facilities

Research for Tyler's Godot turn-based strategy game (modern military, Civ-style grand strategy + XCOM-like tactical battles, hex map, single resource: funds).


> **Status 2026-12-23:** Tyler approved the 45 North America facilities
> for the game, with the U.S. Bullion Depository (Fort Knox, Kentucky)
> and Oak Ridge National Laboratory (Tennessee) placed in the Midwest
> (catalogue below lists them under Southeast). Authored data with draft
> effect numbers: `game/data/special_buildings.json`; see
> `docs/design/06-strategic-layer.md`. Other-continent starters remain
> unauthored.

## How this catalog is meant to be used

- **Special buildings are pre-placed, cannot be built, and grant a bonus while controlled.** Every entry below is a specific, real facility actually located in the region it is listed under — not a generic type such as "oil field" or "port."
- **Verification:** each facility's location and real function were checked against a public web search on 2026-12-03. A source URL is given per entry (or per small group). Locations were not guessed. No facility in this catalog is marked unverified.
- **Proposed bonuses are design proposals, not tuned numbers.** Each bonus is grounded in the facility's real function (e.g. an aircraft plant discounts aircraft, a gold depository boosts funds). Final values are left to game tuning.
- **Region boundaries are the draft regions used for this research.** A few borderline facilities are noted where Tyler may want to move them to a neighbouring region (see notes on Fort Knox / Oak Ridge in the Southeast, and the Suez Canal / Aswan High Dam in Africa). The catalog does not settle map boundaries.
- **Name-history notes:** Fort Bragg and Fort Benning were renamed in 2023–2025 and renamed back in March 2025, now honouring different namesakes (Pfc. Roland L. Bragg; Cpl. Fred G. Benning). Use the current names as listed.

## Contents

- North America: Alaska (4) · Western Canada (4) · Eastern Canada (3) · Pacific Northwest (4) · California/Southwest (6) · Great Plains (4) · Midwest (4) · Northeast (4) · Southeast (8) · Mexico/Central America (4) — **45 verified**
- South America (3) · Europe (3) · Africa (3) · Asia (3) · Oceania (3) — **15 verified starters**
- **Total: 60 verified facilities. No North American region has fewer than 2 verified facilities.**

---

# North America

## Alaska (4)

### 1. Joint Base Elmendorf-Richardson
- **Location:** Anchorage, Alaska, USA
- **Real function:** Joint Air Force/Army base; headquarters of Alaskan Command, the Alaskan NORAD Region, and 11th Air Force; air-power projection and Arctic staging.
- **Why iconic/recognizable:** The joint base anchoring U.S. air power in Alaska, next to Alaska's largest city; the NORAD/Arctic-defence association makes it instantly recognisable as "the Alaska air base."
- **Proposed bonus:** Fighter/air units recruited or based in the region cost less, or aircraft gain a movement/range bonus when operating from this region (Arctic staging and airlift hub).
- **Source:** https://en.wikipedia.org/wiki/Joint_Base_Elmendorf%E2%80%93Richardson

### 2. Eielson Air Force Base
- **Location:** ~26 miles southeast of Fairbanks, Alaska, USA
- **Real function:** 354th Fighter Wing; F-35/F-16 fighter operations and Arctic training.
- **Why iconic/recognizable:** The Interior Alaska fighter base, closely associated with F-35 operations and large Arctic training exercises in extreme cold.
- **Proposed bonus:** Fighter units gain a combat or readiness bonus in cold/Arctic hexes, or fighter recruitment is discounted while controlled.
- **Source:** https://en.wikipedia.org/wiki/Eielson_Air_Force_Base

### 3. Valdez Marine Terminal
- **Location:** Valdez, Alaska, USA
- **Real function:** Southern terminus of the ~800-mile Trans-Alaska Pipeline System; crude-oil storage and tanker loading at Port Valdez.
- **Why iconic/recognizable:** The end of the famous Trans-Alaska Pipeline — the place Alaska's North Slope oil reaches the sea. Also widely known from the 1989 Exxon Valdez spill in Prince William Sound.
- **Proposed bonus:** Bonus funds income per turn (oil export revenue) while controlled.
- **Source:** https://en.wikipedia.org/wiki/Alaska_Pipeline

### 4. Fort Wainwright
- **Location:** Fairbanks, Alaska, USA
- **Real function:** U.S. Army installation; home of the 1st Infantry Brigade Combat Team, 11th Airborne Division; Arctic warfare training over more than 1.6 million acres, the largest U.S. military installation by area outside the contiguous United States.
- **Why iconic/recognizable:** The Army's Interior Alaska post, paired with Eielson/Fairbanks, and the home of Arctic airborne infantry ("Arctic Wolves").
- **Proposed bonus:** Infantry units gain a bonus in Arctic/cold terrain, or infantry recruitment is discounted; alternatively, unlock/cheaper Arctic-trained infantry.
- **Source:** https://en.wikipedia.org/wiki/Ft_wainwright

## Western Canada (4)

### 5. CFB Esquimalt
- **Location:** Esquimalt, British Columbia, Canada (adjacent to Victoria, southern Vancouver Island)
- **Real function:** Royal Canadian Navy Pacific Coast naval base; home port of Maritime Forces Pacific; dockyard and fleet maintenance.
- **Why iconic/recognizable:** Canada's Pacific naval headquarters — the west-coast counterpart to Halifax, on the harbour at Victoria.
- **Proposed bonus:** Naval units cost less to recruit or repair faster in the region; naval units gain a bonus while controlled.
- **Source:** https://en.wikipedia.org/wiki/CFB_Esquimalt

### 6. CFB Cold Lake
- **Location:** Cold Lake, Alberta, Canada
- **Real function:** Royal Canadian Air Force fighter base; 4 Wing; CF-18 Hornet fighter training and the Cold Lake Air Weapons Range.
- **Why iconic/recognizable:** Canada's main fighter-training base and its large weapons range, home of the Maple Flag exercise; the name is synonymous with Canadian fighter aviation.
- **Proposed bonus:** Fighter units gain a combat bonus, or fighter training/research is cheaper (weapons-range live-fire training).
- **Source:** https://en.wikipedia.org/wiki/CFB_Cold_Lake

### 7. Port of Vancouver
- **Location:** Vancouver, British Columbia, Canada (Metro Vancouver: Burrard Inlet, Fraser River, Roberts Bank)
- **Real function:** Largest port in Canada; cargo/trade gateway managed by the Vancouver Fraser Port Authority, connecting Canada with 170+ economies.
- **Why iconic/recognizable:** Canada's largest port and the Pacific Northwest's dominant container/bulk gateway — the port every Canadian trade map centres on.
- **Proposed bonus:** Bonus funds income per turn (trade throughput); or reduced cost for moving/supplying units through the region.
- **Source:** https://www.portvancouver.com/about

### 8. Syncrude Mildred Lake (Syncrude oil-sands operation)
- **Location:** ~40 km north of Fort McMurray, Alberta, Canada
- **Real function:** Oil-sands mining; bitumen extraction and upgrading to synthetic crude oil.
- **Why iconic/recognizable:** One of the flagship Athabasca oil-sands operations — the vast open-pit mines north of Fort McMurray are among the most photographed industrial sites in Canada.
- **Proposed bonus:** Bonus funds income per turn (oil-sands production).
- **Sources:** https://en.wikipedia.org/wiki/Syncrude; https://open.alberta.ca/dataset/f98a9343-596f-4dd9-b865-3a082dd77b4d/resource/0042444c-ad4d-48fc-9a2b-2dd7535b291c/download/mlx-v1-attach2-public-disclosure.pdf

## Eastern Canada (3)

### 9. CFB Halifax
- **Location:** Halifax, Nova Scotia, Canada
- **Real function:** Canada's east-coast naval base; home port of the Atlantic fleet / Maritime Forces Atlantic; dockyard and fleet maintenance (HMC Dockyard Halifax).
- **Why iconic/recognizable:** Canada's Atlantic naval headquarters on Halifax Harbour, one of the world's great natural harbours, with a naval history running back centuries.
- **Proposed bonus:** Naval units cost less to recruit or repair faster in the region; naval units gain a bonus while controlled.
- **Source:** https://www.globalmilitary.net/naval_bases/cfb-halifax/

### 10. CFB Trenton
- **Location:** Quinte West, Ontario, Canada (~175 km east of Toronto)
- **Real function:** Canada's largest Air Force base; hub for air transport operations; 8 Wing.
- **Why iconic/recognizable:** The RCAF's air-mobility hub — the base Canadian transport aircraft, search-and-rescue, and overseas deployments stage from.
- **Proposed bonus:** Airlift/transport range or capacity bonus — units redeploy farther or cheaper; or air units gain a movement bonus.
- **Source:** https://en.wikipedia.org/wiki/CFB_Trenton

### 11. CFB Bagotville
- **Location:** Saguenay (Bagotville), Quebec, Canada
- **Real function:** RCAF fighter base; 3 Wing; CF-18 Hornet squadrons; one of two Canadian CF-18 bases.
- **Why iconic/recognizable:** The French-Canadian fighter base guarding Canada's northeast approaches; the other half of Canada's fighter pair with Cold Lake.
- **Proposed bonus:** Fighter units gain a combat or interception bonus in the region.
- **Source:** https://en.wikipedia.org/wiki/CFB_Bagotville

## Pacific Northwest (4)

### 12. Boeing Everett Factory (Everett Production Facility)
- **Location:** Everett, Washington, USA
- **Real function:** Airplane assembly; largest building in the world by volume; built the 747, 767, 777, and 787.
- **Why iconic/recognizable:** The giant factory where the 747 ("Queen of the Skies") was built — famous for its sheer scale, visible from miles away.
- **Proposed bonus:** Aircraft recruitment cost discount, or faster aircraft production (assembly-line scale).
- **Source:** https://en.wikipedia.org/wiki/Boeing_Everett_Factory

### 13. Naval Base Kitsap (Bangor / Bremerton)
- **Location:** Kitsap Peninsula, Washington, USA, near Bremerton
- **Real function:** Merged Naval Station Bremerton + Naval Submarine Base Bangor; Trident ballistic-missile submarine base and Strategic Weapons Facility Pacific; nuclear shipyard/dry dock (Puget Sound Naval Shipyard).
- **Why iconic/recognizable:** The Pacific Trident submarine base — the home of the sea-based nuclear deterrent on the West Coast, paired with the historic Bremerton shipyard.
- **Proposed bonus:** Submarine/naval units gain a bonus, or naval repair is faster/cheaper; if the game models strategic weapons, a deterrence-related bonus.
- **Source:** https://en.wikipedia.org/wiki/Naval_Base_Kitsap

### 14. Grand Coulee Dam
- **Location:** Grant and Okanogan counties, Washington, USA, on the Columbia River
- **Real function:** Concrete gravity dam; hydroelectric power (the largest U.S. power station by nameplate capacity in the search result) and irrigation for the Columbia Basin.
- **Why iconic/recognizable:** One of the great New Deal dams, a Columbia River landmark on the scale of Hoover Dam; its name is shorthand for Pacific Northwest hydropower.
- **Proposed bonus:** Bonus funds income per turn (power generation), or reduced upkeep costs for buildings/units in the region (cheap power).
- **Source:** https://en.m.wikipedia.org/wiki/Grand_Coulee_Dam

### 15. Joint Base Lewis-McChord (JBLM)
- **Location:** Near Lakewood/Tacoma, Washington, USA (9.1 miles south-southwest of Tacoma)
- **Real function:** Joint Army/Air Force base; I Corps, 62nd Airlift Wing, 1st Special Forces Group; the only Army power-projection base west of the Rockies in the continental U.S.
- **Why iconic/recognizable:** The Pacific Northwest's premier joint Army/Air Force power-projection base, home of I Corps and special forces.
- **Proposed bonus:** Ground units deploy/redeploy faster or cheaper; or special-forces-type units gain a bonus.
- **Source:** https://en.wikipedia.org/wiki/Joint_Base_Lewis%E2%80%93McChord

## California / Southwest (6)

### 16. Naval Base San Diego
- **Location:** San Diego, California, USA, on San Diego Bay
- **Real function:** Principal homeport of the Pacific Fleet's surface ships; largest West Coast naval base.
- **Why iconic/recognizable:** The U.S. Navy's main West Coast homeport — the skyline of warships in San Diego Bay is one of the most familiar naval images in America.
- **Proposed bonus:** Naval units cost less to recruit or repair faster; naval units gain a bonus while controlled.
- **Source:** https://en.wikipedia.org/wiki/Naval_Base_San_Diego?oldid=751197057

### 17. Hoover Dam
- **Location:** Clark County, Nevada / Mohave County, Arizona, USA, Black Canyon of the Colorado River near Boulder City, Nevada
- **Real function:** Concrete arch-gravity dam; hydroelectric power, water storage, and irrigation.
- **Why iconic/recognizable:** The Depression-era engineering icon of the Southwest — the dam on the Nevada–Arizona line that every American recognises by silhouette.
- **Proposed bonus:** Bonus funds income per turn (power/water), or reduced upkeep costs in the region.
- **Source:** https://en.wikipedia.org/wiki/Hoover_Dam

### 18. Edwards Air Force Base
- **Location:** Kern County (with parts in Los Angeles/San Bernardino counties), California, USA, near Lancaster, in the Mojave Desert
- **Real function:** Air Force Test Center, Test Pilot School, NASA Armstrong Flight Research Center; flight test and evaluation; the sound barrier was broken there.
- **Why iconic/recognizable:** The legendary Mojave flight-test base — Chuck Yeager, the X-planes, the Space Shuttle landings. The name means experimental aviation.
- **Proposed bonus:** Aircraft research/loadout unlocks are cheaper or faster (test-and-evaluation expertise), or aircraft gain a performance bonus.
- **Source:** https://installations.militaryonesource.mil/in-depth-overview/edwards-afb

### 19. Los Alamos National Laboratory
- **Location:** Los Alamos, New Mexico, USA, northwest of Santa Fe
- **Real function:** U.S. Department of Energy research laboratory; central role in developing the first atomic bomb as Project Y under the Manhattan Project; now broad national-security science.
- **Why iconic/recognizable:** The birthplace of the atomic bomb — "the Hill," the most famous secret laboratory in history.
- **Proposed bonus:** Research/tech unlocks cheaper or faster; if the game models advanced weapons, a bonus toward the most advanced weapon research.
- **Source:** https://www.britannica.com/topic/Los-Alamos-National-Laboratory

### 20. White Sands Missile Range
- **Location:** Southern New Mexico, USA (Doña Ana, Otero, Socorro, Sierra, and Lincoln counties; between Las Cruces and Alamogordo)
- **Real function:** Largest U.S. military installation by area in the search result (~3,200 sq mi); Army missile testing range; Trinity test site (first atomic detonation) at its northern end.
- **Why iconic/recognizable:** The desert range where the first atomic bomb was tested and where U.S. missiles have been proven ever since.
- **Proposed bonus:** Artillery/missile units gain a range or accuracy bonus, or missile-related research is cheaper (test-range expertise).
- **Source:** https://en.wikipedia.org/wiki/White_Sands_Proving_Grounds

### 21. Nellis Air Force Base
- **Location:** Las Vegas (Clark County), Nevada, USA
- **Real function:** Advanced air-combat training; home of Exercise Red Flag and the Nevada Test and Training Range; USAF Warfare Center.
- **Why iconic/recognizable:** "Red Flag" — the world's premier large-force air-combat exercise, flown over the Nevada desert; the base is synonymous with elite air training.
- **Proposed bonus:** Fighter/air units gain a combat bonus (Red Flag training), or air units earn experience/veteran status faster.
- **Source:** https://en.wikipedia.org/wiki/Nellis_Air_Force_Base

## Great Plains (4)

### 22. Offutt Air Force Base
- **Location:** South of Omaha, adjacent to Bellevue, Sarpy County, Nebraska, USA
- **Real function:** Headquarters of U.S. Strategic Command (USSTRATCOM); 55th Wing; former Strategic Air Command headquarters.
- **Why iconic/recognizable:** The Cold War's command centre — SAC HQ, and now the headquarters of the U.S. nuclear command. The name carries strategic-command weight.
- **Proposed bonus:** Command-and-control bonus — e.g. improved fog-of-war visibility/reconnaissance in the region, or a bonus to strategic-level actions.
- **Source:** https://en.wikipedia.org/wiki/Offutt_Air_Force_Base,_Nebraska

### 23. Minot Air Force Base
- **Location:** Ward County, North Dakota, USA, 13 miles north of Minot
- **Real function:** Only dual-wing nuclear-capable base in the search result; 5th Bomb Wing B-52H bombers and 91st Missile Wing Minuteman III ICBMs.
- **Why iconic/recognizable:** The base that holds both legs of the land/air nuclear triad in one place — B-52s and ICBM fields on the northern Plains.
- **Proposed bonus:** Bomber and/or missile units gain a bonus; if strategic weapons are modelled, a deterrence-related bonus.
- **Sources:** https://www.minot.af.mil/About-Us/Fact-Sheets/Display/Article/264277/minot-air-force-base/; https://en.wikipedia.org/wiki/Minot_Air_Force_Base,_North_Dakota

### 24. Tinker Air Force Base (Oklahoma City Air Logistics Complex)
- **Location:** Oklahoma City, Oklahoma, USA (adjacent to Del City / Midwest City)
- **Real function:** Air Force Materiel Command depot; Oklahoma City Air Logistics Complex; aircraft, engine, and missile maintenance, repair, and overhaul (B-1, B-52, KC-135, E-3, E-6, engines).
- **Why iconic/recognizable:** The Air Force's giant depot — the industrial heart that keeps bombers and tankers flying; Building 3001 is one of the largest industrial buildings in the U.S.
- **Proposed bonus:** Aircraft repair/maintenance cheaper or faster; aircraft upkeep costs reduced in the region.
- **Source:** https://www.tinker.af.mil/About-Tinker/Fact-Sheets/Display/Article/384764/oklahoma-city-air-logistics-complex/

### 25. Fort Riley
- **Location:** Between Junction City and Manhattan, Geary/Riley counties, Kansas, USA
- **Real function:** Home of the 1st Infantry Division ("Big Red One"); large training areas on the Kansas prairie.
- **Why iconic/recognizable:** The Big Red One's home — one of the Army's most storied divisions, and the best-known Army post on the Great Plains.
- **Proposed bonus:** Infantry units gain a combat or training bonus, or infantry recruitment is discounted.
- **Source:** https://home.army.mil/riley/about

## Midwest (4)

### 26. Wright-Patterson Air Force Base
- **Location:** Just east of Dayton, Greene/Montgomery counties, Ohio, USA
- **Real function:** Headquarters of Air Force Materiel Command; research, development, acquisition, and logistics; Air Force Research Laboratory; National Museum of the U.S. Air Force on site.
- **Why iconic/recognizable:** The Air Force's research-and-acquisition headquarters, in the city where the Wright brothers built the first airplane — and home of the national Air Force museum.
- **Proposed bonus:** Research/loadout unlocks cheaper or faster; aircraft acquisition discounted.
- **Source:** https://en.wikipedia.org/wiki/Wright-Patterson_Air_Force_Base

### 27. Rock Island Arsenal
- **Location:** Arsenal Island, Mississippi River, Rock Island, Illinois, USA (between Davenport, Iowa, and Rock Island, Illinois)
- **Real function:** Largest government-owned weapons-manufacturing arsenal in the U.S. in the search result; only active U.S. Army foundry; artillery, gun mounts, small arms, M198/M119 howitzers, M1 Abrams gun mount.
- **Why iconic/recognizable:** The island arsenal in the Mississippi — the Army's historic weapons factory, making guns and artillery since the 19th century.
- **Proposed bonus:** Ground-weapon/vehicle units (especially artillery and armour) cost less to recruit; weapon loadout research cheaper.
- **Sources:** https://home.army.mil/ria/about/visitor-information; https://tacom.army.mil/tacom-oib-pages/riajmtc-oib

### 28. Scott Air Force Base
- **Location:** St. Clair County, Illinois, USA, near Belleville/O'Fallon, ~17 miles east-southeast of downtown St. Louis
- **Real function:** Headquarters of Air Mobility Command and U.S. Transportation Command; global air mobility/logistics command and control.
- **Why iconic/recognizable:** The headquarters that runs global U.S. military airlift and transport — the logistics brain beside St. Louis.
- **Proposed bonus:** Airlift/transport range or capacity bonus — units redeploy farther or cheaper across the map.
- **Source:** https://en.wikipedia.org/wiki/Scott_Air_Force_Base

### 29. Whiteman Air Force Base
- **Location:** Just south of Knob Noster, Johnson County, Missouri, USA
- **Real function:** Home of all operational B-2 Spirit stealth bombers (509th Bomb Wing); sole operational B-2 base.
- **Why iconic/recognizable:** The only home of the B-2 stealth bomber — the bat-winged bomber's base in rural Missouri is a modern-military landmark.
- **Proposed bonus:** Bomber units gain a bonus (stealth/range), or bomber recruitment is discounted; if stealth is modelled, a stealth bonus.
- **Source:** https://en.wikipedia.org/wiki/Whiteman_Air_Force_Base

## Northeast (4)

### 30. United States Military Academy at West Point
- **Location:** West Point, Orange County, New York, USA, on the Hudson River ~50 miles north of New York City
- **Real function:** Officer training academy; oldest continuously occupied regular Army post in the U.S.
- **Why iconic/recognizable:** "West Point" — the academy every American knows, overlooking the Hudson where the Revolutionary War chain blocked the river.
- **Proposed bonus:** Units gain experience/veteran status faster (officer training), or a leadership/command bonus for ground forces.
- **Source:** https://en.wikipedia.org/wiki/United_States_Military_Academy_grounds_and_facilities

### 31. Portsmouth Naval Shipyard
- **Location:** Seavey's Island, Kittery, Maine, USA (bordering Portsmouth, New Hampshire, across the Piscataqua River)
- **Real function:** U.S. Navy's oldest continuously operating shipyard (1800); overhaul, repair, and modernisation of nuclear attack submarines.
- **Why iconic/recognizable:** The Navy's oldest shipyard, and the yard that keeps the attack-submarine fleet running; also famous as the site of the 1905 Portsmouth Treaty ending the Russo-Japanese War.
- **Proposed bonus:** Submarine/naval repair faster or cheaper; submarine units gain a bonus.
- **Sources:** https://www.navsea.navy.mil/Home/Shipyards/Portsmouth/About-Us/; https://en.wikipedia.org/wiki/Portsmouth_Navy_Yard

### 32. Picatinny Arsenal
- **Location:** Jefferson/Rockaway Townships, Morris County, New Jersey, USA
- **Real function:** Army armaments research and manufacturing; developed the Picatinny rail; Army centre of expertise for small-arms ammunition; guns and ammunition R&D.
- **Why iconic/recognizable:** The name behind the Picatinny rail found on rifles worldwide — the arsenal whose accessory rail became the global standard.
- **Proposed bonus:** Weapon/attachment loadout research cheaper or faster; infantry weapon upgrades discounted.
- **Source:** https://en.wikipedia.org/wiki/Picatinny_Arsenal

### 33. Naval Submarine Base New London
- **Location:** Groton, Connecticut, USA, on the Thames River across from New London
- **Real function:** Primary U.S. Navy East Coast submarine base; Naval Submarine School; neighbour to the General Dynamics Electric Boat submarine construction yard; USS Nautilus home port/museum.
- **Why iconic/recognizable:** "Submarine Capital of the World" — the home of the Submarine School, the first nuclear submarine (Nautilus), and the yard that builds U.S. submarines.
- **Proposed bonus:** Submarine units gain a bonus, or submarine recruitment/training is discounted.
- **Source:** https://en.wikipedia.org/wiki/Naval_Submarine_Base_New_London

## Southeast (8)

### 34. Fort Bragg
- **Location:** Near Fayetteville, Cumberland/Hoke counties, North Carolina, USA
- **Real function:** Among the largest military bases in the world by population; XVIII Airborne Corps and U.S. Army Special Operations Command headquarters; 1st Special Forces Command and 75th Ranger Regiment oversight.
- **Why iconic/recognizable:** The home of the Airborne and Special Forces — "Fort Bragg" is the name most Americans associate with paratroopers and Green Berets. Renamed Fort Liberty 2023–2025, renamed back to Fort Bragg in March 2025, now honouring Pfc. Roland L. Bragg.
- **Proposed bonus:** Airborne/special-forces-type units gain a bonus, or such units are cheaper to recruit; airborne deployment range bonus.
- **Sources:** https://en.wikipedia.org/wiki/Fort_Liberty; https://www.army.mil/article-amp/283622/fort_liberty_becomes_fort_bragg_renamed_for_battle_of_bulge_hero

### 35. Naval Station Norfolk
- **Location:** Norfolk, Virginia, USA, Sewell's Point, Hampton Roads
- **Real function:** World's largest naval station; headquarters/home port of Fleet Forces Command; ~75 ships, 14 piers.
- **Why iconic/recognizable:** The world's largest naval station — the massed carriers and warships of Hampton Roads are the defining image of U.S. sea power.
- **Proposed bonus:** Naval units cost less to recruit or repair faster; naval units gain a bonus while controlled.
- **Source:** https://en.wikipedia.org/wiki/Naval_Station_Norfolk

### 36. Kennedy Space Center
- **Location:** Merritt Island, Florida, USA (Brevard County, near Cape Canaveral)
- **Real function:** NASA's primary launch centre for human spaceflight; Launch Complex 39; Apollo, Shuttle, and Artemis launches.
- **Why iconic/recognizable:** The launch site of Apollo 11 and every Space Shuttle — "Cape Canaveral" launches are a fixture of American culture.
- **Proposed bonus:** Satellite/reconnaissance bonus — improved fog-of-war visibility (space-based observation); or a prestige/funds bonus. (If the game has no space layer, treat as a high-value prestige/research site.)
- **Sources:** https://britannica.com/place/kennedy-space-center; https://www.nasa.gov/kennedy/launch-services-program/launch-services-program-launch-sites

### 37. Fort Benning
- **Location:** Columbus, Georgia, USA (Georgia/Alabama border; Chattahoochee/Muscogee counties, GA, and Russell County, AL)
- **Real function:** Home of the Army Maneuver Center of Excellence; Infantry and Armor Schools; Airborne/Ranger training.
- **Why iconic/recognizable:** The home of the Infantry — where generations of infantrymen, paratroopers, and Rangers trained. Named Fort Moore 2023–2025, renamed back to Fort Benning in March 2025, now honouring Cpl. Fred G. Benning.
- **Proposed bonus:** Infantry/armour units gain a combat or training bonus; infantry recruitment discounted.
- **Source:** https://en.wikipedia.org/wiki/Fort_Benning

### 38. Redstone Arsenal / George C. Marshall Space Flight Center
- **Location:** Madison County, Alabama, USA, adjacent to Huntsville
- **Real function:** Army missile and rocket centre; NASA's Marshall Space Flight Center is situated on Redstone Arsenal (rocketry and spacecraft propulsion research; Saturn V development).
- **Why iconic/recognizable:** "Rocket City" — where Wernher von Braun's team built the rockets that took America to the Moon, and still the Army's missile heartland.
- **Proposed bonus:** Missile/artillery units gain a range or accuracy bonus, or missile research is cheaper.
- **Sources:** https://en.wikipedia.org/wiki/Redstone_Arsenal; https://en.wikipedia.org/wiki/George_C._Marshall_Space_Flight_Center

### 39. Eglin Air Force Base
- **Location:** Near Valparaiso/Fort Walton Beach, Okaloosa County, Florida, USA (Florida Panhandle)
- **Real function:** Largest Air Force base by land area in the search result (~463,128 acres / 724 sq mi); premier weapons development/test complex for air-delivered weapons; 96th Test Wing.
- **Why iconic/recognizable:** The Air Force's giant weapons-test range on the Gulf Coast — where air-delivered munitions are proven.
- **Proposed bonus:** Air-delivered weapon research cheaper, or aircraft weapon loadouts gain a bonus (damage/effectiveness).
- **Source:** https://home.nps.gov/articles/eglin-field-historic-district.htm

### 40. United States Bullion Depository ("Fort Knox")
- **Location:** Fort Knox, Kentucky, USA
- **Real function:** U.S. Treasury gold vault; stores a large portion of U.S. gold reserves (~147.3 million troy ounces as stated in sources observed 2026-12-03).
- **Why iconic/recognizable:** "Fort Knox" is the universal byword for an impregnable vault — the gold depository everyone has heard of, even if few could place it on a map.
- **Proposed bonus:** Bonus funds income per turn (gold reserves), or a funds stockpile bonus.
- **Note:** This is the vault adjacent to the Army post of Fort Knox, not the post itself. Kentucky/Tennessee sit on the Midwest/Southeast boundary in the draft regions; listed here under Southeast — move if Tyler's region boundary puts Kentucky in the Midwest.
- **Sources:** https://en.wikipedia.org/wiki/United_States_Bullion_Depository; https://www.usmint.gov/about/tours-and-locations/fort-knox

### 41. Oak Ridge National Laboratory (Oak Ridge Reservation)
- **Location:** Oak Ridge, Anderson/Roane counties, Tennessee, USA, ~20 miles west of Knoxville
- **Real function:** Manhattan Project uranium-enrichment site (K-25, Y-12, X-10); now a U.S. Department of Energy national laboratory, with the Y-12 National Security Complex.
- **Why iconic/recognizable:** The "Secret City" of the Manhattan Project — built from nothing in wartime to enrich the uranium for the first atomic bomb.
- **Proposed bonus:** Research/tech unlocks cheaper or faster; advanced-weapon research bonus.
- **Note:** Tennessee sits on the Midwest/Southeast boundary in the draft regions; listed here under Southeast — move if Tyler's region boundary puts Tennessee in the Midwest.
- **Sources:** https://www.nps.gov/articles/000/manhattan-project-site-selection.htm; https://www.nps.gov/mapr/about-oak-ridge.htm

## Mexico / Central America (4)

### 42. Miraflores Locks (Panama Canal)
- **Location:** Panama City / La Chorrera district, Panamá Province, Panama (Pacific side of the Panama Canal)
- **Real function:** Two-chamber lock station of the Panama Canal; lifts/lowers ships 54 ft (16.5 m) between the Pacific entrance (Port of Balboa) and Miraflores Lake; gravity-fed, with electric "mule" locomotives guiding ships.
- **Why iconic/recognizable:** The most visited, most photographed part of the Panama Canal — the locks with a visitor centre where the public watches giant ships rise and fall. The canal itself is one of the world's defining engineering works.
- **Proposed bonus:** Bonus funds income per turn (canal transit tolls/trade), or a movement bonus for naval/shipping movement through the region (the interoceanic shortcut).
- **Source:** https://en.wikipedia.org/wiki/Miraflores_(Panama)

### 43. Olmeca Refinery (Dos Bocas Refinery)
- **Location:** Paraíso (Dos Bocas port), Tabasco, Mexico, on the Gulf Coast
- **Real function:** Pemex state oil refinery; crude processing (340,000 barrels/day design capacity), producing petrol and ultra-low-sulphur diesel, aimed at reducing Mexico's fuel-import dependence.
- **Why iconic/recognizable:** Mexico's newest and largest refinery, a flagship national project — the "Dos Bocas" name is widely known in Mexico.
- **Proposed bonus:** Bonus funds income per turn (refined-fuel production), or reduced vehicle upkeep/fuel costs in the region.
- **Source:** https://oilprice.com/Latest-Energy-News/World-News/Pemexs-Olmeca-Refinery-to-Begin-Crude-Oil-Processing-by-Mid-Year.html

### 44. Santa Lucía Air Force Base / Felipe Ángeles International Airport (AIFA)
- **Location:** Santa Lucía, Zumpango, State of Mexico, Mexico (~35 km north of Mexico City)
- **Real function:** Mexican Air Force Base No. 1 (main Air Force base since 1952; reconnaissance, transport, and combat wings) sharing the site with the Felipe Ángeles International Airport, opened for civilian use in 2022 and operated by SEDENA.
- **Why iconic/recognizable:** Mexico's principal military air base, now also its newest major airport — built by military engineers on the old Santa Lucía base, a nationally debated flagship project.
- **Proposed bonus:** Air units gain a movement/range bonus (airlift hub for the Mexico City region), or air recruitment is discounted.
- **Source:** https://en.wikipedia.org/wiki/Mexico_City_Santa_Luc%C3%ADa_Airport

### 45. Soto Cano Air Base (Palmerola)
- **Location:** Comayagua, Honduras (5 mi / 8 km south of Comayagua, ~60 mi from Tegucigalpa)
- **Real function:** Honduran military base and home of the Honduran Air Force Academy; headquarters of the U.S. military's Joint Task Force Bravo (JTF-B), launching humanitarian-aid and security missions across Central America.
- **Why iconic/recognizable:** The best-known U.S. military foothold in Central America — "Palmerola" has been the regional hub since the 1980s.
- **Proposed bonus:** Airlift/humanitarian-logistics bonus — units redeploy farther/cheaper in Central America; or air units gain a range bonus.
- **Source:** https://en.wikipedia.org/wiki/Soto_Cano_Air_Base

---

# Other Continents — Starter Examples

These are starter examples only (2–3 per continent), verified the same way as the North American entries. North America remains the priority; expand these regions in a later pass if Tyler wants full coverage.

## South America (3)

### 46. Itaipu Dam
- **Location:** Foz do Iguaçu, Paraná, Brazil / Hernandarias, Alto Paraná, Paraguay (Paraná River border)
- **Real function:** Binational hydroelectric dam on the Paraná River; ~14,000 MW installed capacity, one of the world's largest hydroelectric plants; supplies a large share of Paraguay's electricity and a significant share of Brazil's.
- **Why iconic/recognizable:** One of the great dams of the world, jointly owned by two nations — a binational landmark straddling the Brazil–Paraguay border.
- **Proposed bonus:** Bonus funds income per turn (power generation), or reduced upkeep costs in the region. Note: as a border facility, it could sit on either side of a Brazil/Paraguay map boundary — assign to whichever region holds the dam hex.
- **Source:** https://en.wikipedia.org/wiki/Itaipu_Dam

### 47. Alcântara Space Center (formerly Alcântara Launch Center)
- **Location:** Alcântara, Maranhão, Brazil (northern Atlantic coast)
- **Real function:** Spaceport and launching facility of the Brazilian Space Agency; sounding-rocket and satellite launches; the closest launching base to the equator.
- **Why iconic/recognizable:** Brazil's equatorial spaceport — its near-equatorial latitude is its famous selling point for launches.
- **Proposed bonus:** Satellite/reconnaissance bonus — improved fog-of-war visibility; or research bonus (space programme).
- **Source:** https://en.wikipedia.org/wiki/Alc%C3%A2ntara_Space_Center

### 48. Escondida Mine
- **Location:** Antofagasta Region, Chile (Atacama Desert, ~170 km southeast of Antofagasta, at ~3,100 m elevation)
- **Real function:** Large open-pit copper (and gold) mine; for decades one of the world's most productive copper mines and the largest copper mine in the world by capacity (~1.4 million tonnes/year).
- **Why iconic/recognizable:** The world's biggest copper mine, in the driest desert on Earth — the "hidden" (escondida) orebody that became Chile's economic engine.
- **Proposed bonus:** Bonus funds income per turn (copper production).
- **Source:** https://en.wikipedia.org/wiki/Escondida

## Europe (3)

### 49. Ramstein Air Base
- **Location:** Near Ramstein-Miesenbach / Kaiserslautern, Rhineland-Palatinate, Germany
- **Real function:** U.S. Air Force installation; headquarters of U.S. Air Forces in Europe – Air Forces Africa (USAFE-AFAFRICA) and NATO Allied Air Command; airlift hub (86th Airlift Wing, C-130J) and European air-power command node.
- **Why iconic/recognizable:** The centre of American air power in Europe — the best-known U.S. base on the continent, and the hub of the Kaiserslautern Military Community.
- **Proposed bonus:** Air units gain a command/range bonus; airlift redeployment farther/cheaper; or air recruitment discounted.
- **Source:** https://en.wikipedia.org/wiki/Ramstein_Air_Base

### 50. Port of Rotterdam
- **Location:** Rotterdam, South Holland, Netherlands (Rhine–Meuse–Scheldt delta)
- **Real function:** Largest seaport in Europe and the world's largest seaport outside Asia; container, bulk, and energy gateway serving ~450 million consumers.
- **Why iconic/recognizable:** Europe's largest port — the gateway port every European trade map centres on, with the Maasvlakte terminals built out into the North Sea.
- **Proposed bonus:** Bonus funds income per turn (trade throughput).
- **Source:** https://en.wikipedia.org/wiki/Port_of_Rotterdam

### 51. CERN (European Organization for Nuclear Research)
- **Location:** Meyrin, Canton of Geneva, Switzerland (headquarters; facilities span the France–Switzerland border near Geneva)
- **Real function:** Intergovernmental particle-physics laboratory; operates the Large Hadron Collider, the world's largest and highest-energy particle collider; birthplace of the World Wide Web.
- **Why iconic/recognizable:** The LHC and the birthplace of the Web — the most famous physics laboratory in the world.
- **Proposed bonus:** Research/tech unlocks cheaper or faster.
- **Sources:** https://environmentreports.web.cern.ch/environment-report-2023-2024/about-cern/; https://nutanica.com/CERN

## Africa (3)

### 52. Suez Canal
- **Location:** Port Said (north) to Suez (south), Isthmus of Suez, Egypt (connecting the Mediterranean Sea to the Red Sea)
- **Real function:** 193 km artificial sea-level waterway; the shortest maritime route between Europe and Asia; one of the world's most heavily used shipping lanes, operated by the Suez Canal Authority.
- **Why iconic/recognizable:** The canal that redrew world trade — the 1869 waterway, the Suez Crisis, and the 2021 Ever Given blockage made it universally known.
- **Proposed bonus:** Bonus funds income per turn (transit tolls/trade), or a naval movement bonus through the region (the interoceanic shortcut). Note: the canal divides Africa from Asia — assign to whichever side of Tyler's Africa/Asia boundary holds the canal hexes, or treat the canal itself as the boundary feature.
- **Source:** https://www.britannica.com/topic/Suez-Canal/Introduction

### 53. Naval Base Simon's Town
- **Location:** Simon's Town, City of Cape Town, Western Cape, South Africa (False Bay, Cape Peninsula)
- **Real function:** South African Navy's largest naval base and main base; home port of the frigate and submarine flotillas; fleet support and training.
- **Why iconic/recognizable:** The historic naval base at the Cape of Good Hope — over two centuries a naval harbour, first for the Royal Navy, now for South Africa, at the meeting point of the Atlantic and Indian Oceans.
- **Proposed bonus:** Naval units cost less to recruit or repair faster; naval units gain a bonus while controlled.
- **Source:** https://en.wikipedia.org/wiki/Naval_Base_Simon%27s_Town

### 54. Aswan High Dam
- **Location:** Aswan, Egypt (across the Nile, ~7 km upstream of the Aswan Low Dam)
- **Real function:** Embankment dam (built 1960–1970) controlling Nile flooding, storing water for irrigation (Lake Nasser reservoir), and generating hydroelectricity (2,100 MW installed).
- **Why iconic/recognizable:** The dam that tamed the Nile — one of the signature engineering works of the 20th century, and the creator of Lake Nasser.
- **Proposed bonus:** Bonus funds income per turn (power/irrigation), or reduced upkeep costs in the region.
- **Source:** https://en.wikipedia.org/wiki/Aswan_High_Dam

## Asia (3)

### 55. United States Fleet Activities Yokosuka
- **Location:** Yokosuka, Kanagawa Prefecture, Japan (Miura Peninsula, entrance to Tokyo Bay, ~65 km south of Tokyo)
- **Real function:** U.S. Navy base; largest overseas U.S. naval installation; home port of the U.S. Seventh Fleet, including the only permanently forward-deployed aircraft carrier; major ship-repair facility.
- **Why iconic/recognizable:** The Seventh Fleet's homeport — the most important U.S. naval base in the Western Pacific, on Tokyo Bay.
- **Proposed bonus:** Naval units cost less to recruit or repair faster; carrier/naval units gain a bonus.
- **Source:** https://en.wikipedia.org/wiki/United_States_Fleet_Activities_Yokosuka

### 56. Kadena Air Base
- **Location:** Kadena, Chatan, and Okinawa City, Okinawa Prefecture, Japan
- **Real function:** U.S. Air Force base; home of the 18th Wing (the Air Force's largest combat wing), 353rd Special Operations Wing, reconnaissance and air-defence units; largest U.S. installation in the Asia-Pacific region.
- **Why iconic/recognizable:** The "Keystone of the Pacific" — the largest and busiest American air base in the Pacific, 650 km off the coast of China.
- **Proposed bonus:** Fighter/air units gain a combat bonus, or air recruitment is discounted.
- **Source:** https://en.wikipedia.org/wiki/Kadena_Air_Base

### 57. Port of Singapore
- **Location:** Pasir Panjang, Singapore (southern tip of the Malay Peninsula, Strait of Malacca / Singapore Strait)
- **Real function:** Collection of container and general terminals (PSA International, Jurong Port); world's busiest transshipment port, transshipping a fifth of the world's containers and handling half the world's annual crude-oil supplies; world's largest bunkering port.
- **Why iconic/recognizable:** The world's great transshipment hub at the Malacca Strait chokepoint — the port that made Singapore.
- **Proposed bonus:** Bonus funds income per turn (trade/transshipment), or a naval/shipping movement bonus in the region.
- **Source:** https://en.wikipedia.org/wiki/Port_of_Singapore

## Oceania (3)

### 58. Joint Defence Facility Pine Gap
- **Location:** ~18 km southwest of Alice Springs, Northern Territory, Australia
- **Real function:** Joint Australian–U.S. satellite communications and signals-intelligence surveillance base; satellite ground station controlling U.S. satellites over a third of the globe, including missile early warning.
- **Why iconic/recognizable:** Australia's most famous secret base — the desert radome station near Alice Springs, subject of books, documentaries, and a TV series; often called Australia's Area 51.
- **Proposed bonus:** Reconnaissance/fog-of-war bonus — improved visibility or early warning in the region (satellite surveillance).
- **Source:** https://en.wikipedia.org/wiki/Pine%20Gap

### 59. HMAS Stirling (Fleet Base West)
- **Location:** Garden Island, Western Australia, near Perth (Cockburn Sound, Indian Ocean coast)
- **Real function:** Royal Australian Navy base, part of Fleet Base West; operational and logistics support for RAN ships, submarines, and aircraft in Western Australia; home of the Australian submarine force and Submarine Training and Systems Centre.
- **Why iconic/recognizable:** Australia's Indian Ocean fleet base — the RAN's largest base and the home of its submarines, on Garden Island off Perth.
- **Proposed bonus:** Submarine/naval units gain a bonus, or naval repair is faster/cheaper.
- **Source:** https://www.navy.gov.au/about-navy/bases-and-locations/hmas-stirling

### 60. RAAF Base Amberley
- **Location:** Amberley, near Ipswich, Queensland, Australia (~50 km southwest of Brisbane)
- **Real function:** Royal Australian Air Force military airbase; largest military airbase in Australia; home to F/A-18F Super Hornet, EA-18G Growler, KC-30A tanker, C-17A Globemaster III, and C-27J Spartan squadrons.
- **Why iconic/recognizable:** Australia's largest air base — the Super Hornet/Growler and heavy-airlift home in Queensland.
- **Proposed bonus:** Fighter/air units gain a combat bonus, or airlift capacity/range bonus (tanker and heavy transport squadrons).
- **Source:** https://en.wikipedia.org/wiki/RAAF_Base_Amberley

---

# Sources

All URLs below were returned verbatim by web search results consulted on 2026-12-03, or are the official/authority pages returned for the facility named. Per-facility citations are given in each entry above; this section collects them for convenience. Where two URLs are listed for one facility, both support the entry.

- https://en.wikipedia.org/wiki/Joint_Base_Elmendorf%E2%80%93Richardson
- https://en.wikipedia.org/wiki/Eielson_Air_Force_Base
- https://en.wikipedia.org/wiki/Alaska_Pipeline
- https://en.wikipedia.org/wiki/Ft_wainwright
- https://en.wikipedia.org/wiki/CFB_Esquimalt
- https://en.wikipedia.org/wiki/CFB_Cold_Lake
- https://www.portvancouver.com/about
- https://en.wikipedia.org/wiki/Syncrude
- https://open.alberta.ca/dataset/f98a9343-596f-4dd9-b865-3a082dd77b4d/resource/0042444c-ad4d-48fc-9a2b-2dd7535b291c/download/mlx-v1-attach2-public-disclosure.pdf
- https://www.globalmilitary.net/naval_bases/cfb-halifax/
- https://en.wikipedia.org/wiki/CFB_Trenton
- https://en.wikipedia.org/wiki/CFB_Bagotville
- https://en.wikipedia.org/wiki/Boeing_Everett_Factory
- https://en.wikipedia.org/wiki/Naval_Base_Kitsap
- https://en.m.wikipedia.org/wiki/Grand_Coulee_Dam
- https://en.wikipedia.org/wiki/Joint_Base_Lewis%E2%80%93McChord
- https://en.wikipedia.org/wiki/Naval_Base_San_Diego?oldid=751197057
- https://en.wikipedia.org/wiki/Hoover_Dam
- https://installations.militaryonesource.mil/in-depth-overview/edwards-afb
- https://www.britannica.com/topic/Los-Alamos-National-Laboratory
- https://en.wikipedia.org/wiki/White_Sands_Proving_Grounds
- https://en.wikipedia.org/wiki/Nellis_Air_Force_Base
- https://en.wikipedia.org/wiki/Offutt_Air_Force_Base,_Nebraska
- https://www.minot.af.mil/About-Us/Fact-Sheets/Display/Article/264277/minot-air-force-base/
- https://en.wikipedia.org/wiki/Minot_Air_Force_Base,_North_Dakota
- https://www.tinker.af.mil/About-Tinker/Fact-Sheets/Display/Article/384764/oklahoma-city-air-logistics-complex/
- https://home.army.mil/riley/about
- https://en.wikipedia.org/wiki/Wright-Patterson_Air_Force_Base
- https://home.army.mil/ria/about/visitor-information
- https://tacom.army.mil/tacom-oib-pages/riajmtc-oib
- https://en.wikipedia.org/wiki/Scott_Air_Force_Base
- https://en.wikipedia.org/wiki/Whiteman_Air_Force_Base
- https://en.wikipedia.org/wiki/United_States_Military_Academy_grounds_and_facilities
- https://www.navsea.navy.mil/Home/Shipyards/Portsmouth/About-Us/
- https://en.wikipedia.org/wiki/Portsmouth_Navy_Yard
- https://en.wikipedia.org/wiki/Picatinny_Arsenal
- https://en.wikipedia.org/wiki/Naval_Submarine_Base_New_London
- https://en.wikipedia.org/wiki/Fort_Liberty
- https://www.army.mil/article-amp/283622/fort_liberty_becomes_fort_bragg_renamed_for_battle_of_bulge_hero
- https://en.wikipedia.org/wiki/Naval_Station_Norfolk
- https://britannica.com/place/kennedy-space-center
- https://www.nasa.gov/kennedy/launch-services-program/launch-services-program-launch-sites
- https://en.wikipedia.org/wiki/Fort_Benning
- https://en.wikipedia.org/wiki/Redstone_Arsenal
- https://en.wikipedia.org/wiki/George_C._Marshall_Space_Flight_Center
- https://home.nps.gov/articles/eglin-field-historic-district.htm
- https://en.wikipedia.org/wiki/United_States_Bullion_Depository
- https://www.usmint.gov/about/tours-and-locations/fort-knox
- https://www.nps.gov/articles/000/manhattan-project-site-selection.htm
- https://www.nps.gov/mapr/about-oak-ridge.htm
- https://en.wikipedia.org/wiki/Miraflores_(Panama)
- https://oilprice.com/Latest-Energy-News/World-News/Pemexs-Olmeca-Refinery-to-Begin-Crude-Oil-Processing-by-Mid-Year.html
- https://en.wikipedia.org/wiki/Mexico_City_Santa_Luc%C3%ADa_Airport
- https://en.wikipedia.org/wiki/Soto_Cano_Air_Base
- https://en.wikipedia.org/wiki/Itaipu_Dam
- https://en.wikipedia.org/wiki/Alc%C3%A2ntara_Space_Center
- https://en.wikipedia.org/wiki/Escondida
- https://en.wikipedia.org/wiki/Ramstein_Air_Base
- https://en.wikipedia.org/wiki/Port_of_Rotterdam
- https://environmentreports.web.cern.ch/environment-report-2023-2024/about-cern/
- https://nutanica.com/CERN
- https://www.britannica.com/topic/Suez-Canal/Introduction
- https://en.wikipedia.org/wiki/Naval_Base_Simon%27s_Town
- https://en.wikipedia.org/wiki/Aswan_High_Dam
- https://en.wikipedia.org/wiki/United_States_Fleet_Activities_Yokosuka
- https://en.wikipedia.org/wiki/Kadena_Air_Base
- https://en.wikipedia.org/wiki/Port_of_Singapore
- https://en.wikipedia.org/wiki/Pine%20Gap
- https://www.navy.gov.au/about-navy/bases-and-locations/hmas-stirling
- https://en.wikipedia.org/wiki/RAAF_Base_Amberley

## Open notes for Tyler / parent agent

- **No North American region is short:** every draft region has 3–8 verified facilities (see counts at the top). The thinnest is Eastern Canada (3).
- **Borderline placements to confirm when map boundaries are drawn:** U.S. Bullion Depository (Kentucky) and Oak Ridge (Tennessee) — Midwest vs. Southeast; Itaipu Dam — Brazil vs. Paraguay side; Suez Canal — Africa/Asia boundary feature.
- **Bonus numbers intentionally left untuned.** Each proposed bonus names the mechanism only; Tyler/parent should assign values when the economy is tuned.
- **Not researched in this pass:** full coverage of South America, Europe, Africa, Asia, and Oceania beyond the 3 starters each; robust real-world unit catalog; real-world weapons/attachments catalog (separate research tasks).
