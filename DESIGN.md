Ant Colonies GDD

UI:

When the Ant Queen is selected, this UI will show at the bottom of the screen.

It has to show the following:

\--Left side (Queen)--

Queen Health Bar (integer)

Queen Energy (integer)

Current Food Resources (integer)

\--Right side (Build/Abilities)--

An icon for the "Dig" ability

An icon for the "Build Farm" ability

An icon for the "Build Hunterlab" ability

The ant Queen

Abilities and Building Mode

The queen starts with 100 energy, and regenerates 2 energy per second if she is missing any.

She also has a resource called "FOOD", which is used to build buildings. She starts the game with 40 food.

When selecting a building, the queen will go into "Building mode", where a ghost of the selected building is shown on the tile hovered over by the mouse. It will be red when hovered over a "rock" or "clearing" tile, since they cannot be built upon.

When hovering a building over a "cave" tile, the ghost will become green and can be placed with left-click.

DIG (cost 20 energy)

She has a "Dig" ability that costs 20 energy, that removes a single rock tile.

It has an icon in her UI that can be clicked to select it, or it can be selected by pressing the shortcut key "D".

While selected, clicking on a rock will order the queen to go dig out that rock. She will walk to the rock until she is within range (1/10th of a tile) and she will remove the rock.

BUILD FARM (cost 20 food)

By pressing the FARM icon in the queens UI or it's shortcut key "F", the game will go into "Building mode" with the farm selected.

When built, the farm will generate 1 food per second for the queen.

BUILD HUNTERLAB (cost 20 food)

(to be implemented)

Environment:

There are 3 types of tiles:

Clearing - A green tile that spawns at the center of the map, and where the animals can roam. It cannot be build upon, but the queen can move through it.

Rock - A grey tile that the queen can neither move through nor build on. that can be dug out by the queen to remove it. Makes up the majority of the map around the clearing.

Cave - When a "Rock" tile is dug out, it leaves behind a Cave tile, that the queen can both move through and build on.

Premise:

A top down real time strategy game where you start with a single unit: The ant queen.

You can look around the map by dragging the mouse to the edge of the screen or using the arrow keys.

You can click the queen to select her, and while she is selected, a menu will show at the bottom of the screen with her stats like health and energy, and what she can build.

You can also move her while she is selected by right-clicking any free space on the map (so not on a rock).

You start in a 20-20 square of "clearing" tiles, enclosed by rock tiles that extend to the edge of the map. When dug out, "rock" tiles leave behind a "cave" tile that can be built upon. The entire map is 100-100 tiles big.

In the clearing in the middle, animals will spawn that can be hunted to gather food.
