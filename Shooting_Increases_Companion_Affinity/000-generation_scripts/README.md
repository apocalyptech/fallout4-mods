Shooting Increases Companion Affinity Generation Script
=======================================================

This is an [xEdit/FO4Edit](https://www.nexusmods.com/fallout4/mods/2737)
script which can be used to generate the "Shooting Increases Companion
Affinity" mod, based on whatever your currently-active mod set is.  The objects
that the mod alters are often touched by larger bugfix mods like UFO4P or
Community Fixes Merged, and it would be annoying to try and create
compatibility variants by hand.  So, this mod can be used to streamline that
process.

I've tried to make this script as general as possible, to account
for any random mods which might be present.  Hopefully, this should
Do The Right Thing for mod-added Affinity-capable companions, and
shouldn't care if other mods have touched the Followers script
bindings in other ways, etc.

There are a couple of configuration options available in the
`Initialize` function below -- see the comments in there for exactly
what they all do.

Generation
==========

To run, copy it into xEdit/FO4Edit's `Edit Scripts` directory, and
then right-click on anything in the lefthand form tree and choose
"Apply Script."  Choose this script, alter any options that you want,
and then have at it!  It'll ask you for the name you want to save
the modfile as.  xEdit doesn't save it out to disk automatically;
either hit Ctrl-S to save the mod, or just allow it to autosave on
exit.

LLMs/"AI"
=========

No LLMs or generative "AI" systems were used during the creation
of this mod; any jankiness or weirdness in the code are entirely
down to my myself.  Given the nature of the modern web, I'm sure
that I received (and possibly even benefitted from) LLM-generated
search results, but no LLM was consulted intentionally.

License
=======

The xEdit script is licensed under the [Mozilla Public License
2.0](https://www.mozilla.org/en-US/MPL/2.0/), which is what the
stock xEdit scripts themselves use.  See
[`LICENSE-xEdit_Script-MPL2.txt`](LICENSE-xEdit_Script-MPL2.txt)
for a local copy.

