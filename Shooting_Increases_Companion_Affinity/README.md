Shooting Increases Companion Affinity
=====================================

This is a cheaty mod which allows you to quickly level up Companion NPC
affinity by merely shooting a gun while in a "safe" zone.  Each shot of
your gun will add 250 affinity for nearby companions, so levelling an
NPC to full affinity will only take four shots, and will give you an
opportunity to engage with all of the companion dialog along the way.
Companions who require quests to advance their affinity will, of course,
still require completion of those quests.

This mod, as packaged, only affects the fourteen "base-game" affinity-capable
companions (including Old Longfellow and Porter Gage).  To add support for any
other mod-added affinity-capable companions, see below for details about the
xEdit script used to generate the mod!

This mod should be installable mid-playthrough; I only started development
of it while mid-playthrough myself, and did not encounter any problems
while levelling up companions this way.

Note that gunfire will only be registered in certain "safe" areas in
the game, which will *mostly* mean inside Settlements.  There are some
slightly weird exceptions -- firing while inside Diamond City will
trigger the event just fine, for instance, but not if you're inside the
Valentine Detective Agency or Publick Occurrences.  Fizztop Grille (either
inside or out) does NOT seem to be considered "safe" enough, so it won't
trigger in there.

The weapon-discharge event is set to have an "immediate" cooldown, but
there's an unavoidable 10-second delay or so before the game will
register another gunshot.  So, it may take as much as forty seconds to
get a companion from 0 affinity to 1000.  Such is the price of progress!

There are two flavors of the mod:

1. A version which uses "custom" notifications about the affinity event,
   which will say `<x> was absolutely ecstatic about that`.  This has
   the advantage of being distinct from the usual affinity notifications,
   but the disadvantage that it won't be localized if you're running the
   game in a language other than English.
2. A version which just uses the stock `<x> loved that` messages.  This
   has the disadvantage that it's not distinct from the game's stock
   notifications, but players using a language other than English may
   prefer to have a localized version.

The mod is packaged as an ESL-tagged `.esp` file, and has a
[fomod](https://nexus-mods.github.io/NexusMods.App/developers/misc/AboutFomod/)
definition to provide easy configuration if you're using one of the standard
mod managers.

Why?
====

There's plenty of other options for cheating your companion affinity;
why use this mod instead?  For me, I just found the other options kind
of annoying.  The most direct way is to just use the console command
`setav ca_affinity <number>`, but after doing so, you still need to
trigger an affinity-change event in-game for the game to register the
new value (and potentially unlock new dialog).  The affinity events vary
between companions, and often have cooldowns which can range from
a day to a week, so it can be annoying to figure out which one will
do the trick.  With this mod, it's simple: just fire a gun and you're
done!

There are, of course, plenty of other mods out there which alter the
affinity event cooldowns, and/or buff up the amount of affinity you gain
through the various events, but even with those you're still stuck
needing to figure out what event is triggerable for the specific
Companion you're working with.  IMO just shooting a gun for a quick
+250 affinity, regardless of which Companion you're levelling up, is
by far the simplest and quickest solution.

Requirements
============

Requires a few of the official DLCs but nothing else:
 - Automatron
   - *(Technically not actually required, though this mod carries forward one
     change that Automatron makes to Codsworth's NPC form)*
 - Far Harbor
 - Nuka-World

Compatibility
=============

The mod includes compatibility versions for
[Unofficial Fallout 4 Patch - UFO4P](https://www.nexusmods.com/fallout4/mods/4598)
and [Community Fixes Merged](https://www.nexusmods.com/fallout4/mods/74945),
accounting for whether you have neither, either, or both.

Any other mod which alters any of the fourteen affinity-capable
companion `NPC_` records would require the generation of a new version
of the mod, to carry forward those changes.  We also make a change to
the "Follower & Companion System Control Quest" `[QUST:000289E4]`, so
any mod which changes that would require re-generating this mod as
well.

Likewise, any mod adding new affinity-capable NPCs would need to regenerate the
mod.

An [xEdit/FO4Edit](https://www.nexusmods.com/fallout4/mods/2737) script
is provided which does the mod generation; see below for the details
on that.

Bugs/Quirks
===========

- Despite being ecstatic about the Sole Survivor firing a gun, most
  NPCs will still have a voice line triggered which will express
  disapproval.  Just pretend they're saying it sarcastically and
  that you've got a little in-joke with them about it!

Implementation Details
======================

- The game's data already included a "weapon discharge" event that
  companions could react to, so the construction of the mod was 
  super straightforward.  No "vanilla" companions in the game actually
  made use of the event, so this mod adds a new entry to their reaction
  list.
- This mod adds a new "ecstatic" definition for companion reactions,
  to supplement the default hates/dislikes/likes/loves definitions.
  This technically sets the affinity gain to 500, to account for
  mid-playthrough installs.  The "Weapon Discharge" event in the game
  data is set to a "small" reaction, which halves the value, and
  the game likes to remember that "small" setting (even though it's
  happy to recognize changes to other values).  Rather than have one
  version of the mod for new playthroughs and another for mid-
  playthrough, I just kept the "small" signifier and set the value
  to 500, which achieves the +250 affinity bonus.
- We generate the custom message notifications whether or not the
  mod's set to use them.  That way every version of the mod contains
  the same set of Forms, even if the custom notifications aren't
  actually referenced by anything if you choose to use the stock
  `<x> loved that` messages instead.

Installation
============

Use of a mod manager for installation is recommended, and will be the easiest
way to install it.  The fomod configuration will auto-select from the
prebuilt compatibility options (UFO4P + CFM) and give you a nice radio dialog
for which notification type to use.

To install it manually, though, just look through the directory structure
and pick out which `.esp` you want to use.  Copy that into your game dir
alongside all your other mods and such and ensure that it's in your modlist.

Mod Generation
==============

**NOTE:** Running this script is *not necessary* unless you want to generate
a version customized for your specific loaded mod set (such as a mod which
alters Companion NPC forms, or adds a new affinity-capable companion).

See the [`000-generation_scripts`](000-generation_scripts/) directory for the
xEdit script used to generate the mod.  When the mod is installed, you'll
find it in a directory just named `generation_scripts`.  The script *should*
be smart enough to process any mod-added affinity-capable companions in
addition to the vanilla-game companions.

LLMs/"AI"
=========

No LLMs or generative "AI" systems were used during the creation
of this mod; any jankiness or weirdness in the code are entirely
down to my myself.  Given the nature of the modern web, I'm sure
that I received (and possibly even benefitted from) LLM-generated
search results, but no LLM was consulted intentionally.

Image Credits
=============

I created a silly image to go along with the mod, mostly for use
as the header image.  The following mods were used during the
staging of that image:

 - [Pose It](https://www.nexusmods.com/fallout4/mods/24772) (poses `gp6` and `rq34`)
 - [Dave's Poses](https://www.nexusmods.com/fallout4/mods/16800) (poses `g2`, `m28`,
   `m29`, `p14`, `t35`, `t65`, `t83`, `th1`, and `th24`)
 - [Lewd MFG expressions](https://www.nexusmods.com/fallout4/mods/62851) (expression
   `surprise2`)
 - [Screen Archer Menu](https://www.nexusmods.com/fallout4/mods/66047)
 - [powerofthree's Photo Mode](https://www.nexusmods.com/fallout4/mods/88106)

License
=======

- The mod itself is licensed under the [CC0 1.0 (Public Domain)](https://creativecommons.org/public-domain/cc0/)
  license.  ([`LICENSE-mod-CC0.txt`](LICENSE-mod-CC0.txt))
- The xEdit script is licensed under the [Mozilla Public License 2.0](https://www.mozilla.org/en-US/MPL/2.0/),
  which is what the stock xEdit scripts themselves use.  See
  ([`LICENSE-xEdit_Script-MPL2.txt`](000-generation_scripts/LICENSE-xEdit_Script-MPL2.txt))
  for a local copy.

Changelog
=========

**v1.0.1** - *November 27, 2026*
 - Fixed a bug which was preventing the fomod installer script from working
   properly in Vortex.  (No actual changes to the mod; the version in your
   mod manager will still read `v1.0.0`.)

**v1.0.0** - *September 13, 2026*
 - Initial version

