#CS ===========================================================================
; Author: TDawg
; Contributor: Gahais
; Copyright 2025 caustic-kronos
;
; Licensed under the Apache License, Version 2.0 (the 'License');
; you may not use this file except in compliance with the License.
; You may obtain a copy of the License at
; http://www.apache.org/licenses/LICENSE-2.0
;
; Unless required by applicable law or agreed to in writing, software
; distributed under the License is distributed on an 'AS IS' BASIS,
; WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
; See the License for the specific language governing permissions and
; limitations under the License.
#CE ===========================================================================

#include-once
#include '../../lib/GWA2_ID_Maps.au3'
#include '../../lib/GWA2_ID.au3'
#include '../../lib/GWA2.au3'
#include '../../lib/Utils-Agents.au3'
#include '../../lib/Utils-Console.au3'
#include '../../lib/Utils-Storage.au3'
#include '../../lib/Utils.au3'


; ==== Constants ====
Global Const $FROGGY_FARM_INFORMATIONS = 'For best results, do not cheap out on heroes' & @CRLF _
	& 'Testing was done with a ROJ monk and an adapted mesmerway (1 E-surge replaced by a ROJ, ineptitude replaced by blinding surge)' & @CRLF _
	& 'I recommend using a range build to avoid pulling extra groups in crowded rooms' & @CRLF _
	& '32mn average in NM' & @CRLF _
	& '41mn average in HM with consets (automatically used if HM is on)'

Global Const $ID_FROGGY_QUEST = $ID_QUEST_GIRIFFS_WAR
;Global Const $ID_FROGGY_QUEST = $ID_QUEST_TEKKS_WAR

Global Const $FROGGY_FARM_DURATION = 40 * 60 * 1000
Global Const $MAX_FROGGY_FARM_DURATION = 60 * 60 * 1000
; The run is considered failed when the party wiped more than this number of times (the shared IsRunFailed limit is 5)
Global Const $MAX_FROGGY_PARTY_WIPES = 10

Global $froggy_farm_setup = False

;~ Main method to farm Froggy
Func FroggyFarm()
	If Not $froggy_farm_setup Then SetupFroggyFarm()
	Return FroggyFarmLoop()
EndFunc


;~ Froggy farm setup
Func SetupFroggyFarm()
	Info('Setting up farm')
	TravelToOutpost($ID_GADDS_ENCAMPMENT, $district_name)
	SetDisplayedTitle($ID_ASURA_TITLE)
	SwitchToHardModeIfEnabled()
	While Not $froggy_farm_setup
		If RunToBogroot() == $FAIL Then ContinueLoop
		$froggy_farm_setup = True
	WEnd
	Info('Preparations complete')
	Return $SUCCESS
EndFunc


Func RunToBogroot()
	TravelToOutpost($ID_GADDS_ENCAMPMENT, $district_name)
	ResetFailuresCounter()
	Info('Making way to portal')
	UseCitySpeedBoost()
	MoveTo(-10018, -21892)
	Local $mapLoaded = False
	While Not $mapLoaded
		MoveTo(-9550, -20400)
		Move(-9451, -19766)
		RandomSleep(2000)
		$mapLoaded = WaitMapLoading($ID_SPARKFLY_SWAMP)
	WEnd
	Info('Making way to Bogroot')
	AdlibRegister('TrackPartyStatus', 10000)
	While Not IsFroggyRunFailed() And Not IsAgentInRange(GetMyAgent(), 4671, 7094, 1250)
		WaitUntilPartyAlive()
		UseSummoningStone()
		MoveAggroAndKillInRange(-4559, -14406, 'I majored in pain, with a minor in suffering', $PLAYER_AGGRO_RANGE)
		MoveAggroAndKillInRange(-5204, -9831, 'Youre dumb! Youll die, and youll leave a dumb corpse!', $PLAYER_AGGRO_RANGE)
		MoveAggroAndKillInRange(-928, -8699, 'I am fire! I am war! What are you?', $PLAYER_AGGRO_RANGE)
		MoveAggroAndKillInRange(4200, -4897, 'Praise Joko!', $PLAYER_AGGRO_RANGE)
		MoveAggroAndKillInRange(4671, 7094, 'I can outrun a centaur', $PLAYER_AGGRO_RANGE)
	WEnd

	While Not IsFroggyRunFailed() And Not IsAgentInRange(GetMyAgent(), 12280, 22585, 1250)
		WaitUntilPartyAlive()
		UseSummoningStone()
		MoveAggroAndKillInRange(11025, 11710, 'Wow. Thats quality armor.', $PLAYER_AGGRO_RANGE)
		MoveAggroAndKillInRange(14624, 19314, 'By Ogdens Hammer, what savings!', $PLAYER_AGGRO_RANGE)
		MoveAggroAndKillInRange(14650, 19417, 'More violets I say. Less violence', $PLAYER_AGGRO_RANGE)
		MoveAggroAndKillInRange(12280, 22585, 'Guild wars 2 is actually great, you know?', $PLAYER_AGGRO_RANGE)
	WEnd
	AdlibUnRegister('TrackPartyStatus')
	Return IsFroggyRunFailed() ? $FAIL : $SUCCESS
EndFunc


;~ Farm loop
Func FroggyFarmLoop()
	ResetFailuresCounter()
	AdlibRegister('TrackPartyStatus', 10000)
	GetRewardRefreshAndTakeFroggyQuest()
	; Failure return delayed after adlib function deregistered
	If (ClearFroggyFloor1() == $FAIL Or ClearFroggyFloor2() == $FAIL) Then $froggy_farm_setup = False
	AdlibUnRegister('TrackPartyStatus')
	If Not $froggy_farm_setup Then Return $FAIL

	Info('Waiting for timer end')
	Sleep(190000)
	While Not WaitMapLoading($ID_SPARKFLY_SWAMP)
		Sleep(500)
	WEnd
	Info('Finished Run')
	Return $SUCCESS
EndFunc


;~ Take quest rewards, refresh quest by entering dungeon and exiting it, then take quest again and reenter dungeon
;~ This is Giriff War version. To use Tekk War quest instead, replace:
;~ GoToNPC(GetNearestNPCToCoords(12308, 22836)) -> GoToNPC(GetNearestNPCToCoords(12500, 22648))
;~ Dialog(0x832207) -> Dialog(0x833907)
;~ Dialog(0x832201) -> Dialog(0x833901)
;~ Dialog(0x832205) -> Dialog(0x833905)
Func GetRewardRefreshAndTakeFroggyQuest()
	MoveTo(12061, 22485)
	Local $questNPC = GetNearestNPCToCoords(12308, 22836)
	TakeQuestReward($questNPC, $ID_FROGGY_QUEST, 0x832207)

	Info('Get in dungeon to reset quest')
	MoveTo(12228, 22677)
	MoveTo(12470, 25036)
	Local $mapLoaded = False
	While Not $mapLoaded
		MoveTo(12968, 26219)
		Move(13097, 26393)
		RandomSleep(2000)
		$mapLoaded = WaitMapLoading($ID_BOGROOT_GROWTHS_LVL_1)
	WEnd

	Info('Get out of dungeon to reset quest')
	$mapLoaded = False
	While Not $mapLoaded
		MoveTo(14876, 632)
		Move(14700, 450)
		RandomSleep(2000)
		$mapLoaded = WaitMapLoading($ID_SPARKFLY_SWAMP)
	WEnd

	MoveTo(12061, 22485)
	; after rezoning quest npc agent could have changed so getting quest npc again
	$questNPC = GetNearestNPCToCoords(12308, 22836)
	TakeQuest($questNPC, $ID_FROGGY_QUEST, 0x832201)
	; This is not taking the quest, this is validating the first step of it
	Info('Talk to Tekk/Giriff if already had quest')
	For $i = 1 To 2
		GoToNPC($questNPC)
		PingSleep(1000)
		Dialog(0x832205)
		PingSleep(1000)
	Next

	Info('Get back in')
	MoveTo(12228, 22677)
	MoveTo(12470, 25036)
	$mapLoaded = False
	While Not $mapLoaded
		MoveTo(12968, 26219)
		Move(13097, 26393)
		RandomSleep(2000)
		$mapLoaded = WaitMapLoading($ID_BOGROOT_GROWTHS_LVL_1)
	WEnd
EndFunc


;~ Clear Froggy floor 1
Func ClearFroggyFloor1()
	Info('------------------------------------')
	Info('First floor')
	If IsHardmodeEnabled() Then UseConset()

	While Not IsFroggyRunFailed() And Not IsAgentInRange(GetMyAgent(), 6078, 4483, 1250)
		If CheckStuck('Froggy Floor 1 - First loop', $MAX_FROGGY_FARM_DURATION) == $FAIL Then Return $FAIL
		WaitUntilPartyAlive()
		UseMoraleConsumableIfNeeded()
		UseSummoningStone()
		MoveAggroAndKillInRange(17619, 2687, 'Moving near duo', $PLAYER_AGGRO_RANGE)
		MoveAggroAndKillInRange(18168, 4788, 'Killing one from duo', $PLAYER_AGGRO_RANGE)
		MoveAggroAndKillInRange(18880, 7749, 'Triggering beacon 1', $PLAYER_AGGRO_RANGE)

		Info('Getting blessing')
		MoveTo(19063, 7875)
		GoToNPC(GetNearestNPCToCoords(19058, 7952))
		RandomSleep(250)
		Dialog(0x84)
		RandomSleep(250)

		MoveAggroAndKillInRange(13080, 7822, 'Moving towards nettles cave', $PLAYER_AGGRO_RANGE)
		MoveAggroAndKillInRange(9946, 6963, 'Nettles cave', $PLAYER_AGGRO_RANGE)
		MoveAggroAndKillInRange(6078, 4483, 'Nettles cave exit group', $PLAYER_AGGRO_RANGE)
	WEnd

	While Not IsFroggyRunFailed() And Not IsAgentInRange(GetMyAgent(), -1501, -8590, 1250)
		If CheckStuck('Froggy Floor 1 - Second loop', $MAX_FROGGY_FARM_DURATION) == $FAIL Then Return $FAIL
		WaitUntilPartyAlive()
		UseMoraleConsumableIfNeeded()
		UseSummoningStone()
		MoveAggroAndKillInRange(4960, 1984, 'Triggering beacon 2', $PLAYER_AGGRO_RANGE)
		MoveAggroAndKillInRange(3567, -278, 'Massive frog cave', $PLAYER_AGGRO_RANGE)
		MoveAggroAndKillInRange(1763, -607, 'Im getting buried here!', $PLAYER_AGGRO_RANGE)
		MoveAggroAndKillInRange(224, -2238, 'Massive frog cave exit', $PLAYER_AGGRO_RANGE)
		MoveAggroAndKillInRange(-1175, -4994, 'Moving through poison jets', $PLAYER_AGGRO_RANGE)
		MoveAggroAndKillInRange(-115, -8569, 'Ragna-rock n roll!', $PLAYER_AGGRO_RANGE)
		MoveAggroAndKillInRange(-1501, -8590, 'Triggering beacon 3', $PLAYER_AGGRO_RANGE)
	WEnd

	While Not IsFroggyRunFailed() And Not IsAgentInRange(GetMyAgent(), 7171, -17934, 1250)
		If CheckStuck('Froggy Floor 1 - Third loop', $MAX_FROGGY_FARM_DURATION) == $FAIL Then Return $FAIL
		WaitUntilPartyAlive()
		UseMoraleConsumableIfNeeded()
		UseSummoningStone()
		MoveAggroAndKillInRange(-115, -8569, 'You played two hours and died like this?!', $PLAYER_AGGRO_RANGE)
		MoveAggroAndKillInRange(1966, -11018, 'Last cave entrance', $PLAYER_AGGRO_RANGE)
		MoveAggroAndKillInRange(5775, -12761, 'Youre interrupting my calculations', $PLAYER_AGGRO_RANGE)
		MoveAggroAndKillInRange(6125, -15820, 'Commander, a word...', $PLAYER_AGGRO_RANGE)
		Info('Last cave exit')
		MoveTo(7171, -17934)
	WEnd
	If IsFroggyRunFailed() Then Return $FAIL

	Info('Going through portal')
	Local $mapLoaded = False
	While Not $mapLoaded
		If CheckStuck('Froggy Floor 1 - Getting through portal', $MAX_FROGGY_FARM_DURATION) == $FAIL Then Return $FAIL
		MoveTo(7171, -17934)
		Move(7600, -19100)
		RandomSleep(2000)
		$mapLoaded = WaitMapLoading($ID_BOGROOT_GROWTHS_LVL_2)
	WEnd
	Return $SUCCESS
EndFunc


;~ Clear Froggy floor 2
Func ClearFroggyFloor2()
	Info('------------------------------------')
	Info('Second floor')
	If IsHardmodeEnabled() Then UseConset()
	UseSummoningStone()

	While Not IsFroggyRunFailed() And Not IsAgentInRange(GetMyAgent(), -719, 11140, 1250)
		If CheckStuck('Froggy Floor 2 - First loop', $MAX_FROGGY_FARM_DURATION) == $FAIL Then Return $FAIL
		WaitUntilPartyAlive()
		Info('Getting blessing')
		MoveTo(-11072, -5522)
		GoToNPC(GetNearestNPCToCoords(-11055, -5533))
		RandomSleep(250)
		Dialog(0x84)
		RandomSleep(250)

		UseMoraleConsumableIfNeeded()
		UseSummoningStone()
		MoveAggroAndKillInRange(-10931, -4584, 'Moving in cave', $PLAYER_AGGRO_RANGE)
		MoveAggroAndKillInRange(-10121, -3175, 'Moving near river ', $PLAYER_AGGRO_RANGE)
		MoveAggroAndKillInRange(-9646, -1005, 'Going through river ', $PLAYER_AGGRO_RANGE)
		MoveAggroAndKillInRange(-8548, 601, 'Moving to incubus cave', $PLAYER_AGGRO_RANGE)
		MoveAggroAndKillInRange(-7217, 3353, 'Incubus cave entrance', $PLAYER_AGGRO_RANGE)
		MoveAggroAndKillInRange(-8229, 5519, 'Wololo', $PLAYER_AGGRO_RANGE)
		MoveAggroAndKillInRange(-9434, 8479, 'Help! The crusaders are attacking our trade routes!', $PLAYER_AGGRO_RANGE)
		MoveAggroAndKillInRange(-8182, 10187, 'La Hire wishes to kill something', $PLAYER_AGGRO_RANGE)
		MoveAggroAndKillInRange(-6440, 11526, 'The blood on La Hires sword is almost dry!', $PLAYER_AGGRO_RANGE)
		MoveAggroAndKillInRange(-3963, 10050, 'It is a good day for La Hire to die... ', $PLAYER_AGGRO_RANGE)
		MoveAggroAndKillInRange(-1992, 11950, 'Ill be back, Saracen dogs!', $PLAYER_AGGRO_RANGE)
		MoveAggroAndKillInRange(-719, 11140, 'Triggering incubus cave exit beacon', $PLAYER_AGGRO_RANGE)
	WEnd

	While Not IsFroggyRunFailed() And Not IsAgentInRange(GetMyAgent(), 8398, 4358, 1250)
		If CheckStuck('Froggy Floor 2 - Second loop', $MAX_FROGGY_FARM_DURATION) == $FAIL Then Return $FAIL
		WaitUntilPartyAlive()
		UseMoraleConsumableIfNeeded()
		UseSummoningStone()
		MoveAggroAndKillInRange(3130, 12731, 'Beetle zone', $PLAYER_AGGRO_RANGE)
		MoveAggroAndKillInRange(3535, 13860, 'Aiur will be restored', $PLAYER_AGGRO_RANGE)
		MoveAggroAndKillInRange(5717, 13357, 'Eternal obedience', $PLAYER_AGGRO_RANGE)
		MoveAggroAndKillInRange(6945, 9820, 'Beetle zone exit', $PLAYER_AGGRO_RANGE)
		MoveAggroAndKillInRange(8117, 7465, 'Gokir fight', $PLAYER_AGGRO_RANGE)
		MoveAggroAndKillInRange(8398, 4358, 'Triggering beacon 2', $PLAYER_AGGRO_RANGE)
	WEnd

	While Not IsFroggyRunFailed() And Not IsAgentInRange(GetMyAgent(), 19597, -11553, 1250)
		If CheckStuck('Froggy Floor 2 - Third loop', $MAX_FROGGY_FARM_DURATION) == $FAIL Then Return $FAIL
		WaitUntilPartyAlive()
		UseMoraleConsumableIfNeeded()
		UseSummoningStone()
		MoveAggroAndKillInRange(9829, -1175, 'The Death Fleet descends', $PLAYER_AGGRO_RANGE)
		MoveAggroAndKillInRange(10932, -5203, 'I hear and obey', $PLAYER_AGGRO_RANGE)
		MoveAggroAndKillInRange(13305, -6475, 'Target in range.', $PLAYER_AGGRO_RANGE)
		MoveAggroAndKillInRange(16841, -5619, 'Keyboss', $PLAYER_AGGRO_RANGE)

		RandomSleep(500)
		PickUpItems()

		Info('Open dungeon door')
		ClearTarget()

		; Tripled to secure bot
		; Lock is looked up in memory instead of using TargetNearestItem/ActionInteract hotkeys,
		; because those do not find the lock when rendering is disabled
		For $i = 1 To 3
			MoveTo(17888, -6243)
			RandomSleep(500)
			Local $lock = GetNearestSignpostToCoords(17888, -6243)
			If IsDllStruct($lock) Then
				GoSignpost($lock)
				RandomSleep(1500)
			Else
				Info('No signpost found near the lock position')
			EndIf
		Next

		MoveAggroAndKillInRange(18363, -8696, 'Going to boss area', $PLAYER_AGGRO_RANGE)
		MoveAggroAndKillInRange(16631, -11655, 'I will do all that must be done', $PLAYER_AGGRO_RANGE)
		MoveAggroAndKillInRange(19122, -12284, 'Glory to the Firstborn', $PLAYER_AGGRO_RANGE)
		MoveAggroAndKillInRange(19597, -11553, 'Triggering boss beacon', $PLAYER_AGGRO_RANGE)
	WEnd

	Local $largeFroggyAggroRange = $RANGE_SPELLCAST + 300
	While Not IsFroggyRunFailed() And Not IsQuestReward($ID_FROGGY_QUEST)
		If CheckStuck('Froggy Floor 2 - Fourth loop', $MAX_FROGGY_FARM_DURATION) == $FAIL Then Return $FAIL
		Info('------------------------------------')
		Info('Boss area')
		WaitUntilPartyAlive()
		UseMoraleConsumableIfNeeded()
		UseSummoningStone()
		MoveAggroAndKillInRange(17494, -14149, 'Our enemies will be undone', $largeFroggyAggroRange)
		MoveAggroAndKillInRange(14641, -15081, 'I live to serve.', $largeFroggyAggroRange)
		MoveAggroAndKillInRange(13934, -17384, 'The mission is in peril!', $largeFroggyAggroRange)
		MoveAggroAndKillInRange(14365, -17681, 'Boss fight', $largeFroggyAggroRange)
		FlagMoveAggroAndKillInRange(15286, -17662, 'All hail! King of the losers!', $largeFroggyAggroRange)
		FlagMoveAggroAndKillInRange(15804, -19107, 'Oh fuck its huge', $largeFroggyAggroRange)
	WEnd
	; If the boss is dead (quest reward available), still go open the chest even if the party already wiped more than allowed during the run
	If Not IsQuestReward($ID_FROGGY_QUEST) And IsFroggyRunFailed() Then Return $FAIL

	; Chest
	Local $greensDropped = 0
	MoveTo(15910, -19134)
	MoveTo(15329, -18948)
	MoveTo(15086, -19132)
	; Remember what is already lying near the chest (boss loot) so only the chest drops get logged
	Local $itemsBeforeChest = GetItemAgentIDsNearChest()
	Local $chestDrops[]
	Info('Opening chest')
	; Doubled to secure the looting
	For $i = 1 To 2
		If $i == 1 Then
			; Debug: compare what the hotkey targets with the chest
			Local $chestAgent = GetNearestSignpostToCoords(15329, -18948)
			If IsDllStruct($chestAgent) Then Info('Chest agent ID ' & DllStructGetData($chestAgent, 'ID') & ' (dist ' & Round(GetDistanceToPoint($chestAgent, 15329, -18948)) & ')')
			TargetNearestItem()
			PingSleep(300)
			Info('Target after TargetNearestItem: ID ' & GetCurrentTargetID())
			ActionInteract()
		Else
			; Second pass: interact with the chest itself. TargetNearestItem would now target a dropped item
			; (chest is already open) and ActionInteract would pick it up, ignoring the pickup settings
			Local $chest = GetNearestSignpostToCoords(15329, -18948)
			If IsDllStruct($chest) Then
				Info('Chest candidate ID ' & DllStructGetData($chest, 'ID') & ' (dist ' & Round(GetDistanceToPoint($chest, 15329, -18948)) & ')')
				GoSignpost($chest)
			Else
				Info('No chest found near the chest position')
			EndIf
		EndIf
		; Until the chest drops were seen, wait for them after each interaction: they can take a few seconds to appear
		If UBound($chestDrops) == 0 Then
			Local $dropTimer = TimerInit()
			While TimerDiff($dropTimer) < 10000 And IsPlayerAlive()
				ScanChestItems('', $itemsBeforeChest, False)
				If $froggy_chest_scan_total > 0 Then ExitLoop
				Sleep(250)
			WEnd
			RandomSleep(500)
			$greensDropped = ScanChestItems('Chest drops (pass ' & $i & ')', $itemsBeforeChest)
			$chestDrops = $froggy_chest_scan_descriptions
		Else
			RandomSleep(2500)
		EndIf
		PickUpItems()
		RandomSleep(5000)
	Next
	; Greens still on the ground were not picked up, the others were
	Local $greensLeft = ScanChestItems('Left on ground after pickup', $itemsBeforeChest)
	Info('Greens summary: ' & $greensDropped & ' dropped, ' & ($greensDropped - $greensLeft) & ' picked up, ' & $greensLeft & ' left on ground')
	; Chest items that are no longer on the ground were picked up
	Local $stillOnGround = $froggy_chest_scan_ids
	Local $pickedUp = 0
	If UBound($chestDrops) > 0 Then
		For $agentID In MapKeys($chestDrops)
			If $stillOnGround[$agentID] <> Null Then ContinueLoop
			$pickedUp += 1
			Info('Picked up - ' & $chestDrops[$agentID])
		Next
	EndIf
	Info('Picked up ' & $pickedUp & ' of ' & UBound($chestDrops) & ' chest item(s)')
	Return $SUCCESS
EndFunc


;~ Agent IDs of the items (gold excluded) lying near the chest, as a map
Func GetItemAgentIDsNearChest()
	Local $ids[]
	For $agent In GetAgentArray($ID_AGENT_TYPE_ITEM)
		If Not GetCanPickUp($agent) Then ContinueLoop
		If GetDistanceToPoint($agent, 15329, -18948) > 1000 Then ContinueLoop
		$ids[DllStructGetData($agent, 'ID')] = True
	Next
	Return $ids
EndFunc


Global $froggy_chest_scan_total = 0
Global $froggy_chest_scan_ids[]
Global $froggy_chest_scan_descriptions[]

;~ Items near the chest that were not there before, gold excluded. Logs them if $label is given, returns the number of green ones
;~ and puts the number of new items in $froggy_chest_scan_total
Func ScanChestItems($label, $ignoredAgentIDs, $log = True)
	Local $greens = 0
	Local $total = 0
	Local $item, $modelID, $rarity, $rarityName, $name, $description, $agentID, $text
	Local $ids[]
	Local $descriptions[]
	For $agent In GetAgentArray($ID_AGENT_TYPE_ITEM)
		If Not GetCanPickUp($agent) Then ContinueLoop
		If GetDistanceToPoint($agent, 15329, -18948) > 1000 Then ContinueLoop
		$agentID = DllStructGetData($agent, 'ID')
		If $ignoredAgentIDs[$agentID] <> Null Then ContinueLoop
		$item = GetItemByAgentID($agentID)
		$modelID = DllStructGetData($item, 'ModelID')
		; Gold coins are not chest items
		If $modelID == $ID_MONEY Then ContinueLoop
		$total += 1
		$ids[$agentID] = True
		$rarity = GetRarity($item)
		If $rarity == $RARITY_GREEN Then $greens += 1
		If Not $log Then ContinueLoop

		$rarityName = $RARITY_NAMES_FROM_IDS[$rarity]
		If Not IsString($rarityName) Then $rarityName = 'unknown rarity (' & $rarity & ')'
		Select
			Case $modelID == $ID_DIAMOND
				$name = 'Diamond'
			Case $modelID == $ID_ONYX_GEMSTONE
				$name = 'Onyx Gemstone'
			Case $modelID == $ID_POLYMOCK_NAGA_SHAMAN
				$name = 'Naga Shaman polymock piece'
			Case Else
				$name = ''
		EndSelect
		If IsWeapon($item) Then
			$description = $WEAPON_NAMES_FROM_TYPES[DllStructGetData($item, 'Type')] & ', req ' & GetItemReq($item) & ', damage ' & GetItemMinDmg($item) & '-' & GetItemMaxDmg($item)
		Else
			$description = 'item type ' & DllStructGetData($item, 'Type')
		EndIf
		$text = ($name <> '' ? $name & ' - ' : '') & $rarityName & ' ' & $description & ' (model ' & $modelID & ')'
		$descriptions[$agentID] = $text
		Info($label & ' - ' & $text & ', would pick: ' & DefaultShouldPickItem($item))
	Next
	$froggy_chest_scan_total = $total
	$froggy_chest_scan_ids = $ids
	$froggy_chest_scan_descriptions = $descriptions
	If $log Then Info($label & ': ' & $total & ' new item(s) near the chest, ' & $greens & ' green')
	Return $greens
EndFunc


;~ Froggy specific version of IsRunFailed with its own wipe limit
Func IsFroggyRunFailed()
	If ($party_failures_count > $MAX_FROGGY_PARTY_WIPES) Then
		Notice('Party wiped ' & $party_failures_count & ' times, run is considered failed.')
		Return True
	EndIf
	Return False
EndFunc
