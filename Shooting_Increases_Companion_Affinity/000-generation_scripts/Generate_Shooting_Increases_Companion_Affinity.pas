{
  vim: set expandtab tabstop=2 shiftwidth=2:

  Shooting Increases Companion Affinity Generation Script v1.0.0
  ==============================================================

  This is an xEdit/FO4Edit script which can be used to generate the
  "Shooting Increases Companion Affinity" mod, based on whatever your
  currently-active mod set is.  The objects that the mod alters are
  often touched by larger bugfix mods like UFO4P or Community Fixes
  Merged, and it would be annoying to try and create compatibility
  variants by hand.  So, this mod can be used to streamline that
  process.

  I've tried to make this script as general as possible, to account
  for any random mods which might be present.  Hopefully, this should
  Do The Right Thing for mod-added Affinity-capable companions, and
  shouldn't care if other mods have touched the Followers script
  bindings in other ways, etc.

  There are a couple of configuration options available in the
  `Initialize` function below -- see the comments in there for exactly
  what they all do.

  To run, copy it into xEdit/FO4Edit's `Edit Scripts` directory, and
  then right-click on anything in the lefthand form tree and choose
  "Apply Script."  Choose this script, alter any options that you want,
  and then have at it!  It'll ask you for the name you want to save
  the modfile as.  xEdit doesn't save it out to disk automatically;
  either hit Ctrl-S to save the mod, or just allow it to autosave on
  exit.

  Credits
  =======

  Author: Apocalyptech / https://apocalyptech.com/contact.php

  License
  =======

  This Source Code Form is subject to the terms of the Mozilla Public
  License, v. 2.0. If a copy of the MPL was not distributed with this
  file, You can obtain one at https://mozilla.org/MPL/2.0/.

}
unit userscript;

var
  affinityGain: integer;
  useCustomMessage: boolean;
  customMessage: string;
  reuseModFilename: string;


{
  Initialization, which in our case just means defining a few config vars
  which determine how the rest of the script functions.  See the comments
  for details!
}
function Initialize: integer;
begin

  // How much affinity to gain with each gunshot!  We actually end up storing double
  // this value in the event data, because if the mod is enabled mid-game, the game
  // likes to remember that the event is categorized as a "small" event, even if we
  // change that value, and that halves the value.  Rather than have one version for
  // mid-game installs and another for new-game installs, IMO it makes sense to just 
  // store it as double and leave the size alone.
  affinityGain := 250;

  // We create custom notification messages to replace the stock "<x> loved that"
  // alerts which pop up in the upper-left during affinity-altering events.  The
  // nice thing about them is that they distinguish themselves from the "ordinary"
  // affinity events, but the downside is that our custom messages won't be localized.
  // People playing on non-English localizations may prefer to use the stock
  // notifications instead.  If so, specify `false` here.
  useCustomMessage := true;

  // This is the custom message which will be used if we're set to use custom
  // messages.  This is suffixed to the NPC's name.
  customMessage := ' was absolutely ecstatic about that.';
  //customMessage := ' thought that was the most amazing thing in the world.';
  //customMessage := '''s mind was blown away by that.';
  //customMessage := ' could not believe how awesome that was.';

  // By default we'll create a new modfile each time, but that can be annoying for
  // iterative development since xEdit doesn't have a way to fully remove mods
  // (not even newly-created ones which haven't been saved to disk yet).  To have
  // the script wipe out and re-use an existing mod rather than totally starting
  // from scratch each time, specify the name here.  (If the modfile with this name
  // doesn't exist, we'll still create a new file as per usual.  Note that the
  // xEdit UI unavoidably asks the user for the filename!)
  //reuseModFilename := 'testmod.esp';

  Result := 0;
end;


{
  Set up an override in our generated mod.  Basically just a wrapper around
  wbCopyElementToFile which also ensures that the generated mod has the
  appropriate masters to be able to support the newly-copied form.
}
function OverrideForm(element: IwbElement; destFile: IwbFile): IwbElement;
var
  masters: TStringList;
  i: integer;
begin

  // Figure out what masters are required for this new element
  masters := TStringList.Create;
  ReportRequiredMasters(element, masters, true, true);
  for i := 0 to Pred(masters.Count) do
  begin
    // Add 'em in
    AddMasterIfMissing(destFile, masters[i]);
  end;
  masters.Free();
  
  // Now actually do the copy
  Result := wbCopyElementToFile(element, destFile, false, true);

end;


{
  Edit our AffinityEvents structure.  This is where we're setting the
  CA_Event_DischargeWeapon event's cooldown time to CA_CoolDownDays_Immediate
  (though there's an unavoidable ~10sec cooldown even then).

  Pass in the `followersscript` -> `AffinityEvents` property, and the
  discharge event that we're matching on.
}
function EditAffinityEvents(prop: IwbElement; dischargeEvent: IwbElement): integer;
var
  setDischargeCooldown: boolean;
  foundDischarge: boolean;
  foundDischargeEvent: IwbElement;
  i, j: integer;
  structs: IwbContainer;
  struct: IwbElement;
  members: IwbContainer;
  member: IwbElement;
  cooldownMember: IwbElement;
  memberName: string;
  eventKeyword: integer;
begin

  setDischargeCooldown := false;
  structs := ElementByPath(ElementByPath(prop, 'Value'), 'Array of Struct');
  for i := 0 to Pred(ElementCount(structs)) do
  begin
    struct := ElementByIndex(structs, i);
    foundDischarge := false;
    cooldownMember := Nil;
    for j := 0 to Pred(ElementCount(struct)) do
    begin
      member := ElementByIndex(struct, j);
      memberName := GetEditValue(ElementByPath(member, 'memberName'));
      if memberName = 'EventKeyword' then
      begin
        // Check to see if this is CA_Event_DischargeWeapon [KYWD:000A1B38]
        foundDischargeEvent := LinksTo(ElementByPath(member, 'Value\Object Union\Object v2\FormID'));
        if Equals(foundDischargeEvent, dischargeEvent) then
        begin
          foundDischarge := true;
          if Assigned(cooldownMember) then Break;
        end;
      end
      else if memberName = 'CoolDownDays' then
      begin
        cooldownMember := member;
        if foundDischarge then Break;
      end;
    end;

    if foundDischarge then
    begin
      if Assigned(cooldownMember) then
      begin
        // Set the cooldown to CA_CoolDownDays_Immediate [GLOB:000A1B7C]
        SetNativeValue(ElementByPath(cooldownMember, 'Value\Object Union\Object v2\FormID'), $0A1B7C);
        setDischargeCooldown := true;
        Break;
      end
      else
      begin
        AddMessage(' - Found CA_Event_DischargeWeapon event but no CoolDownDays member!');
        Result := 1;
        Exit;
      end;
    end;
  end;

  // If we didn't find the right struct, fail!
  if not setDischargeCooldown then
  begin
    AddMessage(' - Could not find the CA_Event_DischargeWeapon struct in AffinityEvents');
    Result := 1;
    Exit;
  end;

  Result := 0;
end;


{
  Given a script binding, return the property with the specified name.
  To output error messages (or not), use `outputErrors`.  When working on
  the Followers quest we'll want to show errors, but *not* when we're
  working on NPCs, since we expect the majority of NPCs to *not* be
  Companions, and won't have the script/property.
}
function GetPropertyInScript(script: IwbElement; propNameToFind: string; outputErrors: boolean): IwbElement;
var
  i: integer;
  props: IwbContainer;
  prop: IwbElement;
  propName: string;
begin

  Result := nil;

  props := ElementByPath(script, 'Properties');
  for i := 0 to Pred(ElementCount(props)) do
  begin
    prop := ElementByIndex(props, i);
    propName := GetEditValue(ElementByPath(prop, 'propertyName'));
    if propName = propNameToFind then
    begin
      Result := prop;
      Break;
    end;
  end;

  // If we didn't find the property, fail!
  if not Assigned(Result) then
  begin
    if outputErrors then AddMessage(' - Could not find ' + propNameToFind + ' property in ' + GetEditValue(ElementByPath(script, 'ScriptName')));
    Exit;
  end;

end;


{
  Given a form which contains VMAD/scripts, return the specified property inside
  the specified script name.

  To output error messages (or not), use `outputErrors`.  When working on
  the Followers quest we'll want to show errors, but *not* when we're
  working on NPCs, since we expect the majority of NPCs to *not* be
  Companions, and won't have the script/property.
}
function GetScriptProperty(form: IwbElement; scriptNameToFind: string; propNameToFind: string; outputErrors: boolean): IwbElement;
var
  foundScript: boolean;
  i: integer;
  scripts: IwbContainer;
  script: IwbElement;
  scriptName: string;
begin

  Result := Nil;

  foundScript := false;
  scripts := ElementByPath(ElementBySignature(form, 'VMAD'), 'Scripts');
  for i := 0 to Pred(ElementCount(scripts)) do
  begin
    script := ElementByIndex(scripts, i);
    scriptName := GetEditValue(ElementByPath(script, 'ScriptName'));
    if scriptName = scriptNameToFind then
    begin
      foundScript := true;
      Result := GetPropertyInScript(script, propNameToFind, outputErrors);
      Break;
    end;
  end;

  // If we didn't find the script, fail!
  if not foundScript then
  begin
    if outputErrors then AddMessage(' - Could not find ' + scriptNameToFind + ' in ' + GetEditValue(ElementByPath(form, 'Record Header\FormID')));
    Exit;
  end;

end;


{
  Our edit to the Follower & Companion System Control Quest [QUST:000289E4]
  Namely, in the `followerscript` Script, update the CA_Event_DischargeWeapon event's
  `CoolDownDays` to CA_CoolDownDays_Immediate [GLOB:000A1B7C].

  We're also grabbing the CA_Event_DischargeWeapon KYWD so that we can make use
  of it later, and using that as our return value to indicate success.
}
function EditFollowerQuest(newFile: IwbFile): IwbElement;
var
  mainFile: IwbFile;
  quest: IwbElement;
  prop: IwbElement;

  dischargeEvent: IwbElement;
begin

  Result := Nil;

  // Grab Fallout4.esm
  mainFile := FileByIndex(0);
  if not Assigned(mainFile) then
  begin
    AddMessage(' - Could not load Fallout4.esm for quest edit');
    Exit;
  end;

  // Grab KYWD:000A1B38
  dischargeEvent := RecordByFormId(mainFile, $0A1B38, false);
  if not Assigned(dischargeEvent) then
  begin
    AddMessage(' - Could not find CA_Event_DischargeWeapon [KYWD:000A1B38]');
    Exit;
  end;

  // Grab QUST:000289E4
  quest := RecordByFormId(mainFile, $0289E4, false);
  if not Assigned(quest) then
  begin
    AddMessage(' - Could not find [QUST:000289E4]');
    Exit;
  end;

  // Grab the winning override for that quest and then base our own override on that
  quest := OverrideForm(WinningOverride(quest), newFile);

  // Now loop through scripts to find the right one
  prop := GetScriptProperty(quest, 'followersscript', 'AffinityEvents', true);
  if not Assigned(prop) then
  begin
    AddMessage(' - Could not make the proper edits to our follower quest!');
    Exit;
  end;
  if EditAffinityEvents(prop, dischargeEvent) <> 0 then
  begin
    AddMessage(' - Errors while trying to edit quest!');
    Exit;
  end;

  // If we got here, everything is good, so return our dischargeEvent.
  Result := dischargeEvent;
end;


{
  Given an input string, replace anything non-alphanumeric with underscores.
  Honestly this is very unlikely to be necessary, but I like to do it
  regardless.

  Relatedly: holy fuck, this was annoying.  The version of Pascal used in
  xEdit doesn't support doing nice things like `letter in ['a'..'z']`,
  and I just kept running into problem after problem while trying to handle
  it "properly."  I ended up with this stupid implementation after a fair
  bit of frustration, and I kind of hate it.
}
function NameToEDID(input: string): string;
var
  i: integer;
  letter: char;
  letterVal: longint;
  output: string;
begin
  output := '';

  for i := 1 to Length(input) do
  begin
    letter := input[i];
    letterVal := Ord(letter);
    if (
      ((letterVal >= 65) and (letterVal <= 90)) or
      ((letterVal >= 97) and (letterVal <= 122)) or
      ((letterVal >= 48) and (letterVal <= 57))
      ) then
    begin
      output := output + letter;
    end
    else
    begin
      output := output + '_';
    end;
  end;

  Result := output;
end;


{
  Does our NPC edits!  This is, clearly, not at all broken out into smaller
  funcs.  It is wild, untamed code!  Partly that's just 'cause various bits
  of this kind of relate to each other weirdly, and also just 'cause I got
  lazy by this point.  c'est la vie.

  Anyway, pass in the new mod file we're generating, the "ecstatic" GLOB
  that we'll we using to boost affinity, and the weapon-discharge event.

  This function's main function is to add in a new event trigger for weapon
  discharging.  It will also create a series of custom notification messages
  as alternatives to the default "<x> loved that" messages.  Depending on
  the configuration in the `Initialization` function, we might not actually
  hook the NPC in to those messages, but wanted to create them regardless.

  If the script happens to encounter an NPC which already had a
  weapon-discharge event set up, it'll edit that structure instead
  of creating a whole new one.  (That's mostly just to support hypothetical
  mod-added Affinity-enabled companions who may already have something set
  up for weapon discharging, though it also lets us properly generate new
  versions of the mod even if there's already a version of the mod active
  in the modlist.)
}
function EditNPCs(newFile: IwbFile; ecstaticGlobal: IwbElement; dischargeEvent: IwbElement): integer;
var
  i, j, k, l: integer;
  modFile: IwbFile;
  modFilename: string;
  npcs: IwbGroupRecord;
  npc: IwbElement;
  prop: IwbElement;

  structs: IwbContainer;
  struct: IwbElement;
  messageToDisplay: IwbElement;
  messageToDisplayName: string;

  member: IwbElement;
  memberName: string;

  eventKeyword: IwbElement;
  foundDischargeStruct: IwbElement;

  newDischargeStruct: IwbElement;
  newMember: IwbElement;

  npcName: string;
  npcShort: string;
  mesgGroup: IwbGroupRecord;
  newMesg: IwbElement;
  messageText: string;
begin

  // Create our NPC_ top-level GRUP
  Add(newFile, 'NPC_', true);

  // Loop through all loaded mods looking for companionable NPCs
  for i := 0 to Pred(FileCount()) do
  begin
    modFile := FileByIndex(i);
    modFilename := GetFileName(modFile);

    // Grab the NPC_ GRUP and iterate
    npcs := GroupBySignature(modFile, 'NPC_');
    if not Assigned(npcs) then Continue;

    for j := 0 to Pred(ElementCount(npcs)) do
    begin

      // Only process if this is the master record for the NPC
      // (this way we're not processing the NPC more than once, as
      // other mods override it).  We do grab the winning override
      // afterwards, though.
      npc := ElementByIndex(npcs, j);
      if not IsMaster(npc) then Continue;
      npc := WinningOverride(npc);

      // Get the EventData_Array property of the companionactorscript script, if possible.
      // Most NPCs won't have this, obviously, so we're skipping over a lot
      prop := GetScriptProperty(npc, 'companionactorscript', 'EventData_Array', false);
      if not Assigned(prop) then Continue;

      // If we got here, we've got an NPC who can be a companion.  Report on it!
      AddMessage(' - Found companionable NPC: ' + Name(npc));

      // Add a new Master in if we need to, and create the override
      npc := OverrideForm(npc, newFile);

      // Somewhat stupidly, we'll also have to *re-find* our EventData_Array property now,
      // since our old reference is pointed back at the data that we now want to override.
      prop := GetScriptProperty(npc, 'companionactorscript', 'EventData_Array', false);

      // Loop through the existing events looking for two things:
      //  1) An Event_Keyword of: CA_Event_DischargeWeapon [KYWD:000A1B38]
      //     No vanilla-game NPC has one, but I'd theoretically like
      //     this mod to support modded Companions who *might* define
      //     that already.  So I'm looking for it.
      //  2) An event whose Message_to_Display uses a message whose name
      //     ends in `_Loves`.  This works for all "vanilla" NPCs; if there
      //     are mod-added NPCs out there it's possible they may not conform
      //     to that convention, but we'll cross that bridge if we ever get
      //     to it.  (Which, y'know, feels awfully unlikely.)
      messageToDisplay := Nil;
      foundDischargeStruct := Nil;
      structs := ElementByPath(ElementByPath(prop, 'Value'), 'Array of Struct');
      for k := 0 to Pred(ElementCount(structs)) do
      begin
        struct := ElementByIndex(structs, k);
        for l := 0 to Pred(ElementCount(struct)) do
        begin
          member := ElementByIndex(struct, l);
          memberName := GetEditValue(ElementByPath(member, 'memberName'));
          if memberName = 'Message_to_Display' then
          begin
            if not Assigned(messageToDisplay) then
            begin
              messageToDisplay := LinksTo(ElementByPath(member, 'Value\Object Union\Object v2\FormID'));
              messageToDisplayName := GetEditValue(ElementBySignature(messageToDisplay, 'EDID'));
              if Copy(messageToDisplayName, Length(messageToDisplayName)-5, 6) = '_Loves' then
              begin
                // This is the one we want; break out before it's reset to Nil
                Break;
              end;
              messageToDisplay := Nil;
            end;
          end
          else if memberName = 'Event_Keyword' then
          begin
            if not Assigned(foundDischargeStruct) then
            begin
              eventKeyword := LinksTo(ElementByPath(member, 'Value\Object Union\Object v2\FormID'));
              if Equals(eventKeyword, dischargeEvent) then
              begin
                AddMessage('   - Found existing CA_Event_DischargeWeapon structure!  Editing that instead of adding a new one.');
                foundDischargeStruct := struct;
                Break;
              end;
            end;
          end;
        end;
      end;

      // Construct our custom messages!  We're doing this whether or not we've been
      // told to actually *use* those messages, because I'd like all versions of
      // the mod to contain the same forms (in the exceptionally unlikely event that
      // someone in the future decides to override this mod and doesn't want to have
      // to deal with multiple versions).
      //
      // First, grab the NPC's name.  This works just fine for most companions, but *not* Curie.
      // That's down to the body-swap thing.  The "main" companion record is [NPC_:00027686],
      // which doesn't actually have a FULL or SHRT record.  There's some shenanigans in
      // there to spawn either her robot body or synth body ([NPC_:001846CB] or
      // [NPC_:001647C6], respectively), and *those* are the ones which have FULL/SHRT
      // defined.  IMO it's not worth trying to programmatically figure that out; we're
      // just going to hardcode Curie's name and then read everyone's else more properly.
      // Technically the way we're comparing on FormID on here could lead to collisions
      // with mod-added companions, but IMO that's vanishingly unlikely, so I'm not going
      // to worry about it.
      newMesg := Nil;
      if FixedFormID(npc) = $027686 then
      begin
        npcName := 'Curie';
        npcShort := 'Curie';
      end
      else
      begin
        // For most NPCs I'd actually prefer to use SHRT (if defined), but X6-88's SHRT
        // is just `X6`, which looks weird.  I don't want to hardcode any more than I
        // have to, so I'm just settling on using FULL, even if that does mean that
        // the custom message will use full names like "Nick Valentine" and "Paladin Danse."
        npcName := GetEditValue(ElementBySignature(npc, 'FULL'));
        npcShort := GetEditValue(ElementBySignature(npc, 'SHRT'));
        if not Assigned(npcShort) then
        begin
          npcShort := npcName;
        end;
      end;

      // Ensure we've got a name to use
      if ((Assigned(npcName)) and (npcName <> '')) then
      begin

        // Report
        if useCustomMessage then AddMessage('   - Creating a custom reaction message')
        else AddMessage('   - Creating a custom reaction message (though it will not be actually used)');

        // Add our top-level MESG GRUP if it doesn't already exist
        mesgGroup := GroupBySignature(newFile, 'MESG');
        if not Assigned(mesgGroup) then
        begin
          mesgGroup := Add(newFile, 'MESG', true);
        end;

        // Create the new message
        messageText := npcName + customMessage;
        newMesg := Add(mesgGroup, 'MESG', true);
        SetEditValue(Add(newMesg, 'EDID', true), 'CA_' + NameToEDID(npcShort) + '_Ecstatic');
        SetEditValue(ElementBySignature(newMesg, 'DESC'), messageText);
        SetEditValue(Add(newMesg, 'FULL', true), messageText);
        SetElementNativeValues(ElementBySignature(newMesg, 'DNAM'), 'Message Box', false);
        SetNativeValue(ElementBySignature(newMesg, 'TNAM'), 2);

      end
      else
      begin

        AddMessage('   - Tried to create a custom reaction message but couldn''t figure out NPC name.  Using the stock "loves" message');

      end;

      // If we've been told to use custom messages, do so (if possible)!
      if useCustomMessage and Assigned(newMesg) then
      begin
          messageToDisplay := newMesg;
      end;

      // If we don't have a message to display, we can't continue
      if not Assigned(messageToDisplay) then
      begin
        AddMessage('   - Could not find message to display on activation');
        Result := 1;
        Exit;
      end;

      // Okay, either add a new event or modify the existing one
      if Assigned(foundDischargeStruct) then
      begin
        // We found a struct which already defined a CA_Event_DischargeWeapon action.
        // We'll just go ahead and edit the existing one to suit.
        for l := 0 to Pred(ElementCount(foundDischargeStruct)) do
        begin
          member := ElementByIndex(foundDischargeStruct, l);
          memberName := GetEditValue(ElementByPath(member, 'memberName'));
          if memberName = 'Disposition_Global' then
          begin
            SetElementEditValues(member, 'Value\Object Union\Object v2\FormID', Name(ecstaticGlobal));
          end
          else if memberName = 'Message_to_Display' then
          begin
            SetElementEditValues(member, 'Value\Object Union\Object v2\FormID', Name(messageToDisplay));
          end;
        end;
      end
      else
      begin
        // Create a new event
        newDischargeStruct := Add(structs, '', true);

        // Disposition_Global
        newMember := Add(newDischargeStruct, '', true);
        SetEditValue(ElementByPath(newMember, 'memberName'), 'Disposition_Global');
        SetEditValue(ElementByPath(newMember, 'Type'), 'Object');
        SetElementEditValues(newMember, 'Value\Object Union\Object v2\FormID', Name(ecstaticGlobal));

        // Event_Keyword
        newMember := Add(newDischargeStruct, '', true);
        SetEditValue(ElementByPath(newMember, 'memberName'), 'Event_Keyword');
        SetEditValue(ElementByPath(newMember, 'Type'), 'Object');
        SetElementEditValues(newMember, 'Value\Object Union\Object v2\FormID', Name(dischargeEvent));

        // Message_to_Display
        newMember := Add(newDischargeStruct, '', true);
        SetEditValue(ElementByPath(newMember, 'memberName'), 'Message_to_Display');
        SetEditValue(ElementByPath(newMember, 'Type'), 'Object');
        SetElementEditValues(newMember, 'Value\Object Union\Object v2\FormID', Name(messageToDisplay));

      end;

    end;

  end;

  Result := 0;
end;


{
  Wipes (mostly) all contents of an existing mod file, to bring it
  back to a clean slate that we can start with, rather than creating
  a new file from scratch.  Note that this does leave most of the
  mod header data intact, though it *does* clear out Masters and the
  SNAM description, and sets the `HEDR\Next Object ID` back down to
  1.  Returns Nil if the file could not be found.
}
function WipeExistingMod(modFilename: string): IwbFile;
var
  i, j: integer;
  loopFile: IwbFile;
  loopFilename: string;
  foundFile: boolean;
  group: IwbElement;
  header: IwbElement;
begin

  Result := Nil;

  foundFile := false;
  for i := 0 to Pred(FileCount()) do
  begin
    loopFile := FileByIndex(i);
    if GetFileName(loopFile) = modFilename then
    begin
      foundFile := true;
      Break;
    end;
  end;

  if foundFile and Assigned(loopFile) then
  begin
    // This is the file we want
    Result := loopFile;

    // The first element is the file header -- keep that!
    // The other elements are the top-level groups, by form type
    for i := Pred(ElementCount(loopFile)) downto 1 do
    begin
      group := ElementByIndex(loopFile, i);
      for j := Pred(ElementCount(group)) downto 0 do
      begin
        // So -- neither RemoveByIndex nor RemoveElement seem to actually update xEdit's
        // internal data structures properly after removal.  Future calls to stuff like
        // WinningOverride() will provide invalid pointers (ie: there's a *ghost* of the
        // deleted element still hanging around somewhere), and trying to do operations on
        // that pointer can result in things like "Access violation" errors.  Thankfully,
        // a more-basic `Remove()` seems to do the trick!  That's what I get for trying to
        // make things slightly easier on xEdit, I suppose.
        //RemoveByIndex(group, j, true);
        //RemoveElement(group, ElementByIndex(group, j));
        Remove(ElementByIndex(group, j));
      end;
      //RemoveByIndex(loopFile, i, true);
      //RemoveElement(loopFile, ElementByIndex(loopFile, i));
      Remove(ElementByIndex(loopFile, i));
    end;

    // Clean masters
    CleanMasters(loopFile);

    // Remove SNAM Description
    group := ElementByIndex(loopFile, 0);
    RemoveElement(group, ElementBySignature(group, 'SNAM'));

    // Reset "Next Object ID" to 1
    // (no clue if this *actually* does anything useful, though it does at least
    // seem to set the value)
    SetNativeValue(ElementByPath(group, 'HEDR\Next Object ID'), 1);

    // May as well report
    AddMessage(' - Wiped contents of ' + GetFileName(loopFile));
  end;
  
end;


{
  The "finalize" function, which is actually where all of our work takes place.
}
function Finalize: integer;
var
  newFile: IwbFile;
  fileHeader: IwbElement;

  dischargeEvent: IwbElement;
  ecstaticGlobal: IwbElement;

begin

  AddMessage('Beginning mod creation!');
  AddMessage('-------------------------------');

  // Either wipe the contents of an existing mod that we're iterating over, or
  // create a new modfile.
  newFile := Nil;
  if Assigned(reuseModFilename) then
  begin
    AddMessage('Attempting to re-use ' + reuseModFilename);
    newFile := WipeExistingMod(reuseModFilename);
    if not Assigned(newFile) then
    begin
      AddMessage(' - ' + reuseModFilename + ' was not found, creating a new file anyway');
    end;
  end;
  if not Assigned(newFile) then
  begin
    // Create a new file, though *without* the initial ESL flag, since that actually
    // seems to force a .esl extension, which I don't want.
    AddMessage('Creating a new modfile');
    newFile := AddNewFile(False);
    if not Assigned(newFile) then
    begin
      AddMessage(' - Could not create new ESP file');
      Result := 1;
      Exit;
    end;
  end;

  AddMessage('Adding header information');

  // Now set the ESL flag
  SetElementNativeValues(ElementByIndex(newFile, 0), 'Record Header\Record Flags\ESL', true);

  // Add Fallout4.esm as a master.  Without a master our new forms start at 800 instead
  // of 001.  Which, honestly, is fine, but the version of this mod that I made "manually"
  // in xEdit had CA_Event_Ecstatic at FExxx001 and I wanted to keep the script-generated
  // version fully compatible.
  AddMasterIfMissing(newFile, 'Fallout4.esm');

  // Add in some metadata
  fileHeader := ElementByIndex(newFile, 0);
  SetEditValue(ElementBySignature(fileHeader, 'CNAM'), 'Apocalyptech');
  SetEditValue(
    Add(fileHeader, 'SNAM', True),
    'Causes companions to go wild for firing guns in safe spaces'
    );
  AddMessage(' - Done!');

  // Now: create a new global to define how much affinity an "ecstatic" event is worth
  AddMessage('Adding new CA_Event_Ecstatic GLOB');
  ecstaticGlobal := Add(Add(newFile, 'GLOB', true), 'GLOB', true);
  if not Assigned(ecstaticGlobal) then
  begin
    AddMessage(' - Could not add new Ecstatic GLOB');
    Result := 1;
    Exit;
  end;
  SetEditValue(Add(ecstaticGlobal, 'EDID', true), 'CA_Event_Ecstatic');
  SetEditValue(ElementBySignature(ecstaticGlobal, 'FNAM'), 'Float');
  SetEditValue(ElementBySignature(ecstaticGlobal, 'FLTV'), affinityGain*2);
  AddMessage(' - Done!');

  // Next up: do our edit to the follower quest
  AddMessage('Editing Follower Quest');
  dischargeEvent := EditFollowerQuest(newFile);
  if not Assigned(dischargeEvent) then
  begin
    AddMessage(' - Aborting, can''t continue without CA_Event_DischargeWeapon');
    Result := 1;
    Exit;
  end;
  AddMessage(' - Done!');

  // Next up: Editing the NPCs themselves
  AddMessage('Editing NPCs');
  EditNPCs(newFile, ecstaticGlobal, dischargeEvent);
  AddMessage(' - Done!');

  // And finally, clean out (and possibly sort) any masters added
  AddMessage('Final housekeeping');
  CleanMasters(newFile);
  SortMasters(newFile);
  AddMessage(' - Done!');

  AddMessage('Mod should be ready to go!');
  AddMessage('-------------------------------');
  Result := 0;
end;

end.
