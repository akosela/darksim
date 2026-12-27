# darksim

DarkSim is an experimental 3D simulation framework built on Looking Glass
Studios' **Dark Engine**, the technology behind *Thief: The Dark Project* and
*System Shock 2*.

The aim of the project is not to create another conventional RPG progression
mod. DarkSim uses the Dark Engine as a foundation for a compact, realistic,
simulation-first ruleset in which physical state, equipment, environment,
perception, AI, and player decisions matter more than accumulated experience
points or character-build optimization.

DarkSim is closely related to
[DarkZIL](https://github.com/akosela/darkzil) and **DarkRPG**. DarkRPG
provides the underlying technical rules. DarkZIL demonstrates those rules in a
compact Z-machine text adventure, while DarkSim explores how the same ideas can
be expressed through a real-time 3D simulation.

## Project goals

DarkSim is intended to provide a reusable framework for simulation-oriented
games and experiments using the Dark Engine.

The main goals are:

- build a realistic and internally consistent 3D simulation layer;
- keep the rules small enough to understand and reason about;
- prefer direct physical and systemic consequences over abstract bonuses;
- keep numerical character progression limited or absent;
- make equipment, damage, armor, movement, perception, and environment matter;
- rely on player observation, planning, timing, and execution;
- preserve and extend the strongest simulation features of the Dark Engine;
- support different settings rather than hard-code one particular genre.

"Realistic" in DarkSim does not mean photorealistic graphics or an attempt to
simulate every physical process. It means that the game world should follow
consistent rules and that those rules should correspond as closely as
practical to the state of objects, creatures, equipment, and the environment.

## DarkRPG

The technical rules behind DarkSim are based on **DarkRPG**, the compact
role-playing system also used by DarkZIL.

DarkRPG is intentionally small. It is designed to provide enough structure for
characters, combat, equipment, exploration, and adjudication without requiring
large skill trees, levels, classes, or escalating pools of bonuses.

The core character model uses four attributes:

```text
S   Strength
D   Dexterity
K   Knowledge
W   Weapon Skill
```

Two additional values describe survivability:

```text
HP  Health Points
AP  Armor Points
```

The basic DarkRPG relationship between Strength and health is:

```text
HP = 6 + S
```

Armor directly reduces incoming damage:

```text
final damage = max(0, raw damage - AP)
```

Weapon Skill modifies the basic combat roll:

```text
attack = 1d6 + W
```

In the DarkZIL reference implementation, opposing combatants compare their
attack rolls. A successful weapon hit normally causes a `1d6` damage roll
before armor is applied.

DarkRPG can generate starting attributes from `2d6`:

```text
2-4    = -1
5-8    =  0
9-10   = +1
11-12  = +2
```

DarkSim treats these rules as a compact model rather than as a requirement to
display dice or character sheets to the player. A scenario can also use fixed
attributes when the player represents a predefined character.

For the complete DarkRPG explanation and its reference implementation, see the
[DarkZIL project](https://github.com/akosela/darkzil).

## From tabletop rules to 3D simulation

DarkZIL expresses DarkRPG explicitly because it is a text adventure. Combat is
resolved in turns and the underlying dice rolls can be shown directly.

DarkSim has a different problem.

It must translate the same compact rules into a continuous 3D world in which
the Dark Engine is already simulating:

- position and movement;
- collision and physics;
- objects and containment;
- weapons and projectiles;
- damage;
- AI perception and alertness;
- sound propagation;
- lighting and visibility;
- doors, locks, switches, and machines;
- inventory and equipment;
- environmental hazards;
- scripted object behavior.

The purpose of DarkRPG inside DarkSim is therefore not to replace the Dark
Engine simulation with a tabletop combat loop. It provides a small technical
model for the parts of the simulation that still require numerical
adjudication.

Where the engine can represent something directly, DarkSim should generally
prefer the simulated state over an additional abstract statistic.

## Simulation-first design

DarkSim follows a few basic design rules.

### Player skill before progression

The player should improve primarily by learning the environment and becoming
better at using the available tools.

Success should depend on things such as positioning, timing, stealth,
observation, weapon handling, resource management, and understanding AI
behavior rather than on repeatedly increasing numerical attributes.

### Fixed and bounded capabilities

Attributes are intended to remain small and bounded. A scenario may define
them once rather than continually increasing them during play.

This keeps characters physically understandable and prevents late-game
statistical inflation from overwhelming the simulation.

### Direct equipment effects

Equipment should change the simulated character in a direct and understandable
way.

Armor protects because it absorbs or reduces damage. A weapon is useful
because of its physical and tactical properties. A tool works because the
character has the tool and the situation permits its use.

The framework should avoid arbitrary equipment restrictions whose only purpose
is to enforce a progression tree.

### Dangerous combat

Combat is not intended to be a routine source of experience points.

Weapons are dangerous, armor matters, injuries matter, and avoiding a fight
can be as valid as winning one. This is consistent with the systemic design of
the original Dark Engine games and with the compact, dangerous combat model of
DarkRPG.

### Minimal abstraction

DarkSim attempts to remove abstractions that duplicate something the 3D world
can already represent.

For example, if the engine can determine that the player possesses a tool,
stands within reach of a machine, and can physically operate it, another
artificial unlock layer should not normally be necessary.

## Progression

DarkSim is not designed around conventional level progression.

In particular, the framework does not require the player to accumulate an
experience currency and repeatedly purchase larger statistics in order to
remain viable.

When DarkSim is implemented on top of *System Shock 2*, this philosophy also
means that the original character-development systems can be removed,
bypassed,
or reduced when they conflict with the simulation model. Examples include:

- Cyber Module spending;
- repeated stat upgrades;
- weapon-skill purchase requirements;
- technical-skill purchase requirements;
- trait selection;
- artificial equipment requirements tied only to progression.

The objective is not simply to make everything available without consequence.
The objective is to replace progression gates with consequences that belong to
the simulation itself.

## Attributes in DarkSim

The DarkRPG attributes provide a common vocabulary for simulation rules.

### Strength / S

Strength represents physical power.

It can be used for rules involving:

- health;
- carrying or manipulating heavy objects;
- physical force;
- melee capability;
- other strength-dependent interactions.

The DarkRPG baseline is:

```text
HP = 6 + S
```

### Dexterity / D

Dexterity represents coordination, agility, and physical precision.

In a 3D simulation many dexterity-related actions are already expressed by
player input and engine movement, so Dexterity should not duplicate mechanics
that the player is performing directly.

It remains available for cases that genuinely require character-side
adjudication.

### Knowledge / K

Knowledge represents learned information, technical understanding, and
practical expertise.

It provides a compact basis for interactions that cannot be determined purely
from physical state.

The intention is to use Knowledge only where knowledge actually matters rather
than as a generic level requirement.

### Weapon Skill / W

Weapon Skill represents trained weapon proficiency.

In the DarkRPG reference model it modifies attack resolution:

```text
1d6 + W
```

In DarkSim, real-time aiming, movement, range, weapon behavior, and player
execution already contribute directly to combat. Weapon Skill therefore acts
as a compact rules concept rather than a reason to replace first-person combat
with visible turn-based dice rolls.

## Health and armor

DarkSim favors low, readable health values rather than large pools of hit
points.

DarkRPG defines starting health as:

```text
HP = 6 + S
```

Armor uses direct damage reduction:

```text
final damage = max(0, raw damage - AP)
```

This gives armor a concrete purpose. It reduces physical damage rather than
merely increasing an abstract defense percentage.

Individual DarkSim scenarios may extend this model for different damage types,
body protection, environmental effects, or setting-specific equipment while
retaining the same basic principle.

## Dark Engine

The Dark Engine is unusually well suited to DarkSim because much of the world
is already represented as interacting simulation objects rather than as
special-case level scripting.

Important systems include:

- an archetype-based object hierarchy;
- properties and links;
- physics and collision;
- AI senses and state;
- sound propagation;
- light and visibility;
- inventory and containment;
- damage and weapons;
- environmental interaction;
- scriptable object behavior.

DarkSim builds on these systems instead of replacing them with a separate game
layer whenever possible.

## Implementation

DarkSim development can operate at several levels of the Dark Engine stack.

### GameSys and object properties

Global object behavior can be changed through the GameSys hierarchy and object
properties.

This is useful for defining consistent framework-wide behavior for weapons,
armor, items, creatures, player capabilities, and interactive objects.

### DML

NewDark DML patches provide a compact way to change GameSys and mission data
without rebuilding every original mission.

DML is useful for tasks such as:

- changing object properties;
- adding or removing scripts;
- changing inheritance;
- removing requirements;
- altering links;
- applying mission-specific corrections.

### Scripts

Runtime behavior that cannot be represented cleanly with properties and links
can be implemented with Dark Engine scripts.

DarkSim work may use NewDark scripting facilities, including OSM/Squirrel
where appropriate, for simulation rules that need runtime logic.

### Interface

A simulation framework should expose only information that is useful to the
player.

Interface elements inherited from the host game can therefore be simplified,
hidden, or repurposed when they represent systems that DarkSim does not use.

The long-term aim is for the world itself to communicate as much state as
possible.

## DarkRPG, DarkZIL, and DarkSim

The three projects serve different roles:

```text
                     DarkRPG
                        |
              compact technical rules
                        |
             +----------+----------+
             |                     |
          DarkZIL                DarkSim
             |                     |
       Z-machine / ZIL        Dark Engine / 3D
       text simulation        real-time simulation
```

**DarkRPG** is the common rules model.

**DarkZIL** is a compact old-school text-adventure implementation and a useful
reference for the explicit rules.

**DarkSim** is the 3D simulation project. It applies the same design
philosophy
to a real-time object-based environment.

The DarkZIL project and its DarkRPG documentation are available here:

<https://github.com/akosela/darkzil>

## Scope

DarkSim should be understood as a framework and an ongoing experiment.

It is concerned primarily with reusable simulation rules and engine behavior,
not with reproducing the campaign structure or progression model of a
particular commercial game.

The Dark Engine games provide the host technology, assets, object systems, and
existing simulation mechanisms. DarkSim investigates how far that technology
can be pushed toward a smaller, more coherent and more realistic rule model.

## Status

DarkSim is a work in progress.

The project is being developed incrementally by identifying systems inherited
from the original games, deciding whether they belong in the DarkSim model,
and then removing, simplifying, or replacing them where necessary.

Engine behavior and available commands can differ between original Dark Engine
executables and NewDark builds. Documentation in this repository should
therefore be treated as part of the framework itself: understanding the engine
is necessary to modify it predictably.

## Settings
**DarkAges** and **DarkFuture** are two original settings developed by
Andy Kosela to explore the application of DarkRPG across different
historical periods, technological environments, and forms of interactive
simulation.

Both settings are intended to be explored through two complementary
implementations of the same underlying rules:

- **DarkZIL** - text-based simulation using ZIL and the Z-machine.
- **DarkSim** - real-time 3D simulation using the Dark Engine.

```text
                     DarkRPG
                        |
             +----------+----------+
             |                     |
          DarkZIL                DarkSim
             |                     |
      +------+------+       +------+------+
      |             |       |             |
   DarkAges    DarkFuture  DarkAges    DarkFuture
    990 AD      2990 AD     990 AD      2990 AD
```

Although separated by exactly 2,000 years, both settings share the same
design philosophy, emphasizing exploration, survival, physical realism,
limited resources, and the practical application of knowledge and
equipment.

The intention is to investigate how a common set of simulation rules can
support two substantially different worlds while remaining consistent
across text-based and real-time 3D environments.

## DarkAges

**DarkAges** is a historical dark fantasy setting set in 990 AD, primarily
in Great Britain, with strong Anglo-Saxon, Celtic, and Norse influences.

It is implemented within the *Thief: The Dark Project* environment, using
its Dark Engine object hierarchy, physics, AI, lighting, sound propagation,
and environmental interaction systems as the technical foundation.

The setting is heavily influenced by Robert E. Howard's *Tigers of the Sea*
and the adventures of **Cormac Mac Art**, an Irish outlaw and swordsman,
and **Wulfhere the Skull-Splitter**, a Danish Viking chieftain.

Their adventures provide a reference for the atmosphere, characters,
conflicts, and physical conditions of DarkAges. Small groups of warriors,
sea voyages, coastal raids, tribal rivalries, forgotten peoples, and
remnants of ancient civilizations are recurring elements of the setting.

The film *Conan the Barbarian* also influences the visual style and
atmosphere of DarkAges.

The world is based on the physical and material conditions of early medieval
Britain. Travel is difficult, settlements are relatively isolated, equipment
is valuable, and the natural environment presents a significant danger.

A central theme of DarkAges is the exploration of ancient antediluvian
ruins, cyclopean monuments, and extensive underground dungeon complexes.
These structures are remnants of civilizations that existed long before
the recorded history of Britain. Their original inhabitants, purpose,
construction methods, and eventual disappearance remain largely unknown.

Many of these structures lie beneath later settlements, fortifications,
burial grounds, and religious buildings. Others are found in remote
mountain regions, forests, isolated islands, and along inaccessible
sections of the coast.

Typical environments include:

- coastal settlements and fishing villages;
- fortified towns and wooden strongholds;
- monasteries and churches;
- forests, marshes, and mountainous terrain;
- abandoned Roman forts, roads, and settlements;
- prehistoric burial mounds and megalithic structures;
- ancient antediluvian ruins and cyclopean monuments;
- subterranean cities and abandoned underground temples;
- extensive dungeon complexes, tunnels, and catacombs;
- natural caverns and underground waterways.

Dungeon exploration is particularly well suited to the Dark Engine.
Limited visibility, darkness, sound propagation, restricted movement,
physical obstacles, environmental hazards, and the availability of
equipment all contribute directly to the simulation.

The player should be able to explore these environments through
observation, careful movement, navigation, and the practical use of
available tools and equipment.

## DarkFuture

**DarkFuture** is a post-apocalyptic science fiction setting set in
2990 AD, exactly 2,000 years after DarkAges.

It is implemented within the *System Shock 2* environment, using its Dark
Engine object hierarchy, physics, AI, electronic devices, computer systems,
and environmental hazards as the technical foundation.

Human civilization has survived a global nuclear catastrophe. Much of the
Earth's surface is hostile to human life, and the last organized human
colony on Earth exists within a large fortified settlement known simply
as the City.

The City forms the center of the setting. It is a largely self-contained
industrial environment whose inhabitants depend on complex technological
systems for their continued survival.

Typical environments include:

- densely populated residential districts;
- industrial complexes and automated factories;
- power stations and transportation systems;
- underground infrastructure and maintenance tunnels;
- research facilities and military installations;
- abandoned cities and contaminated wastelands;
- orbital stations and spacecraft.

Technology is advanced but unevenly distributed. Much of it has been
inherited from earlier generations. Machines, computer systems, and
automated facilities may continue to operate long after their original
purpose has been forgotten.

The visual and technological character of DarkFuture is influenced by
European science fiction comics, particularly *Yans* (*Hans*), and by
computer games such as *Flashback*, *Beneath a Steel Sky*, *DreamWeb*,
*System Shock*, and *System Shock 2*.

The original *Alien* film trilogy also influences the visual style and
atmosphere of DarkFuture.

The emphasis is on industrial environments, physical machinery, computer
terminals, artificial intelligence, and the dependence of human
civilization on increasingly difficult to maintain infrastructure.

Both DarkAges and DarkFuture use the same underlying DarkRPG rules and
DarkSim simulation model. The principal differences are the environments,
available technology, equipment, creatures, and hazards encountered by the
player.

### Civilization Y

Civilization Y, also known as **Yotta**, is the civilization in which
DarkFuture takes place.

In the twenty-first century, a nuclear world war destroyed most of human
civilization. Nation-states disappeared, global communication networks
collapsed, and much of the industrial and technological infrastructure of
the old world was destroyed or abandoned.

Small groups of survivors remained in underground shelters, isolated
research facilities, mountain settlements, and self-contained technical
colonies.

Over the following centuries one of these settlements developed into the
**City**, the last organized human colony on Earth.

By 2990 AD the City represents the surviving technological and cultural
continuity of human civilization. Its inhabitants depend on a complex
system of power generation, environmental control, food production,
automated manufacturing, transportation, and computer networks.

Outside the City lie the cold zones, abandoned settlements, contaminated
industrial regions, and the ruins of earlier civilizations. Human
populations also exist beyond the administrative and technological control
of the City.

Much of the technology used by Civilization Y has been inherited from
earlier generations. The ability to understand, maintain, repair, and
reproduce existing systems is essential to the continued survival of the
population.

#### Dunix

The universal operating system of Civilization Y is **Dunix**, a distant
descendant of Unix, Linux, BSD, and operating systems developed during
the centuries following the nuclear war.

Dunix retains many of the fundamental design principles of traditional
Unix systems:

- small, specialized programs;
- hierarchical file systems;
- text-based interfaces;
- standard input and output;
- pipes and redirection;
- processes and permissions;
- local and remote terminals;
- programmable shell environments.

Graphical interfaces gradually became less important as reliability,
maintainability, resource consumption, and compatibility with older
equipment became increasingly significant.

Text remains the primary interface between humans and computer systems.
It can be stored, inspected, reproduced, and transmitted using relatively
simple equipment, including equipment operating under degraded conditions.

#### YANS

The **Yotta Advanced Network System** (YANS) is the computer and
communication infrastructure of Civilization Y.

YANS connects the distributed computer systems responsible for the
operation of the City and its associated facilities.

These include:

- power generation and distribution;
- environmental control and life support;
- industrial automation;
- hydroponics and food production;
- transportation;
- medical facilities;
- scientific research;
- security and access control;
- communication networks;
- archives and information storage.

Individual installations may continue to operate independently when
disconnected from the main network. Older facilities may contain
isolated computer systems, obsolete software, incomplete archives, or
automated processes that have continued to run for centuries.

#### dsh

The standard command-line shell of Dunix is
[dsh](https://github.com/akosela/dsh), or **darkshell**.

Terminals are a common part of the physical environment of DarkFuture.
They can be found in residential areas, maintenance corridors, industrial
facilities, laboratories, medical stations, control rooms, and abandoned
installations.

The command line is the primary means of interacting with computer
systems in Civilization Y.

Typical operations include:

- inspecting files and system logs;
- examining running processes;
- querying equipment status;
- accessing technical documentation;
- communicating with remote systems;
- examining network connectivity;
- controlling connected machinery;
- managing automated systems.

The dsh project provides a practical Unix-style shell environment and
also serves as a reference implementation of the command interface
used in DarkFuture.

Within DarkSim, a terminal should provide access to the actual simulated
state of the systems to which it is connected. A command that changes
the state of a machine should have the same physical consequences as
operating that machine through its local controls.

Access to information and equipment should depend on connectivity,
permissions, available power, and the operational state of the
underlying systems.

This provides a direct connection between the computer environment of
Civilization Y and the simulation-first design of DarkSim.

## Related projects

- [DarkZIL](https://github.com/akosela/darkzil) - compact ZIL/Z-machine
  framework and the current public documentation of the DarkRPG rules.
- [dsh](https://github.com/akosela/dsh) - Unix-style shell environment
  and reference implementation of the command interface of Civilization Y.

## Reading, watching, and playing material

To familiarize yourself with the settings of DarkAges and DarkFuture,
their atmosphere, visual character, historical and technological
background, and the ideas behind their implementation in DarkSim,
the following books, comic books, films, television series, and
computer games are recommended.

### DarkAges

#### Books and comic books

- *Tigers of the Sea* — Howard (1974)
- *Conan the Barbarian* — Howard (1932–1936)
- *Thorgal* — Van Hamme, Rosiński (1980–1989)
- *The Great Power of the Chninkel* — Van Hamme, Rosiński (1988)
- *The Hobbit* — Tolkien (1937)
- *The Lord of the Rings* — Tolkien (1954–1955)

#### Films and television series

- *Conan the Barbarian* — Milius (1982)
- *Robin of Sherwood* — Carpenter (1984–1986)
- *The Name of the Rose* — Annaud (1986)

#### Computer games

- *Defender of the Crown* — Jacob (1986)
- *Iron Lord* — Jacot, Mama (1989)
- *Rings of Medusa* — Bubeck (1989)
- *Indiana Jones and the Last Crusade: The Graphic Adventure* — Gilbert, Falstein, Moriarty (1989)
- *Cadaver* — Montgomery, Wilcock (1990)
- *Elvira: Mistress of the Dark* — Woodroffe, Wadhams (1990)
- *The Secret of Monkey Island* — Gilbert, Grossman, Schafer (1990)
- *Conquests of the Longbow: The Legend of Robin Hood* — Marx (1991)
- *Eye of the Beholder* — Gorrow, Laramore, Mudra, Bostic (1991)
- *Indiana Jones and the Fate of Atlantis* — Barwood, Falstein (1992)
- *Lure of the Temptress* — Cummins (1992)
- *Vikings: Fields of Conquest* — Vodnik (1992)
- *Castles II: Siege & Conquest* — DeNardo, Fisher, Garrabrant (1992)
- *Lords of the Realm* — Lester (1994)
- *Warcraft: Orcs & Humans* — Blizzard Entertainment (1994)
- *Thief: The Dark Project* — Stellmach, Levine, LoPiccolo (1998)

### DarkFuture

#### Books and comic books

- *Hans* (*Yans*) — Duchâteau, Rosiński (1983–1988)
- *The Long Tomorrow* — O'Bannon, Moebius (1976)
- *The City and the Stars* — Clarke (1956)
- *The Invincible* — Lem (1964)
- *Robot* — Wiśniewski-Snerg (1973)
- *The Penultimate Truth* — Dick (1964)

#### Films

- *Alien* — Scott (1979)
- *Aliens* — Cameron (1986)
- *Alien³* — Fincher (1992)
- *Mad Max 2: The Road Warrior* — Miller (1981)
- *THX 1138* — Lucas (1971), original theatrical version
- *Star Wars* — Lucas (1977), original theatrical version

#### Computer games

- *Beneath a Steel Sky* — Cecil, Gibbons (1994)
- *DreamWeb* — Dodwell, Dew (1994)
- *Flashback: The Quest for Identity* — Cuisset (1992)
- *System Shock* — Church, Grossman (1994)
- *System Shock 2* — Levine, Chey (1999)
- *Future Wars: Time Travellers* — Cuisset (1989)
- *Dune* — Herbulot, Bouchon (1992)
- *Dune II: The Building of a Dynasty* — Sperry, Bostic (1992)
- *Reunion* — Gyarmati, Fehér (1994)
- *Fragile Allegiance* — Metallis, Medhurst, Mills, Hartshorn, Blake (1996)
- *Outpost 2: Divided Destiny* — Cook, McPheeters (1997)
- *Star Wars: Rebellion* — Witte (1998)
- *Sid Meier's Alpha Centauri* — Reynolds (1999)
- *Deus Ex* — Spector, Smith (2000)

## Thief: The Dark Project

*Thief: The Dark Project* provides the primary development environment
for the DarkAges implementation of DarkSim.

The original game combines a real-time simulation of a three-dimensional
environment with a sophisticated model of light, sound, physical
interaction, and AI perception. Its emphasis on stealth, exploration,
observation, and the practical use of equipment makes it particularly
well suited to the DarkRPG rules.

DarkSim preserves these simulation capabilities while introducing a
consistent model of character attributes, health, weapons, armor, and
physical damage.

DarkSim can be used to play the original *Thief: The Dark Project*
campaign with the modified character attributes, combat mechanics, and
health rules described below.

The long-term objective is to use DarkSim as a development platform for
depicting the world of DarkAges through original maps and campaigns
set in the year 990 AD. These will explore early medieval Britain,
its settlements, fortifications, forests, mountains, isolated islands,
ancient antediluvian ruins, cyclopean monuments, and extensive underground
dungeon complexes.

### Character attributes

The original *Thief: The Dark Project* character model does not expose
a conventional RPG attribute system.

Many of the capabilities represented by DarkRPG attributes are already
expressed through the physical simulation and the actions performed
directly by the player.

DarkSim uses the following DarkRPG baseline for an ordinary human.

| Attribute | Symbol | Value |
|---|---|---:|
| Strength | S | 0 |
| Dexterity | D | 0 |
| Knowledge | K | 0 |
| Weapon Skill | W | 0 |

These values represent the reference character model. Individual
scenarios may define different attributes for particular characters.

The relationship between Strength and health follows the standard
DarkRPG formula.

```text
HP = 6 + S
```

With the default Strength value of 0, the player begins with 6 HP.

Player health is defined independently of the selected difficulty level.

| Difficulty | HP |
|---|---:|
| Normal | 6 |
| Hard | 6 |
| Expert | 6 |

### Weapon skills

Weapon proficiency is primarily expressed through player execution.

The effectiveness of a sword depends on distance, timing, positioning,
attack direction, and the defensive actions of the opponent.

The effectiveness of a bow depends on the draw strength, projectile
trajectory, distance, visibility, movement of the target, and the
accuracy of the player.

DarkRPG Weapon Skill remains available for situations where additional
character-side adjudication is required.

The player does not need to purchase weapon proficiency levels to use
available weapons.

### Technical skills

Many of the technical capabilities relevant to DarkAges are already
represented directly by the Dark Engine.

These include:

- lockpicking;
- climbing;
- swimming;
- navigation;
- operating mechanical devices;
- manipulating physical objects;
- opening doors and containers;
- using ropes and ladders;
- identifying and avoiding traps;
- extinguishing light sources;
- reading books, maps, and inscriptions.

The ability to perform these activities should depend on the availability
of appropriate equipment, physical access, environmental conditions,
and the knowledge possessed by the player.

### Character progression

The original *Thief: The Dark Project* already relies heavily on player
experience and familiarity with the simulated environment.

DarkSim retains this approach.

Character attributes are intended to remain stable throughout the game.
The player develops through exploration, acquired knowledge, improved
equipment, and a better understanding of the physical environment and
the behavior of other creatures.

Weapons, armor, tools, food, and other resources are physical objects
that must be acquired, carried, protected, and used appropriately.

The original health potion healing mechanism is disabled.

Recovery from injuries is intended to follow consistent rules governing
physical condition, medical treatment, and rest.

### Health

DarkSim applies the DarkRPG health model to the player, human characters,
animals, and other creatures.

Human health normally ranges from 4 to 8 HP, depending on Strength.

| Strength | HP | Physical characteristics |
|---:|---:|---|
| -2 | 4 | Physically weak |
| -1 | 5 | Below average |
| 0 | 6 | Average |
| +1 | 7 | Strong |
| +2 | 8 | Exceptionally resilient |

Nonhuman creatures receive health values appropriate to their physical
size, biological resilience, and structural integrity.

The following table summarizes the health values assigned to selected
archetypes in the original game environment.

| Entity | HP |
|---|---:|
| Clockwork Eye | 3 |
| Spider | 4 |
| Hermit | 5 |
| Human | 6 |
| Player | 6 |
| Servant | 6 |
| Guard | 6 |
| Bowman | 6 |
| Actor | 6 |
| Opera Guest | 6 |
| Mage | 6 |
| Sergeant | 6 |
| Thief | 6 |
| Apparition | 6 |
| Hammerite | 7 |
| Crayman | 8 |
| Undead | 8 |
| Fire Shadow | 8 |
| Bugbeast | 8 |
| Spiderbeast | 8 |
| Burrick | 10 |
| Haunt | 10 |
| Apebeast | 10 |
| Craybeast | 10 |
| Zombie | 12 |

Individual missions may override the default archetype values where
appropriate.

Equipment carried by a character does not determine its health.
An unarmored guard and a heavily armored guard of equal Strength have
the same number of health points.

Armor provides additional protection through the damage reduction model.

### DarkRPG damage classes

DarkAges uses the same six weapon damage classes as DarkFuture.

Most personal weapons available in 990 AD belong to the first two
damage classes. Higher classes remain available for siege weapons,
explosive devices, large creatures, and environmental hazards.

| Weapon class | Damage | Average damage | Weapon category |
|---|---|---:|---|
| I | `1d6` | 3.5 | One-handed melee weapons |
| II | `2d6` | 7 | Two-handed melee weapons and powerful bows |
| III | `3d6` | 10.5 | Heavy projectile weapons |
| IV | `4d6` | 14 | Light siege weapons |
| V | `5d6` | 17.5 | Heavy siege weapons and explosives |
| VI | `6d6` | 21 | Massive destructive forces |

The basic damage calculation follows the standard DarkRPG rules.

```text
raw damage   = weapon class × d6
final damage = max(0, raw damage - AP)
```

Each die is rolled independently.

A successful attack with a one-handed sword produces a `1d6` damage
roll. A successful attack with a two-handed sword produces a `2d6`
damage roll.

The same rules apply to weapons used by the player and other characters.

### Weapons

The following tables define the target DarkRPG weapon classification
for *Thief: The Dark Project* and the DarkAges environment.

#### One-handed weapons

| Weapon | Weapon class |
|---|---|
| Dagger | I |
| Knife | I |
| Short Sword | I |
| Sword | I |
| Axe | I |
| Mace | I |
| Club | I |
| War Hammer | I |
| Spear | I |

#### Two-handed weapons

| Weapon | Weapon class |
|---|---|
| Two-handed Sword | II |
| Two-handed Axe | II |
| Dane Axe | II |
| Two-handed War Hammer | II |
| Quarterstaff | II |
| Two-handed Spear | II |
| Polearm | II |

#### Ranged weapons

| Weapon | Weapon class |
|---|---|
| Throwing Knife | I |
| Throwing Axe | I |
| Sling | I |
| Short Bow | I |
| Longbow | II |
| Crossbow | II |
| Heavy Crossbow | III |

#### Original Thief weapons and equipment

| Weapon | Weapon class |
|---|---|
| Blackjack | I |
| Sword | I |
| Bow (broadhead arrow) | II |
| Bow (fire arrow) | III |
| Bow (water arrow) | — |
| Bow (moss arrow) | — |
| Bow (rope arrow) | — |
| Bow (gas arrow) | — |
| Bow (noisemaker arrow) | — |
| Bow (holy water arrow) | II |
| Flash Bomb | — |
| Mine | V |
| Gas Mine | — |

The Blackjack is a Class I blunt weapon. Its effects are governed by
the same physical damage rules as other blunt weapons.

Unconsciousness is a possible consequence of physical injury.
Its occurrence and duration may depend on the severity of the injury,
the physical condition of the target, and the protection worn.

An unconscious character may subsequently regain consciousness.
Injuries sustained during the encounter remain part of the simulated
physical state of the character.

Specialized arrows and other equipment may produce effects independent
of direct physical damage.

The original equipment of *Thief: The Dark Project* remains available
for the original campaign. Individual DarkAges scenarios can restrict
the available equipment according to the historical and technological
conditions of the setting.

### Stealth and perception

The Dark Engine provides a particularly sophisticated foundation for
the simulation of stealth and perception.

DarkSim retains the original relationships between:

- light and visibility;
- surface materials and movement noise;
- sound propagation and distance;
- movement speed and detection;
- doors and sound obstruction;
- AI awareness and environmental disturbances;
- physical cover and lines of sight.

A character moving slowly across a carpeted floor produces less noise
than a character running across a metal floor. A character standing in
a dark corridor is more difficult to detect than one standing directly
beneath a light source.

These relationships are fundamental to the DarkAges implementation
of DarkSim.

### Damage resolution

The following rules describe the intended combat model.

The weapon class determines the base damage of a successful hit.

Additional rules govern the interaction between weapons, armor,
creatures, and the environment.

- One-handed melee weapons normally inflict `1d6` damage.
- Two-handed melee weapons normally inflict `2d6` damage.
- Projectile effectiveness depends on the weapon, ammunition, and distance.
- Armor directly reduces incoming physical damage.
- Shields provide protection through interception of incoming attacks.
- Blunt, cutting, and piercing weapons interact differently with armor.
- Fire damage depends on exposure and material properties.
- Explosive damage decreases with distance from the point of detonation.
- Equivalent weapons follow the same damage rules for the player and AI.

The resulting combat model is intentionally dangerous. An ordinary
human can be killed by a single successful sword strike or arrow hit.

Avoiding detection, choosing favorable terrain, maintaining distance,
using physical protection, and controlling the circumstances of an
encounter are fundamental to survival.

## System Shock 2

*System Shock 2* provides the primary development environment for the
DarkFuture implementation of DarkSim.

The original game combines a real-time simulation of a three-dimensional
environment with a relatively extensive character-development system.
DarkSim preserves the underlying simulation capabilities of the Dark
Engine while simplifying the RPG mechanics according to the DarkRPG
rules.

The objective is to create an environment in which survival depends on
physical capabilities, equipment, knowledge of the environment, resource
management, and the decisions made by the player.

DarkSim can be used to play the original *System Shock 2* campaign
with the modified character attributes, combat mechanics, and progression
rules described below.

The long-term objective is to use DarkSim as a development platform for
depicting the world of DarkFuture through original maps and campaigns
set in the year 2990 AD. These will explore the City, Civilization Y,
the surviving technological infrastructure of humanity, and the
territories beyond the City.

### Character attributes

The original *System Shock 2* character model uses five primary
attributes. DarkSim initializes these attributes to fixed values.

| Attribute | Symbol | Value |
|---|---|---:|
| Strength | STR | 1 |
| Endurance | END | 1 |
| Psionics | PSI | 1 |
| Agility | AGI | 1 |
| Cybernetic Affinity | CYB | 1 |

These values provide a common physical baseline for the player.
The original attribute system remains available internally because
several Dark Engine subsystems depend on it.

The relationship between Endurance and health is modified through the
GameSys difficulty parameters.

```text
HP = 5 + END
```

With the default Endurance value of 1, the player begins with 6 HP,
corresponding to an ordinary human in DarkRPG.

The same health calculation is applied across all difficulty levels.

### Weapon skills

All weapon skills are initialized to their maximum values.

| Weapon skill | Value |
|---|---:|
| Standard | 6 |
| Energy | 6 |
| Heavy | 6 |
| Exotic | 6 |

The player can use weapons without first purchasing proficiency levels.
Weapon effectiveness should depend on the physical characteristics of
the weapon, ammunition, target protection, distance, and player accuracy.

Damage bonuses inherited from the original weapon skill system are
intended to be removed or compensated for as part of the DarkRPG
damage implementation.

### Technical skills

All technical skills are initialized to their maximum values.

| Technical skill | Value |
|---|---:|
| Hacking | 6 |
| Repair | 6 |
| Modification | 6 |
| Maintenance | 6 |
| Research | 6 |

Access to technical operations should depend primarily on the availability
of appropriate equipment, resources, information, and access to the
relevant system.

### Character progression

DarkSim removes the conventional character progression mechanisms
associated with Cyber Modules and upgrade machines.

The following objects are removed from the game environment:

- Cyber Module pickups
- Characteristic Upgrade Units
- Technical Skill Upgrade Units
- Weapon Skill Upgrade Units
- Psionic Upgrade Units
- O/S Upgrade Units
- Psi Amps

All learned psionic powers are cleared during character initialization.

Base attribute requirements for weapons and armor are reduced to match
the fixed character attributes.

The player develops through exploration, acquired knowledge, improved
equipment, and a better understanding of the simulated environment.
Character attributes are intended to remain stable throughout the game.

### Health

DarkSim applies the DarkRPG health model to the player, creatures,
robots, and other destructible entities.

An ordinary human has 6 HP. An exceptionally resilient human has 8 HP.
Nonhuman creatures and mechanical entities receive health values
appropriate to their physical size, biological resilience, and
structural integrity.

| Entity | HP |
|---|---:|
| Grub | 1 |
| Security Camera | 2 |
| Monkey | 3 |
| Arachnid | 4 |
| Invisible Arachnid | 4 |
| Human | 6 |
| Hybrid | 6 |
| Protocol Droid | 6 |
| Cyborg Assassin | 7 |
| Cyborg Midwife | 8 |
| Maintenance Bot | 8 |
| Turret | 8 |
| Security Bot | 12 |
| Assault Bot | 16 |
| Rumbler | 16 |

Equipment carried by a creature does not determine its health.
A Hybrid armed with a pipe has the same number of health points as
a Hybrid armed with a shotgun.

Armor and material resistance are intended to provide additional
protection through the damage reduction model.

### DarkRPG damage classes

DarkRPG defines six basic weapon damage classes.

Each class represents the destructive capability of a weapon through
a corresponding number of six-sided dice.

| Weapon class | Damage | Average damage | Weapon category |
|---|---|---:|---|
| I | `1d6` | 3.5 | One-handed melee weapons |
| II | `2d6` | 7 | Two-handed melee weapons and pistols |
| III | `3d6` | 10.5 | Rifles |
| IV | `4d6` | 14 | Heavy personal weapons |
| V | `5d6` | 17.5 | Explosives and anti-armor weapons |
| VI | `6d6` | 21 | Heavy destructive weapons |

The same classification applies across different technological periods.

A one-handed sword in DarkAges and a wrench in DarkFuture are both
Class I weapons. A contemporary 9 mm pistol and a laser pistol are
Class II weapons. A conventional military rifle and a laser rifle
are Class III weapons.

Technological differences can be expressed through accuracy, range,
rate of fire, ammunition capacity, energy consumption, armor penetration,
and interaction with different materials.

The basic damage calculation remains the same.

```text
raw damage   = weapon class × d6
final damage = max(0, raw damage - AP)
```

Each die is rolled independently. A Class III weapon therefore produces
a `3d6` damage distribution with a minimum of 3, a maximum of 18, and an
average of 10.5.

### Weapons

The following tables define the target DarkRPG weapon classification
for *System Shock 2*.

#### Standard weapons

| Weapon | Weapon class |
|---|---|
| Wrench | I |
| Pistol | II |
| Shotgun | IV |
| Assault Rifle | III |

#### Energy weapons

| Weapon | Weapon class |
|---|---|
| Laser Pistol | II |
| Laser Pistol (overcharge) | III |
| Laser Rapier | II |
| EMP Rifle | III |
| EMP Rifle (overcharge) | IV |

#### Heavy weapons

| Weapon | Weapon class |
|---|---|
| Grenade Launcher (fragmentation) | V |
| Grenade Launcher (proximity) | V |
| Grenade Launcher (incendiary) | IV |
| Grenade Launcher (EMP) | V |
| Grenade Launcher (toxin) | III |
| Stasis Field Generator | — |
| Fusion Cannon | V |
| Fusion Cannon (death mode) | VI |

#### Exotic weapons

| Weapon | Weapon class |
|---|---|
| Crystal Shard | I |
| Viral Proliferator | III |
| Annelid Launcher | IV |

The Stasis Field Generator has no direct weapon damage class. Its
purpose is to temporarily immobilize the target.

### Damage resolution

The weapon class determines the base damage of a successful hit.

Additional rules govern the interaction between weapons, ammunition,
armor, and the environment.

- Automatic weapons resolve each projectile independently.
- Shotgun damage is distributed across the pellets of a single discharge.
- Explosive damage decreases with distance from the point of detonation.
- Armor-piercing ammunition reduces the effective protection of armor.
- Energy weapons interact with the thermal and electrical properties
  of the target.
- EMP weapons affect electronic and cybernetic systems.
- Biological weapons primarily affect organic targets.
- Equivalent weapons follow the same damage rules for the player and AI.

The resulting combat model is intentionally dangerous. A single
successful firearm hit can incapacitate or kill an unprotected human.

The ability to detect a threat, avoid exposure, use cover, select
appropriate equipment, and initiate combat under favorable conditions
is therefore fundamental to survival.
