# InfiltrationEngine - Custom Tooling
This is an assortment of four plugins designed for infiltrationengine development. These are:
## Anything Inserter
Pulls props and state components from directly off the attribute map into the mission
## Initiation
Prepares the workspace for colonization. Creates a DebugMission, deletes lighting settings, and inserts the most up-to-date assets from the github. This plugin is **disabled** when a DebugMission is present in the workspace to avoid accidentally deleting assets and other problems.
## Digital Eye
Upon activating, all network switches, servers, laptops, computers and access points will display their available hacks when clicked. Comes with its own list of internal hack description keys. Can be clicked again while active to disable the plugin. When clicking a hack, the hack will be selected, and vice versa.
## Shuffle Set
Upon activation, will estimate shuffle target and part collection randomization and place them in a WorldRoot. This allows them to be seen but not selected.
## Icon Library
A list of icons used in InfiltrationEngine missions. Can be copied for their asset ids or their names. 
### Categories
Icons can be searched for using their names, or their categories, such as the following:
* Hacking
* Objective
* Intel
* Items
* Keycards
* Badges
* Perks
### Custom List Items
Extension to the list of available icons is supported via modification of the `IconLibrary/lib` file using the `Create()` function to retrieve the name of the image along with its category. The function will get the name directly from the marketplace's name, so if you want a custom name for the icon, you will have to manually add it as a table with the `Name`, `Icon` and `Category` keys. Categories are seperated by `|` pipes and any category you list can be searched for and will show the icon.
