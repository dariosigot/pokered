SECTION "WRAM Bank 0", WRAM0

FLAG_AI_SHOULD_SWITCH EQU 0
FLAG_AI_ACTED_SW_ITEM EQU 1
FLAG_AI_CANT_USE_MOVE EQU 2
FLAG_AI_PLYR_MOVE_EFF EQU 3
FLAG_AI_CUR_MV_STATIC EQU 4
FLAG_AI_TRAINR_SWITCH EQU 5
FLAG_AI_PSN_TOXIC_ALG EQU 6
FLAG_AI_FRC_CNTR_MISS EQU 7

wUnusedC000:: ; c000
;joenote - use this for battle ai bit settings and handling other battle flags
;bit 0 - if set, ai should switch pokemon
;bit 1 - if set, ai already acted by switching or using an item this turn
;bit 2 - if set, ai can swith or use item but not use a move (only run ai routine 4)
;bit 3 - used for AIGetTypeEffectiveness (0 = enemy move effectiveness | 1 = player move effectiveness)
;bit 4 - if set, current move being handled is a static damaging move
;bit 5 - if set, current ai trainer has ai routine 4 assigned
;bit 6 - if set, poison damage algorithm is being called to handle toxic
;bit 7 - if set, force Counter to miss (for an opponent hurting itself or its jump kick missing)
    ds 1

SECTION "Sprite State Data", WRAM0[$c100]

wSpriteStateData1: ; c100
; data for all sprites on the current map
; holds info for 16 sprites with $10 bytes each
; player sprite is always sprite 0
; C1x0: picture ID (fixed, loaded at map init)
; C1x1: movement status (0: uninitialized, 1: ready, 2: delayed, 3: moving)
; C1x2: sprite image index (changed on update, $ff if off screen, includes facing direction, progress in walking animation and a sprite-specific offset)
; C1x3: Y screen position delta (-1,0 or 1; added to c1x4 on each walking animation update)
; C1x4: Y screen position (in pixels, always 4 pixels above grid which makes sprites appear to be in the center of a tile)
; C1x5: X screen position delta (-1,0 or 1; added to c1x6 on each walking animation update)
; C1x6: X screen position (in pixels, snaps to grid if not currently walking)
; C1x7: intra-animation-frame counter (counting upwards to 4 until c1x8 is incremented)
; C1x8: animation frame counter (increased every 4 updates, hold four states (totalling to 16 walking frames)
; C1x9: facing direction (0: down, 4: up, 8: left, $c: right)
; C1xA
; C1xB
; C1xC
; C1xD
; C1xE
; C1xF
    ds $10 * $10

wSpriteStateData2: ; c200
; more data for all sprites on the current map
; holds info for 16 sprites with $10 bytes each
; player sprite is always sprite 0
; C2x0: walk animation counter (counting from $10 backwards when moving)
; C2x1:
; C2x2: Y displacement (initialized at 8, supposed to keep moving sprites from moving too far, but bugged)
; C2x3: X displacement (initialized at 8, supposed to keep moving sprites from moving too far, but bugged)
; C2x4: Y position (in 2x2 tile grid steps, topmost 2x2 tile has value 4)
; C2x5: X position (in 2x2 tile grid steps, leftmost 2x2 tile has value 4)
; C2x6: movement byte 1 (determines whether a sprite can move, $ff:not moving, $fe:random movements, others unknown)
; C2x7: (?) (set to $80 when in grass, else $0; may be used to draw grass above the sprite)
; C2x8: delay until next movement (counted downwards, status (c1x1) is set to ready if reached 0)
; C2x9
; C2xA
; C2xB
; C2xC
; C2xD
; C2xE: sprite image base offset (in video ram, player always has value 1, used to compute c1x2)
; C2xF
    ds $10 * $10


wOAMBuffer: ; c300
; buffer for OAM data. Copied to OAM by DMA
    ds 4 * 40


SECTION "Tile Map", WRAM0[$c3a0]

wTileMap: ; c3a0
; buffer for tiles that are visible on screen (20 columns by 18 rows)
    ds 20 * 18

wTileMapBackup: ; c508
; buffer for temporarily saving and restoring current screen's tiles
; (e.g. if menus are drawn on top)
    ds 20 * 18

; c670


SECTION "Screen Edge Tiles", WRAM0[$cbfc]

wScreenEdgeTiles: ; cbfc
; the tiles of the row or column to be redrawn by RedrawExposedScreenEdge
    ds 20 * 2

; coordinates of the position of the cursor for the top menu item (id 0)
wTopMenuItemY: ; cc24
    ds 1
wTopMenuItemX: ; cc25
    ds 1

wCurrentMenuItem: ; cc26
; the id of the currently selected menu item
; the top item has id 0, the one below that has id 1, etc.
; note that the "top item" means the top item currently visible on the screen
; add this value to [wListScrollOffset] to get the item's position within the list
    ds 1

wTileBehindCursor: ; cc27
; the tile that was behind the menu cursor's current location
    ds 1

wMaxMenuItem: ; cc28
; id of the bottom menu item
    ds 1

wMenuWatchedKeys: ; cc29
; bit mask of keys that the menu will respond to
    ds 1

wLastMenuItem: ; cc2a
; id of previously selected menu item
    ds 1

; It is mainly used by the party menu to remember the cursor position while the
; menu isn't active.
; It is also used to remember the cursor position of mon lists (for the
; withdraw/deposit/release actions) in Bill's PC so that it doesn't get lost
; when you choose a mon from the list and a sub-menu is shown. It's reset when
; you return to the main Bill's PC menu.
wPartyAndBillsPCSavedMenuItem:: db ; cc2b

; It is used by the bag list to remember the cursor position while the menu
; isn't active.
wBagSavedMenuItem:: db ; cc2c

; It is used by the start menu to remember the cursor position while the menu
; isn't active.
; The battle menu uses it so that the cursor position doesn't get lost when
; a sub-menu is shown. It's reset at the start of each battle.
wBattleAndStartSavedMenuItem:: db ; cc2d

wPlayerMoveListIndex: ; cc2e
    ds 1

wPlayerMonNumber: ; cc2f
    ds 1

wMenuCursorLocation: ; cc30
; the address of the menu cursor's current location within wTileMap
    ds 2

    ds 2

wMenuJoypadPollCount: ; cc34
; how many times should HandleMenuInput poll the joypad state before it returns?
    ds 1

    ds 1

wListScrollOffset: ; cc36
; offset of the current top menu item from the beginning of the list
; keeps track of what section of the list is on screen
    ds 1

    ds 19

wMenuWrappingEnabled: ; cc4a
; set to 1 if you can go from the bottom to the top or top to bottom of a menu
; set to 0 if you can't go past the top or bottom of the menu
    ds 1

    ds 10

wTrainerHeaderFlagBit: ; cc55
    ds 1

; cc56

SECTION "GenericBuffer", WRAM0[$cc5b]

UNION ; 219 Bytes

GenericBuffer:
    ds 180+39

NEXTU

ds $ccd2 - $cc5b

;SECTION "RLE", WRAM0[$ccd2]
wRLEByteCount: ; ccd2
    ds 1

    ds 3

;joenote - store the power of the enemy move used last turn for AI layer 3 use
wAILastMovePower:: ;ccd6
    ds 1

; current HP of player and enemy substitutes
wPlayerSubstituteHP: ; ccd7
    ds 1
wEnemySubstituteHP: ; ccd8
    ds 1

    ds 2

wMoveMenuType: ; ccdb
; 0=regular, 1=mimic, 2=above message box (relearn, heal pp..)
    ds 1

wPlayerSelectedMove: ; ccdc
    ds 1
wEnemySelectedMove: ; ccdd
    ds 1

    ds 1

wAICount: ; ccdf
; number of times remaining that AI action can occur
    ds 1

    ds 2

wEnemyMoveListIndex: ; cce2
    ds 1

; cce3

NEXTU

ds $cd1a - $cc5b

;SECTION "Stat Modifiers", WRAM0[$cd1a]

; stat modifiers for the player's current pokemon
; value can range from 1 - 13 ($1 to $D)
; 7 is normal

wPlayerMonStatMods:
wPlayerMonAttackMod: ; cd1a
    ds 1
wPlayerMonDefenseMod: ; cd1b
    ds 1
wPlayerMonSpeedMod: ; cd1c
    ds 1
wPlayerMonSpecialMod: ; cd1d
    ds 1
wPlayerMonAccuracyMod: ; cd1e
    ds 1
wPlayerMonEvasionMod: ; cd1f
    ds 1
wPlayerMonXXX1Mod: ; cd20
    ds 1
wPlayerMonXXX2Mod: ; cd21
    ds 1

    ds 11

wEngagedTrainerClass: ; cd2d
    ds 1
wEngagedTrainerSet: ; cd2e
;    ds 1

; stat modifiers for the enemy's current pokemon
; value can range from 1 - 13 ($1 to $D)
; 7 is normal

wEnemyMonStatMods:
wEnemyMonAttackMod: ; cd2e
    ds 1
wEnemyMonDefenseMod: ; cd2f
    ds 1
wEnemyMonSpeedMod: ; cd30
    ds 1
wEnemyMonSpecialMod: ; cd31
    ds 1
wEnemyMonAccuracyMod: ; cd32
    ds 1
wEnemyMonEvasionMod: ; cd33
    ds 1
wEnemyMonXXX1Mod: ; cd34
    ds 1
wEnemyMonXXX2Mod: ; cd35
    ds 1

ENDU

wEndOfGenericBuffer: ; $cd36 = End of "GenericBuffer" (219 Bytes)

wcd37:: db

wSimulatedJoypadStatesIndex:: db ; $cd38

wcd39:: db ; written to but nothing ever reads it

wcd3a:: db ; written to but nothing ever reads it

wcd3b:: db

wcd3c:: db ; Unused

SECTION "Skill_FlyLocationList",WRAM0[$cd3d]

UNION

wNumSkill:: db ; cd3d

wSkill: ; cd3e
    ds 9

NEXTU

wInGameTradeId: ; cd3d
wFlyLocationList: ; cd3d
wWhichTrade: ; cd3d
; which entry from TradeMons to select
;    ds 1

wTrainerSpriteOffset: ; cd3d
    ds 1
wTrainerEngageDistance: ; cd3e
    ds 1
wTrainerFacingDirection: ; cd3f
    ds 1
wTrainerScreenY: ; cd40
    ds 1
wTrainerScreenX: ; cd41
    ds 1

ENDU

SECTION "wAIPartyMonScores",WRAM0[$cd50]

;joenote - block of data that holds a score for the switch desireability of each AI trainer mon
;gets overwritten with zeroes at the end of battle
wAIPartyMonScores:: ;cd50
    ;8 bytes
    ;-->6 bytes for roster scores
    ;-->1 byte for storing the best score (wAIPartyMonScores + 6)
    ;-->1 byte for storing the zero-indexed position with the best score (wAIPartyMonScores + 7)

SECTION "wFlags_0xcd60",WRAM0[$cd60]

wFlags_0xcd60: ; cd60
; bit 0: is player engaged by trainer (to avoid being engaged by multiple trainers simultaniously)
    ds 1

UNION

wBackupEnemyMoves:
    ds 4
wBackupEnemyEnergy:
    ds 1
wBackupEnemyAltForm:
    ds 1

wTrainerAISwitchDebugReason:
    ds 2

    ds 1

NEXTU

wLeftGBMonAltForm:: db ; $cd61
wRightGBMonAltForm:: db ; $cd62

NEXTU

wSkillMonID:: db      ; $cd61 = Mon ID (used for Skill/Cry)
wSkillMonAltForm:: db ; $cd62 = Mon Alt Form (used for Skill/Cry)

ENDU

    ds 1

wJoypadForbiddenButtonsMask: ; cd6b
; bit 1 means button presses will be ignored for that button
    ds 1

    ds 21

wTileMapBackup2: ; cd81
; second buffer for temporarily saving and restoring current screen's tiles (e.g. if menus are drawn on top)
    ds 20 * 18

wBuffer: ; cee9
; used for temporary things

wHPBarMaxHP: ; cee9
    ds 2
wHPBarOldHP: ; ceeb
    ds 2
wHPBarNewHP: ; ceed
    ds 2
wHPBarDelta: ; ceef
    ds 1

    ds 13

wHPBarHPDifference: ; cefd
    ds 1

    ds 9

wAnimSoundID: ; cf07
; sound ID during battle animations
    ds 1

    ds 3

wBattleResult:: db ; cf0b
; $00 - win
; $01 - lose
; $02 - draw

    ds 8

wCurSpriteMovement2: ; cf14
; movement byte 2 of current sprite
    ds 1

SECTION "wRunningOnSGB",WRAM0[$cf1b]
wRunningOnSGB: ; cf1b
    ds 1

SECTION "RNG WRAM",WRAM0[$cf26]
wRNGState:: ds 4
wRNGCumulativeDividerPlus:: ds 2
wRNGCumulativeDividerMinus:: ds 1

SECTION "wGymCityName",WRAM0[$cf5f]
wGymCityName: ; cf5f
wStringBuffer1: ; cf5f
    ds 16 + 1
wGymLeaderName: ; cf70
wStringBuffer2: ; cf70
    ds 16 + 1
wStringBuffer3: ; cf81
    ds 10

    ds 6

wcf91: ; $cf91
    ds 1

wWhichPokemon: ; cf92
; which pokemon you selected
    ds 1

    ds 1

wListMenuID: ; cf94
; ID used by DisplayListMenuID
    ds 1

    ds 48

wWalkCounter: ; cfc5
; walk animation counter
    ds 1

    ds 1

wMusicHeaderPointer: ; cfc7
; (the current music channel address - $4000) / 3
    ds 1

    ds 4

W_ENEMYMOVENUM: ; cfcc
    ds 1
W_ENEMYMOVEEFFECT: ; cfcd
    ds 1
W_ENEMYMOVEPOWER: ; cfce
    ds 1
W_ENEMYMOVETYPE: ; cfcf
    ds 1
W_ENEMYMOVEACCURACY: ; cfd0
    ds 1
W_ENEMYMOVEMAXPP: ; cfd1
    ds 1
W_PLAYERMOVENUM: ; cfd2
    ds 1
W_PLAYERMOVEEFFECT: ; cfd3
    ds 1
W_PLAYERMOVEPOWER: ; cfd4
    ds 1
W_PLAYERMOVETYPE: ; cfd5
    ds 1
W_PLAYERMOVEACCURACY: ; cfd6
    ds 1
W_PLAYERMOVEMAXPP: ; cfd7
    ds 1

W_ENEMYMONID: ; cfd8
    ds 1

    ds 1

W_ENEMYMONNAME: ; cfda
    ds 11

W_ENEMYMON_START ; cfe5
    ds 1

W_ENEMYMONCURHP: ; cfe6
; active opponent's hp (16 bits)
    ds 2
W_ENEMYMONNUMBER: ; cfe8
; active opponent's position in team (0 to 5)
    ds 1
W_ENEMYMONSTATUS: ; cfe9
; active opponent's status condition
    ds 1
W_ENEMYMONENERGY: ; cfea
    ds 1
W_ENEMYMONALTFORM: ; cfeb
    ds 1
W_ENEMYMONCATCHRATE: ; cfec
    ds 1
W_ENEMYMONMOVES: ; cfed
    ds 4
W_ENEMYMONATKDEFIV: ; cff1
    ds 1
W_ENEMYMONSPDSPCIV: ; cff2
    ds 1
W_ENEMYMONLEVEL: ; cff3
    ds 1
W_ENEMYMONMAXHP: ; cff4
    ds 2
W_ENEMYMONATTACK: ; cff6
    ds 2
W_ENEMYMONDEFENSE: ; cff8
    ds 2
W_ENEMYMONSPEED: ; cffa
    ds 2
W_ENEMYMONSPECIAL: ; cffc
    ds 2
; four types (extends past $cfff)
W_ENEMYMONTYPES: ; cffe
W_ENEMYMONTYPE1: ; cffe
    ds 1
W_ENEMYMONTYPE2: ; cfff
    ds 1

SECTION "WRAM Bank 1", WRAMX, BANK[1]

W_ENEMYMONTYPE3: ; d000
    ds 1
W_ENEMYMONTYPE4: ; d001
    ds 1

wEnemyMonBaseStats:: ds 5
wEnemyMonActualCatchRate:: db
wEnemyMonBaseExp:: db

W_PLAYERMONNAME: ; d009
    ds 11

W_PLAYERMONID: ; d014
    ds 1

W_PLAYERMONCURHP: ; d015
    ds 2
    ds 1
W_PLAYERMONSTATUS: ; d018
; the status of the player’s current monster
    ds 1
W_PLAYERMONENERGY: ; d019
    ds 1
W_PLAYERMONALTFORM: ; d01a
    ds 1
W_PLAYERMONCATCHRATE: ; d01b
    ds 1
W_PLAYERMONMOVES: ; d01c
    ds 4
W_PLAYERMONIVS: ; d020
; 4x 4 bit: atk, def, spd, spc
    ds 2
W_PLAYERMONLEVEL: ; d022
    ds 1
W_PLAYERMONMAXHP: ; d023
    ds 2
W_PLAYERMONATK: ; d025
    ds 2
W_PLAYERMONDEF: ; d027
    ds 2
W_PLAYERMONSPEED: ; d029
    ds 2
W_PLAYERMONSPECIAL: ; d02b
    ds 2
W_PLAYERMONTYPES: ; d02d
W_PLAYERMONTYPE1: ; d02d
    ds 1
W_PLAYERMONTYPE2: ; d02e
    ds 1
W_PLAYERMONTYPE3: ; d02f
    ds 1
W_PLAYERMONTYPE4: ; d030
    ds 1


W_TRAINERCLASS: ; d031
    ds 1

    ds 24

W_TRAINERNAME: ; d04a
; 13 bytes for the letters of the opposing trainer
; the name is terminated with $50 with possible
; unused trailing letters
    ds 13

W_ISINBATTLE: ; d057
; no battle, this is 0
; wild battle, this is 1
; trainer battle, this is 2
    ds 1

W_PLAYERMONSALIVEFLAGS: ; d058
; 6 bit array, 1 if player mon is alive
    ds 1

W_CUROPPONENT: ; d059
; in a wild battle, this is the species of pokemon
; in a trainer battle, this is the trainer class
    ds 1

W_BATTLETYPE: ; d05a
; in normal battle, this is 0
; in old man battle, this is 1
; in safari battle, this is 2
    ds 1

    ds 1

W_LONEATTACKNO: ; d05c
; which entry in LoneAttacks to use
W_GYMLEADERNO: ; d05c
; it's actually the same thing as ^
    ds 1
W_TRAINERNO: ; d05d
; which instance of [youngster, lass, etc] is this?
    ds 1

wCriticalHitOrOHKO: ; d05e
    ds 1

W_MOVEMISSED: ; d05f
    ds 1

wStatsToDouble:: ; d060
;set bit to flag the stat
;bit 0 - attack
;bit 1 - defence
;bit 2 - speed
;bit 3 - special
    ds 1

    ds 1

W_PLAYERBATTSTATUS1: ; d062
; bit 0 - bide
; bit 1 - thrash / petal dance
; bit 2 - attacking multiple times (e.g. double kick)
; bit 3 - flinch
; bit 4 - charging up for attack
; bit 5 - using multi-turn move (e.g. wrap)
; bit 6 - invulnerable to normal attack (using fly/dig)
; bit 7 - confusion
    ds 1

W_PLAYERBATTSTATUS2: ; d063
; bit 0 - X Accuracy effect
; bit 1 - protected by "mist"
; bit 2 - focus energy effect
; bit 3 - using fly
; bit 4 - has a substitute
; bit 5 - need to recharge
; bit 6 - rage
; bit 7 - leech seeded
    ds 1

W_PLAYERBATTSTATUS3: ; d064
; bit 0 - toxic
; bit 1 - light screen
; bit 2 - reflect
; bit 3 - tranformed
    ds 1

wUnused_d065:: ; d065
    ds 1

    ds 1

W_ENEMYBATTSTATUS1: ; d067
    ds 1
W_ENEMYBATTSTATUS2: ; d068
    ds 1
W_ENEMYBATTSTATUS3: ; d069
    ds 1

    ds 2

W_PLAYERTOXICCOUNTER: ; d06c
    ds 1
W_PLAYERDISABLEDMOVE: ; d06d
    ds 1

    ds 3

W_ENEMYTOXICCOUNTER: ; d071
    ds 1
W_ENEMYDISABLEDMOVE: ; d072
    ds 1

    ds 1

W_NUMHITS: ; d074
; number of hits in attacks like Doubleslap, etc.
    ds 1

    ds 7

W_ANIMATIONID: ; d07c
; ID number of the current battle animation
    ds 1

    ds 4

; base coordinates of frame block
W_BASECOORDX: ; d081
    ds 1
W_BASECOORDY: ; d082
    ds 1

    ds 1

W_FBTILECOUNTER: ; d084
; counts how many tiles of the current frame block have been drawn
    ds 1

    ds 1

W_SUBANIMFRAMEDELAY: ; d086
; duration of each frame of the current subanimation in terms of screen refreshes
    ds 1
W_SUBANIMCOUNTER: ; d087
; counts the number of subentries left in the current subanimation
    ds 1

    ds 1

W_NUMFBTILES: ; d089
; number of tiles in current battle animation frame block
    ds 1

    ds 1

W_SUBANIMTRANSFORM: ; d08b
; controls what transformations are applied to the subanimation
; 01: flip horizontally and vertically
; 02: flip horizontally and translate downwards 40 pixels
; 03: translate base coordinates of frame blocks, but don't change their internal coordinates or flip their tiles
; 04: reverse the subanimation
    ds 1

W_PBSTOREDREGISTERH: ; d08c
    ds 1
W_PBSTOREDREGISTERL: ; d08d
    ds 1
W_PBSTOREDREGISTERD: ; d08e
    ds 1
W_PBSTOREDREGISTERE: ; d08f
    ds 1

    ds 2

W_PBSTOREDROMBANK: ; d092
    ds 1

    ds 1

W_SUBANIMADDRPTR: ; d094
; the address _of the address_ of the current subanimation entry
    ds 2
W_SUBANIMSUBENTRYADDR: ; d096
; the address of the current subentry of the current subanimation
    ds 2

    ds 4

W_FBDESTADDR: ; d09c
; current destination address in OAM for frame blocks (big endian)
    ds 2

W_FBMODE: ; d09e
; controls how the frame blocks are put together to form frames
; specifically, after finishing drawing the frame block, the frame block's mode determines what happens
; 00: clean OAM buffer and delay
; 02: move onto the next frame block with no delay and no cleaning OAM buffer
; 03: delay, but don't clean OAM buffer
; 04: delay, without cleaning OAM buffer, and do not advance [W_FBDESTADDR], so that the next frame block will overwrite this one
; sprite data is written column by column, each byte contains 8 columns (one for ech bit)
; for 2bpp sprites, pairs of two consecutive bytes (i.e. pairs of consecutive rows of sprite data)
; contain the upper and lower bit of each of the 8 pixels, respectively
    ds 1


SECTION "Sprite Buffers", SRAM

SPRITEBUFFERSIZE EQU 7*7 * 8 ; 7 * 7 (tiles) * 8 (bytes per tile)

S_SPRITEBUFFER0: ; a000
    ds SPRITEBUFFERSIZE
S_SPRITEBUFFER1: ; a188
    ds SPRITEBUFFERSIZE
S_SPRITEBUFFER2: ; a310
    ds SPRITEBUFFERSIZE


SECTION "Sprites", WRAMX[$d0a1], BANK[1]

W_SPRITECURPOSX: ; d0a1
    ds 1
W_SPRITECURPOSY: ; d0a2
    ds 1
W_SPRITEWITDH: ; d0a3
    ds 1
W_SPRITEHEIGHT: ; d0a4
    ds 1
W_SPRITEINPUTCURBYTE: ; d0a5
; current input byte
    ds 1
W_SPRITEINPUTBITCOUNTER: ; d0a6
; bit offset of last read input bit
    ds 1

W_SPRITEOUTPUTBITOFFSET: ; d0a7; determines where in the output byte the two bits are placed. Each byte contains four columns (2bpp data)
; 3 -> XX000000   1st column
; 2 -> 00XX0000   2nd column
; 1 -> 0000XX00   3rd column
; 0 -> 000000XX   4th column
    ds 1

W_SPRITELOADFLAGS: ; d0a8
; bit 0 determines used buffer (0 -> $a188, 1 -> $a310)
; bit 1 loading last sprite chunk? (there are at most 2 chunks per load operation)
    ds 1
W_SPRITEUNPACKMODE: ; d0a9
    ds 1
W_SPRITEFLIPPED: ; d0aa
    ds 1

W_SPRITEINPUTPTR: ; d0ab
; pointer to next input byte
    ds 2
W_SPRITEOUTPUTPTR: ; d0ad
; pointer to current output byte
    ds 2
W_SPRITEOUTPUTPTRCACHED: ; d0af
; used to revert pointer for different bit offsets
    ds 2
W_SPRITEDECODETABLE0PTR: ; d0b1
; pointer to differential decoding table (assuming initial value 0)
    ds 2
W_SPRITEDECODETABLE1PTR: ; d0b3
; pointer to differential decoding table (assuming initial value 1)
    ds 2

    ds 1

W_LISTTYPE: ; d0b6
    ds 1

    ds 1

W_MONHEADER: ; d0b8
W_MONHDEXNUM: ; d0b8
    ds 1

W_MONHBASESTATS: ; d0b9
W_MONHBASEHP: ; d0b9
    ds 1
W_MONHBASEATTACK: ; d0ba
    ds 1
W_MONHBASEDEFENSE: ; d0bb
    ds 1
W_MONHBASESPEED: ; d0bc
    ds 1
W_MONHBASESPECIAL: ; d0bd
    ds 1

W_MONHTYPES: ; d0be
W_MONHTYPE1: ; d0be
    ds 1
W_MONHTYPE2: ; d0bf
    ds 1
W_MONHTYPE3: ; d0c0
    ds 1
W_MONHTYPE4: ; d0c1
    ds 1

W_MONHSPRITEDIM: ; d0c2
    ds 1
W_MONHFRONTSPRITE: ; d0c3
    ds 2
W_MONHBACKSPRITE: ; d0c5
    ds 2

UNION

W_MONHNEXTALTFORM: ; d0c7
    ds 2

NEXTU

;W_MONH_UNUSED ; d0c7
    ds 1
W_MONHALTFORM: ; d0c8
    ds 1

ENDU

W_MONHLEARNSETPOINTER: ; d0c9
    ds 2

W_MONHGROWTHRATE: ; d0cb
    ds 1

W_MONHTMCOMPATIBILITY: ; d0cc
    ds 2

W_MONH_PALETTE_ID: ; d0ce
    ds 2

W_MONH_NOTUSED: ; d0d0
    ds 1

W_MONHCATCHRATE: ; d0d1
    ds 1
W_MONHBASEXP: ; d0d2
    ds 1

    ds 2

wAlternateFormIndex:: db ; $d0d5
wTempAlternateFormIndex:: db ; $d0d6

W_MONHPADDING: ; d0d7


W_DAMAGE: ; d0d7
    ds 1

    ds 79

W_CURENEMYLVL: ; d127
    ds 1

wNotUsedD128: ; d128
    ds 2

    db ; d12a

W_ISLINKBATTLE: ; d12b
    ds 1

    ds 17

W_PRIZE1: ; d13d
    ds 1
W_PRIZE2: ; d13e
    ds 1
W_PRIZE3: ; d13f
    ds 1
W_PRIZE4: ; d140
    ds 1
W_PRIZE_END: ; d141
    ds 1

W_PRICE1: ; d142
    ds 2
W_PRICE2: ; d144
    ds 2
W_PRICE3: ; d146
    ds 2
W_PRICE4: ; d148
    ds 2

SECTION "wPewterEeveeIV",WRAMX[$d153],BANK[1]

wPewterEeveeIV_AtkDef:: db ; $d153
wPewterEeveeIV_SpdSpc:: db ; $d154

wBackupFlagGainingExp: ; d155
    ds 1

    ds 2

W_PLAYERNAME: ; d158
    ds 11

W_NUMINPARTY: ; d163
    ds 1
W_PARTYMON1: ; d164
    ds 1
W_PARTYMON2: ; d165
    ds 1
W_PARTYMON3: ; d166
    ds 1
W_PARTYMON4: ; d167
    ds 1
W_PARTYMON5: ; d168
    ds 1
W_PARTYMON6: ; d169
    ds 1
W_PARTYMONEND: ; d16a
    ds 1

W_PARTYMON1DATA: ; d16b
W_PARTYMON1_NUM: ; d16b
    ds 1
W_PARTYMON1_HP: ; d16c
    ds 2
W_PARTYMON1_BOXLEVEL: ; d16e
    ds 1
W_PARTYMON1_STATUS: ; d16f
    ds 1
W_PARTYMON1_TYPE1: ; d170
    ds 1
W_PARTYMON1_TYPE2: ; d171
    ds 1
W_PARTYMON1_CRATE: ; d172
    ds 1
W_PARTYMON1_MOVE1: ; d173
    ds 1
W_PARTYMON1_MOVE2: ; d174
    ds 1
W_PARTYMON1_MOVE3: ; d175
    ds 1
W_PARTYMON1_MOVE4: ; d176
    ds 1
W_PARTYMON1_OTID: ; d177
    ds 2
W_PARTYMON1_EXP: ; d179
    ds 3
W_PARTYMON1_EVHP: ; d17c
    ds 2
W_PARTYMON1_EVATTACK: ; d17e
    ds 2
W_PARTYMON1_EVDEFENSE: ; d180
    ds 2
W_PARTYMON1_EVSPEED: ; d182
    ds 2
W_PARTYMON1_EVSECIAL: ; d184
    ds 2
W_PARTYMON1_IV: ; d186
    ds 2
W_PARTYMON1_MOVE1PP: ; d188
    ds 1
W_PARTYMON1_MOVE2PP: ; d189
    ds 1
W_PARTYMON1_MOVE3PP: ; d18a
    ds 1
W_PARTYMON1_MOVE4PP: ; d18b
    ds 1
W_PARTYMON1_LEVEL: ; d18c
    ds 1
W_PARTYMON1_MAXHP: ; d18d
    ds 2
W_PARTYMON1_ATTACK: ; d18f
    ds 2
W_PARTYMON1_DEFENSE: ; d191
    ds 2
W_PARTYMON1_SPEED: ; d193
    ds 2
W_PARTYMON1_SPECIAL: ; d195
    ds 2

W_PARTYMON2DATA: ; d197
    ds 44
W_PARTYMON3DATA: ; d1c3
    ds 44
W_PARTYMON4DATA: ; d1ef
    ds 44
W_PARTYMON5DATA: ; d21b
    ds 44
W_PARTYMON6DATA: ; d247
    ds 44

W_PARTYMON1OT: ; d273
    ds 11
W_PARTYMON2OT: ; d27e
    ds 11
W_PARTYMON3OT: ; d289
    ds 11
W_PARTYMON4OT: ; d294
    ds 11
W_PARTYMON5OT: ; d29f
    ds 11
W_PARTYMON6OT: ; d2aa
    ds 11

W_PARTYMON1NAME: ; d2b5
    ds 11
W_PARTYMON2NAME: ; d2c0
    ds 11
W_PARTYMON3NAME: ; d2cb
    ds 11
W_PARTYMON4NAME: ; d2d6
    ds 11
W_PARTYMON5NAME: ; d2e1
    ds 11
W_PARTYMON6NAME: ; d2ec
    ds 11

SECTION "Pokedex", WRAMX[$d2f7], BANK[1]

DEX_NUM_MON EQU 160

wPokedexOwned: ; d2f7
    ds (DEX_NUM_MON / 8)
wPokedexOwnedEnd:

SECTION "wNumBagItems", WRAMX[$d317], BANK[1]

wNumBagItems: ; d317
    ds 1
wBagItems: ; d318
; item, quantity
    ds 23 * 2
    ds 1 ; end

; money is in decimal
wPlayerMoney: ; d347
    ds 3

W_RIVALNAME: ; d34a
    ds 11

W_OPTIONS: ; d355

; bit 7 = battle animation
; 0: On
; 1: Off
; bit 6 = battle style
; 0: Shift
; 1: Set
; bits 0-3 = text speed (number of frames to delay after printing a letter)
; 1: Fast
; 3: Medium
; 5: Slow
    ds 1

W_OBTAINEDBADGES: ; d356
    ds 1

    ds 2

wPlayerID: ; d359
    ds 2

    ds 3

W_CURMAP: ; d35e
    ds 1

    ds 2

W_YCOORD: ; d361
; player’s position on the current map
    ds 1

W_XCOORD: ; d362
    ds 1

W_YBLOCKCOORD: ; d363
; player's y position (by block)
    ds 1

W_XBLOCKCOORD: ; d364
    ds 1

wLastMap:: db ; d365

wUnusedD366:: db ; d366 ;joenote - use this to track which ai pokemon have switched
;bit 1: 1st pkmn (position 0)
;bit 2: 2nd pkmn (position 1)
;bit 3: 3rd pkmn (position 2)
;bit 4: 4th pkmn (position 3)
;bit 5: 5th pkmn (position 4)
;bit 6: 6th pkmn (position 5)

W_CURMAPTILESET: ; d367
    ds 1

W_CURMAPHEIGHT: ; d368
; blocks
    ds 1

W_CURMAPWIDTH: ; d369
; blocks
    ds 1

W_MAPDATAPTR: ; d36a
    ds 2

W_MAPTEXTPTR: ; d36c
    ds 2

W_MAPSCRIPTPTR: ; d36e
    ds 2

W_MAPCONNECTIONS: ; d370
; connection byte
    ds 1

W_MAPCONN1PTR: ; d371
    ds 2
    ds 9

W_MAPCONN2PTR: ; d37c
    ds 2
    ds 9

W_MAPCONN3PTR: ; d387
    ds 2
    ds 9

W_MAPCONN4PTR: ; d392
    ds 2
    ds 9

W_SPRITESET: ; d39d
; sprite set for the current map (11 sprite picture ID's)
    ds 11

W_SPRITESETID: ; d3a8
; sprite set ID for the current map
    ds 1

SECTION "ChangedBlocks",WRAMX[$d430],BANK[1]

wChangedBlocksMapId:: db
wChangedBlocksNum: db

UNION

wChangedBlocksH:: db
wChangedBlocksL:: db
wChangedBlocksID:: db

NEXTU

wChangedBlocksHLID::
    ds 3 * 15

ENDU

wChangedBlocksEnd::

wBackupNearPlayerTiles: ; d45f
    ds 20

UNION ; 12 Bytes

wEXPBarPixelLength: ; d473
    ds 1
wEXPBarBaseEXP:
    ds 3
wEXPBarCurEXP:
    ds 3
wEXPBarNeededEXP:
    ds 3
wEXPBarKeepFullFlag:
    ds 1

NEXTU

wArrayMiniSpriteLoaded: ; d473
    ds 6
    ds 6
    ; Servono 6 spazi
    ; per gestire le forme
    ; alterate in caso di
    ; mini sprite diversi

ENDU

UNION ; 3 Bytes

wInfoForShinyAndGender: ; d47f
    ds 3

NEXTU

wDVForShinyAtkDef:: db ; d47f
wDVForShinySpdSpc:: db ; d480
wAltFormForShiny:: db ; d481

ENDU

UNION ; 8 Bytes

wTmpMonLearnset: ; d482
    ds 8

NEXTU

wTradedPlayerMonIV: ; d482
    ds 2
wTradePlayerMonAltForm: ; d484
    ds 1
wTradedEnemyMonIV: ; d485
    ds 2
wTradeEnemyMonAltForm: ; d487
    ds 1

NEXTU

wTmpLevel:: db ; d482

NEXTU

wBackupTypes: ; d482
    ds 4

wBackupAIMoveChoice: ; d486
    ds 4

NEXTU

wTmpAttackerTypes: ; d482
    ds 4
wTmpDefenderTypes: ; d486
    ds 4

NEXTU

wTmpDmgMultiplier: ; d482
    ds 2

ENDU

; Free
    ds 4

wFlagsGymLeaderAfterHoFWin:: ds 1 ; d48e
wGymLeaderRematch:: ds 1 ; d48f

SECTION "Pokedex Seen",WRAMX[$d490],BANK[1]

wPokedexSeen: ; d490
    ds (DEX_NUM_MON / 8)
wPokedexSeenEnd:

; ─────────────────────────────────────
; TODO in main code
; ─────────────────────────────────────
SECTION "Sign",WRAMX[$d4b0],BANK[1]
wNumSigns:: ; d4b0
; number of signs in the current map (up to 16)
	ds 1
wSignCoords:: ; d4b1
; 2 bytes each
; Y, X
	ds 32
wSignTextIDs:: ; d4d1
	ds 16
; ─────────────────────────────────────

W_NUMSPRITES: ; d4e1
; number of sprites on the current map
; two bytes per sprite (movement byte 2 , text ID)
    ds 3

W_MAPSPRITEDATA: ; d4e4
; two bytes per sprite (trainer class/item ID , trainer set ID)
    ds 32

W_MAPSPRITEEXTRADATA: ; d504
    ds 39

W_TILESETBANK: ; d52b
    ds 1

W_TILESETBLOCKSPTR: ; d52c
; maps blocks (4x4 tiles) to tiles
    ds 2

W_TILESETGFXPTR: ; d52e
    ds 2

W_TILESETCOLLISIONPTR: ; d530
; list of all walkable tiles
    ds 2

W_TILESETTALKINGOVERTILES: ; d532
    ds 3

W_GRASSTILE: ; d535
    ds 1


SECTION "Items", WRAMX[$d53a], BANK[1]

wNumBoxItems: ; d53a
    ds 1
wBoxItems: ; d53b
; item, quantity
    ds 40 * 2
    ds 1 ; end

wTM: ; d58c
    ds 16 ; TM_01 ► TM_64 (1 Byte every 4 Moves)

    ds 8

; coins are in decimal
wPlayerCoins: ; d5a4
    ds 2

W_MISSABLEOBJECTFLAGS: ; d5a6
; bit array of missable objects. set = removed
    ds 32

    ds 7

; temp copy of SPRITESTATEDATA1_IMAGEINDEX (used for sprite facing/anim)
wd5cd:: db

W_MISSABLEOBJECTLIST: ; d5ce
; each entry consists of 2 bytes
; * the sprite ID (depending on the current map)
; * the missable object index (global, used for W_MISSABLEOBJECTFLAGS)
; terminated with $FF
    ds 17 * 2

W_GAMEPROGRESSFLAGS: ; d5f0
; $c8 bytes
    ds 0

W_OAKSLABCURSCRIPT: ; d5f0
    ds 1
W_PALLETTOWNCURSCRIPT: ; d5f1
    ds 1
W_FUCHSIACITYCURSCRIPT: ; d5f2
    ds 1
W_BLUESHOUSECURSCRIPT: ; d5f3
    ds 1
W_VIRIDIANCITYCURSCRIPT: ; d5f4
    ds 1
W_MUSEUM2FCURSCRIPT: ; d5f5
W_GENERICMAPCURSCRIPT ; d5f5
    ds 1
    ds 1
W_PEWTERCITYCURSCRIPT: ; d5f7
    ds 1
W_ROUTE3CURSCRIPT: ; d5f8
    ds 1
W_ROUTE4CURSCRIPT: ; d5f9
    ds 1
W_COPYCATSHOUSE2FCURSCRIPT ; d5fa
    ds 1
W_VIRIDIANGYMCURSCRIPT: ; d5fb
    ds 1
W_PEWTERGYMCURSCRIPT: ; d5fc
    ds 1
W_CERULEANGYMCURSCRIPT: ; d5fd
    ds 1
W_VERMILIONGYMCURSCRIPT: ; d5fe
    ds 1
W_CELADONGYMCURSCRIPT: ; d5ff
    ds 1
W_ROUTE6CURSCRIPT: ; d600
    ds 1
W_ROUTE8CURSCRIPT: ; d601
    ds 1
W_ROUTE24CURSCRIPT: ; d602
    ds 1
W_ROUTE25CURSCRIPT: ; d603
    ds 1
W_ROUTE9CURSCRIPT: ; d604
    ds 1
W_ROUTE10CURSCRIPT: ; d605
    ds 1
W_MTMOON1CURSCRIPT: ; d606
    ds 1
W_MTMOON3CURSCRIPT: ; d607
    ds 1
W_SSANNE8CURSCRIPT: ; d608
    ds 1
W_SSANNE9CURSCRIPT: ; d609
    ds 1
W_ROUTE22CURSCRIPT: ; d60a
    ds 1
W_ROUTE2HOUSECURSCRIPT: ; d60b
    ds 1
W_REDSHOUSE2CURSCRIPT: ; d60c
    ds 1
W_VIRIDIANMARKETCURSCRIPT: ; d60d
    ds 1
W_ROUTE22GATECURSCRIPT: ; d60e
    ds 1
W_CERULEANCITYCURSCRIPT: ; d60f
    ds 1
    ds 7
W_SSANNE5CURSCRIPT: ; d617
    ds 1
W_VIRIDIANFORESTCURSCRIPT: ; d618
    ds 1
W_MUSEUMF1CURSCRIPT: ; d619
    ds 1
W_ROUTE13CURSCRIPT: ; d61a
    ds 1
W_ROUTE14CURSCRIPT: ; d61b
    ds 1
W_ROUTE17CURSCRIPT: ; d61c
    ds 1
W_ROUTE19CURSCRIPT: ; d61d
    ds 1
W_ROUTE21CURSCRIPT: ; d61e
    ds 1
W_SAFARIZONEENTRANCECURSCRIPT: ; d61f
    ds 1
W_ROCKTUNNEL2CURSCRIPT: ; d620
    ds 1
W_ROCKTUNNEL1CURSCRIPT: ; d621
    ds 1
    ds 1
W_ROUTE11CURSCRIPT: ; d623
    ds 1
W_ROUTE12CURSCRIPT: ; d624
    ds 1
W_ROUTE15CURSCRIPT: ; d625
    ds 1
W_ROUTE16CURSCRIPT: ; d626
    ds 1
W_ROUTE18CURSCRIPT: ; d627
    ds 1
W_ROUTE20CURSCRIPT: ; d628
    ds 1
W_SSANNE10CURSCRIPT: ; d629
    ds 1
W_VERMILIONCITYCURSCRIPT: ; d62a
    ds 1
W_POKEMONTOWER2CURSCRIPT: ; d62b
    ds 1
W_POKEMONTOWER3CURSCRIPT: ; d62c
    ds 1
W_POKEMONTOWER4CURSCRIPT: ; d62d
    ds 1
W_POKEMONTOWER5CURSCRIPT: ; d62e
    ds 1
W_POKEMONTOWER6CURSCRIPT: ; d62f
    ds 1
W_POKEMONTOWER7CURSCRIPT: ; d630
    ds 1
W_ROCKETHIDEOUT1CURSCRIPT: ; d631
    ds 1
W_ROCKETHIDEOUT2CURSCRIPT: ; d632
    ds 1
W_ROCKETHIDEOUT3CURSCRIPT: ; d633
    ds 1
W_ROCKETHIDEOUT4CURSCRIPT: ; d634
    ds 2
W_ROUTE6GATECURSCRIPT: ; d636
    ds 1
W_ROUTE8GATECURSCRIPT: ; d637
    ds 2
W_CINNABARISLANDCURSCRIPT: ; d639
    ds 1
W_MANSION1CURSCRIPT: ; d63a
    ds 2
W_MANSION2CURSCRIPT: ; d63c
    ds 1
W_MANSION3CURSCRIPT: ; d63d
    ds 1
W_MANSION4CURSCRIPT: ; d63e
    ds 1
W_VICTORYROAD2CURSCRIPT: ; d63f
    ds 1
W_VICTORYROAD3CURSCRIPT: ; d640
    ds 2
W_FIGHTINGDOJOCURSCRIPT: ; d642
    ds 1
W_SILPHCO2CURSCRIPT: ; d643
    ds 1
W_SILPHCO3CURSCRIPT: ; d644
    ds 1
W_SILPHCO4CURSCRIPT: ; d645
    ds 1
W_SILPHCO5CURSCRIPT: ; d646
    ds 1
W_SILPHCO6CURSCRIPT: ; d647
    ds 1
W_SILPHCO7CURSCRIPT: ; d648
    ds 1
W_SILPHCO8CURSCRIPT: ; d649
    ds 1
W_SILPHCO9CURSCRIPT: ; d64a
    ds 1
W_HALLOFFAMEROOMCURSCRIPT: ; d64b
    ds 1
W_GARYCURSCRIPT: ; d64c
    ds 1
W_LORELEICURSCRIPT: ; d64d
    ds 1
W_BRUNOCURSCRIPT: ; d64e
    ds 1
W_AGATHACURSCRIPT: ; d64f
    ds 1
W_UNKNOWNDUNGEON3CURSCRIPT: ; d650
    ds 1
W_VICTORYROAD1CURSCRIPT: ; d651
    ds 1
    ds 1
W_LANCECURSCRIPT: ; d653
    ds 1
    ds 4
W_SILPHCO10CURSCRIPT: ; d658
    ds 1
W_SILPHCO11CURSCRIPT: ; d659
    ds 1
    ds 1
W_FUCHSIAGYMCURSCRIPT: ; d65b
    ds 1
W_SAFFRONGYMCURSCRIPT: ; d65c
    ds 1
    ds 1
W_CINNABARGYMCURSCRIPT: ; d65e
    ds 1
W_CELADONGAMECORNERCURSCRIPT: ; d65f
    ds 1
W_ROUTE16GATECURSCRIPT: ; d660
    ds 1
W_BILLSHOUSECURSCRIPT: ; d661
    ds 1
W_ROUTE5GATECURSCRIPT: ; d662
    ds 1
W_POWERPLANTCURSCRIPT: ; d663
; overload
    ds 0
W_ROUTE7GATECURSCRIPT: ; d663
; overload
    ds 1
    ds 1
W_SSANNE2CURSCRIPT: ; d665
    ds 1
W_SEAFOAMISLANDS4CURSCRIPT: ; d666
    ds 1
W_ROUTE23CURSCRIPT: ; d667
    ds 1
W_SEAFOAMISLANDS5CURSCRIPT: ; d668
    ds 1
W_ROUTE18GATECURSCRIPT: ; d669
    ds 1

;Unused ; d66a
    ds 1
W_SSANNE4CURSCRIPT: ; d66b
    ds 1
;Unused ; d66c
    ds 1
W_SAFARIZONECURSCRIPT: ; d66d
    ds 1

wGameProgressFlagsEnd:

SECTION "W_MISSABLEOBJECTFLAGS_NEW", WRAMX[$d6b8], BANK[1]

W_MISSABLEOBJECTFLAGS_NEW:
    ds 32

SECTION "HiddenItems", WRAMX[$d6f0], BANK[1]

flag_array: MACRO
    ds ((\1) + 7) / 8
ENDM
wObtainedHiddenItemsFlags: flag_array 112 ; d6f0
wObtainedHiddenCoinsFlags: flag_array 16  ; d6fe

; $00 = walking
; $01 = biking
; $02 = surfing
wWalkBikeSurfState:: db ; d700

wObtainedHiddenItemsFlags_NEW: flag_array 48 ; d701
wObtainedHiddenCoinsFlags_NEW: flag_array 8  ; d707

wImportantByte:: db ; d708

SECTION "W_TOWNVISITEDFLAG_NEW", WRAMX[$d709], BANK[1]

W_TOWNVISITEDFLAG_NEW: ; d709
; 2 bytes bit array, 1 means visited
    ds 2

W_TOWNVISITEDFLAG: ; d70b
; 2 bytes bit array, 1 means visited
    ds 2

wSafariSteps: ; d70d
; starts at 502
    ds 2

W_FOSSILITEM: ; d70f
; item given to cinnabar lab
    ds 1

W_FOSSILMON: ; d710
; mon that will result from the item
    ds 1

wFossilSteps: ; d711
    ds 2

wEnergySteps: ; d713
    ds 1

wJumpingAnimationStep: ; d714
    ds 1

W_RIVALSTARTER: ; d715
    ds 1

wAdventureMap:: db ; d716

W_PLAYERSTARTER: ; d717
    ds 1

; sprite index of the boulder the player is trying to push
wBoulderSpriteIndex:: db

wLastBlackoutMap:: db

; destination map (for certain types of special warps, not ordinary walking)
wDestinationMap:: db

wLastBlackoutAdventureMap:: db ; d71b

SECTION "wUnusedD71F",WRAMX[$d71f],BANK[$1]

;joenote - used as a backup address for a stat being raised/lowered via stat mods
    ;0 = none
    ;1 = attack
    ;2 = defense
    ;3 = speed
    ;4 = special
    ;5 = accuracy
    ;6 = evasion
wBackupStatRaisedLoweredType:: db ; d71f

wBackupDamage:: ; d720
    ds 2

SECTION "wUnusedD722",WRAMX[$d722],BANK[$1]

UNION

wTempEnemyMinMaxIVAtk:: db
wTempEnemyMinMaxIVDef:: db
wTempEnemyMinMaxIVSpd:: db
wTempEnemyMinMaxIVSpc:: db

NEXTU

wTempExclusive:
wTempExclusiveByte01:: db
wTempExclusiveByte02:: db
wTempExclusiveByte03:: db

ENDU

wRivalStarterIV_AtkDef:: db ; $d726
wRivalStarterIV_SpdSpc:: db ; $d727

; Free
ds 1 ; $d728

wPalletPikachuIV_AtkDef:: db ; $d729
wPalletPikachuIV_SpdSpc:: db ; $d72a

wSurfingMonID:: db ; $d72b

; bit 0: if not set, the 3 minimum steps between random battles have passed
; bit 1: prevent audio fade out
wd72c:: db

; This variable is used for temporary flags and as the destination map when
; warping to the Trade Center or Colosseum.
; bit 0: sprite facing directions have been initialised in the Trade Center
; bit 3: do scripted warp (used to warp back to Lavender Town from the top of the pokemon tower)
; bit 4: on a dungeon warp
; bit 5: don't make NPCs face the player when spoken to
; Bits 6 and 7 are set by scripts when starting major battles in the storyline,
; but they do not appear to affect anything. Bit 6 is reset after all battles
; and bit 7 is reset after trainer battles (but it's only set before trainer
; battles anyway).
wd72d:: db

; bit 0: the player has received Lapras in the Silph Co. building
; bit 1: set in various places, but doesn't appear to have an effect
; bit 2: the player has healed pokemon at a pokemon center at least once
; bit 3: the player has a received a pokemon from Prof. Oak
; bit 4: disable battles
; bit 5: set when a battle ends and when the player blacks out in the overworld due to poison
; bit 6: using the link feature
; bit 7: set if scripted NPC movement has been initialised
wd72e:: db

; Free
wd72f:: db

; bit 0: NPC sprite being moved by script
; bit 5: ignore joypad input
; bit 6: print text with no delay between each letter
; bit 7: set if joypad states are being simulated in the overworld or an NPC's movement is being scripted
wd730:: db

; Free
wd731:: db

; bit 0: play time being counted
; bit 1: remnant of debug mode; only set by the debug build.
; if it is set:
; 1. skips most of Prof. Oak's speech, and uses NINTEN as the player's name and SONY as the rival's name
; 2. does not have the player start in floor two of the player's house (instead sending them to [wLastMap])
; 3. allows wild battles to be avoided by holding down B
; furthermore, in the debug build:
; 4. allows trainers to be avoided by holding down B
; 5. skips Safari Zone step counter by holding down B
; 6. skips the NPC who blocks Route 3 before beating Brock by holding down B
; 7. skips Cerulean City rival battle by holding down B
; 8. skips Pokémon Tower rival battle by holding down B
; bit 2: the target warp is a fly warp (bit 3 set or blacked out) or a dungeon warp (bit 4 set)
; bit 3: used warp pad, escape rope, dig, teleport, or fly, so the target warp is a "fly warp"
; bit 4: jumped into hole (Pokemon Mansion, Seafoam Islands, Victory Road) or went down waterfall (Seafoam Islands), so the target warp is a "dungeon warp"
; bit 5: currently being forced to ride bike (cycling road)
; bit 6: map destination is [wLastBlackoutMap] (usually the last used pokemon center, but could be the player's house)
wd732:: db

; bit 0: running a test battle
; bit 1: prevent music from changing when entering new map
; bit 2: skip the joypad check in CheckWarpsNoCollision (used for the forced warp down the waterfall in the Seafoam Islands)
; bit 3: trainer wants to battle
; bit 4: use variable [W_CURMAPSCRIPT] instead of the provided index for next frame's map script (used to start battle when talking to trainers)
; bit 7: used fly out of battle
W_FLAGS_D733: ; d733
    ds 1

SECTION "wEventFlags",WRAMX[$d747],BANK[$1]

wEventFlags: ; $d747

SECTION "DenimEventFlags",WRAMX[$d881],BANK[$1]

wEventEncounterSaraBit2      ; d881 ; bit 2
wEventNotTakeTM60Bit2        ; d881 ; bit 2
wEventErikMeetSaraBit3       ; d881 ; bit 3
    ds 1

wEventBeatArticunoBit2       ; d882 ; bit 2
wEventBeatDratiniBit3        ; d882 ; bit 3
wEventEnableOakLastPkmnBit4  ; d882 ; bit 4
wEventBeatAerodactylBit5     ; d882 ; bit 5
wEventEnableDojoLastPkmnBit6 ; d882 ; bit 6
wEventEncounterMewBit7       ; d882 ; bit 7
    ds 1

wEventRevealSafariGhostBit0  ; d883 ; bit 0
wEventRouteD1Trainer0Bit1    ; d883 ; bit 1
    ds 1

SECTION "W_GRASSRATE",WRAMX[$d887],BANK[$1]

W_GRASSRATE: ; d887
    ds 1

W_GRASSMONS: ; d888
    ds 20

wEnemyPartyCount: ; d89c
    ds 1
wEnemyPartyMons: ; d89d
    ds 6
    ds 1 ; end

; Overload enemy party data
W_WATERRATE EQU $d8a4
W_WATERMONS EQU $d8a5

wEnemyMons:

wEnemyMon1: ; d8a4
wEnemyMon1Species: ; d8a4
    ds 1
W_ENEMYMON1HP: ; d8a5
    ds 2

    ds 7

W_ENEMYMON1MOVE3: ; d8ae
    ds 44
W_ENEMYMON2MOVE3: ; d8da
    ds 44
W_ENEMYMON3MOVE3: ; d906
    ds 44
W_ENEMYMON4MOVE3: ; d932
    ds 44
W_ENEMYMON5MOVE3: ; d95e
    ds 44
W_ENEMYMON6MOVE3: ; d98a
    ds 34

W_ENEMYMON1OT: ; d9ac
    ds 11
W_ENEMYMON2OT: ; d9b7
    ds 11
W_ENEMYMON3OT: ; d9c2
    ds 11
W_ENEMYMON4OT: ; d9cd
    ds 11
W_ENEMYMON5OT: ; d9d8
    ds 11
W_ENEMYMON6OT: ; d9e3
    ds 11

W_ENEMYMON1NAME: ; d9ee
    ds 11
W_ENEMYMON2NAME: ; d9f9
    ds 11
W_ENEMYMON3NAME: ; da04
    ds 11
W_ENEMYMON4NAME: ; da0f
    ds 11
W_ENEMYMON5NAME: ; da1a
    ds 11
W_ENEMYMON6NAME: ; da25
    ds 11

W_TRAINERHEADERPTR: ; da30
    ds 2

    ds 7

W_CURMAPSCRIPT: ; da39
; index of current map script, mostly used as index for function pointer array
; mostly copied from map-specific map script pointer and wirtten back later
    ds 1

    ds 6

W_PLAYTIMEHOURS: ; da40
    ds 2
W_PLAYTIMEMINUTES: ; da42
    ds 2
W_PLAYTIMESECONDS: ; da44
    ds 1
W_PLAYTIMEFRAMES: ; da45
    ds 1

    ds 1

W_NUMSAFARIBALLS: ; da47
    ds 1

    ds 56

W_NUMINBOX: ; da80
; number of mons in current box
    ds 22

W_BOXMON1DATA: ; da96
    ds 33
W_BOXMON2DATA: ; dab7
    ds 33 * 19

; dd2a

; dee1

; ────────────────────────────────────────────────────

SECTION "DenimFlags",WRAMX[$dee2],BANK[1]

wPrintBattleValueBit0      ; dee2 ; bit 0 = Trigger Print Battle Value
wTownMapBeforeJoypadBit0   ; dee2 ; bit 0 = Show Town Map Before Joypad Press
wFlagFlyingMonSpriteBit0   ; dee2 ; bit 0 = Force to Load Mon Sprite with $0040 offset
wFlagUpDownSideEffectBit0  ; dee2 ; bit 0 = Run Amnesia/SwordDance Side Effect
wFlagLearnAfterEvolutBit0  ; dee2 ; bit 0 = Learn Move after Evolution
wFlagValueToPlayerBit1     ; dee2 ; bit 1 = Print Battle Value to Player
wFlagSortMoveBit1          ; dee2 ; bit 1 = Sort Moves in Moves Menu (SELECT)
wFlagFlyingMonSpriteBit1   ; dee2 ; bit 1 = Force to Load Mon Sprite with $0080 offset
wOverworlStrengthAnimBit1  ; dee2 ; bit 1 = Force Overworld Strength Animation
wNoExpToLastPartyMonBit1   ; dee2 ; bit 1 = Negate Gain Exp to Last Party Mon (Just Caught)
wFlagShinyBit2             ; dee2 ; bit 2
wFlagFlyingMonSpriteBit2   ; dee2 ; bit 2 = Force to Load Mon Sprite with $0880 offset
wOverworldPressABit2       ; dee2 ; bit 2 = Press A in Overworld (talk with invisible sprite in Unknown Dungeon Gengar)
wFlagBaloonSpriteBit3      ; dee2 ; bit 3 = Enable Baloon Sprite durint Trade
wTestEvoDuringBattleBit3   ; dee2 ; bit 3 = Enable to Test at least one evolution during battle
wFlagBackSpritePlayerBit4  ; dee2 ; bit 4
wForceSortPartyWSelectBit4 ; dee2 ; bit 4 = Select Pressed Force Sort Party
wDisableAutoRedrawMapBit5  ; dee2 ; bit 5 = Disable Auto call of "RedrawMapView" after run "ReplaceTileBlock"
wMoveDetBoxActualMonBit5   ; dee2 ; bit 5 = Consider Actual Mon Type when "CheckSTAB" during "PrintMoveDetailsBox"
wFlagBackFrontSpriteBit56  ; dee2 ; bit 5
                           ; dee2 ; bit 6
wMustRedrawMapBlockBit6    ; dee2 ; bit 6 = Indicate that must "RedrawMapView" after run "ReplaceTileBlock"
wFlagFlashingHealBallBit7  ; dee2 ; bit 7
wSpriteOAMBySpeciesBit7    ; dee2 ; bit 7 = Flag Single Mon ID Sprite
wFlagBattleCureBit7        ; dee2 ; bit 7 = Print "Cure" intead of damage
    ds 1

wFlagPlaceTitleScreen ; dee3 = counter for title screen
wTempStatHI           ; dee3
wSpriteOAMBySpeciesId ; dee3
wTempMoveEnergy       ; dee3 = Temp Buffer for Move Energy
wTempMovePowerHI      ; dee3 = Temp Move Power 1st Byte
wTempInitialPalette   ; dee3 = Initial Background Palette (rBGP) during Power Plant Explosion
wBufferPointerByte1   ; dee3 = Buffer Pointer Byte 01
wTempCountStatusCond  ; dee3 = Number of Status Cond Icon
    ds 1

wMaxLevel              ; dee4
wAvgLevel              ; dee4
wTmpHPIV               ; dee4 = temporary slot for HP IV from other IV (for debug statusscreen1)
wTmpRepelQty           ; dee4
wChoicePkmnMoveDeleter ; dee4
wTempStatLO            ; dee4
wMonIdCryAndDex        ; dee4 = Mon ID used for PlayCryAndDisplayPokedex
wTempEnemyMinMaxIV     ; dee4 = Temp Min Enemy IV Value
wTempMovePowerLO       ; dee4 = Temp Move Power 2nd Byte
wBufferPointerByte2    ; dee4 = Buffer Pointer Byte 02
wTempBoxSlot           ; dee4 = Temp Buffer for Printing Box Slot
wSpriteOAMBySpcAltForm ; dee4
    ds 1

wStatusScreen2OAMBit0       ; dee5 ; bit 0 = Write OAM in Status Screen 2
wOverworlLightAnimBit0      ; dee5 ; bit 0 = Force Overworld Light Animation
wDontCheckEnergySkillBit0   ; dee5 ; bit 0 = Skip Energy Check during first time Learn Skill
wDisableEncounterBit1       ; dee5 ; bit 1 = Disable Pallet's Pikachu Encounter
wFlagNoHpPalBit2            ; dee5 ; bit 2
wOverworlNoTextBit2         ; dee5 ; bit 2 = Disable Overworld Text
wDisableEncounterBit3       ; dee5 ; bit 3 = Disable Pewter's Eevee Encounter
wFlagForceGhostPalBit4      ; dee5 ; bit 4 = Force Ghost Palette during Ghost Marowak Encounter
wOverworlLightSoundBit4     ; dee5 ; bit 4 = Force Overworld Light Sound
wForceShowPokedexBit5       ; dee5 ; bit 5 = Show Pokedex during first Seen in Battle
wBattlePokedexUsedBit5      ; dee5 ; bit 5 = Set Pokedex used in battle
wWaitReleaseJoyBit5         ; dee5 ; bit 5 = Enable Waiting Joy Release in "menuloop"
wTestWrapInMenuInputBit6    ; dee5 ; bit 6 = Enable to Test if Cursor try to "wrap" during MenuInput, if positive reset it
wFirstExpAllMessageBit6     ; dee5 ; bit 6
wSelectInOverworldOnBit6    ; dee5 ; bit 6
wStatusScreenJustLoadBit6   ; dee5 ; bit 6 = Status Screen Picture Just Load
wPokedexScreenJustLoadBit6  ; dee5 ; bit 6 = Pokedex Screen Picture Just Load
wDebugEnemyMoveBit7         ; dee5 ; bit 7
wFlagMoveRelearnEngagedBit7 ; dee5 ; bit 7
wFlagFollowBoulderBit7      ; dee5 ; bit 7 = Force player to follow Boulder
wSkipTextInPokedexBit7      ; dee5 ; bit 7 = Skip Text during Show Pokedex in Battle
    ds 1

wOverworldGoToDarkBit0      ; dee6 ; bit 0 = Force Overworld "CheckDarkMap"
wOverworldDigAnimationBit1  ; dee6 ; bit 1 = Force Overworld Dig/Auger Animation
wVBlankDrawHoleBit2         ; dee6 ; bit 1 = Force to Draw Hole under Player during VBlank
wFlagListMenuSpc:           ; dee6 ; bit 0 = BadgeName
                            ; dee6 ; bit 1 = Celadon Mart Elevator
                            ; dee6 ; bit 2 = Silph Co Elevator
                            ; dee6 ; bit 3 = Rocket Hideout Elevator
wHyperBeamUnknownTypeBit4   ; dee6 ; bit 4 = Set Hyper Beam to Unknown Type
wWriteInGenericBufferBit4   ; dee6 ; bit 4 = Force to Save Moves List in GenericBuffer+1
wCollisionWithSpriteBit5    ; dee6 ; bit 5 = Set during start menu if there is a sprite in front of player
wSpecialTrainerMovesBit5    ; dee6 ; bit 5 = Set before "AddPokemonToParty" to Skip "WriteMonMoves" cause SpecialTrainer
wNoSkillInListBit6          ; dee6 ; bit 6 = Don't Load Skill in List
wNoExclusiveInListBit7      ; dee6 ; bit 7 = Don't Load Exclusive in List
    ds 1

wLastTechMachIdUsed: ; dee7
    ds 1

wNewMonIdDuringLearnMove: ; dee8
wBackupDarkMap            ; dee8
    ds 1

; TODO : Check it! maybe can be dismiss
; because "Synchronize" was been moved
; to OverworldLoop (Not yet in VBlank)
wFlagDisableSynchronizeBit0: ; dee9 ; bit 0 = Disable Synchronize Party
    ds 1

wExplodeFlag:          ; deea
    ds 1

wBackupHealthBarWidth: ; deeb
    ds 1

wMaxNotExclMoveSlotId: ; deec
    ds 1

    ds 3 ; Free

; ────────────────────────────────────────────────────

SECTION "DenimBuffer",WRAMX[$def0],BANK[$1]

DENIM_BUFFER_LENGHT EQUS "80" ; Number of Byte

UNION

wMoveRelearnerMoveList: ; def0
    ds DENIM_BUFFER_LENGHT

NEXTU

wBufferList: ; def0
    ds DENIM_BUFFER_LENGHT - 1
    db ; end list

NEXTU

wTmpTrainerHeaderBank:
    ds 1
wTmpTrainerHeaderPointer:
    ds 2
wTmpPointerToMapCurrentScript:
    ds 2
wTmpTrainerHeader:
    ds 4

NEXTU

wLocationMonOvSprInstruction: ; def0
    ds 6*6
    ds 2*6

NEXTU

wCollisionRule:: db ; def0
; Debug Collision Rule

wCollisionFlag:: db ; def1
; bit 0 = Try Jumping
; bit 1 = Try Stop Surfing
; bit 2 = Can Surfing
; bit 3 = Try Pushing Boulder
; bit 4 = Try Walking Sprite

NEXTU

; ─────────────────────────────────
; Memory used in "WriteMonMoves"
; ─────────────────────────────────

wStoreAttackPointer::
    ds 2

wWriteMonMovesFlags::
wSleepEffectInMovesBit0 ; bit 0 = Sleep Effect in Actual Moves
wDreamEaterInMovesBit1  ; bit 1 = Dream Eater in Actual Moves
wRandomMoveChoiceBit7   ; bit 7 = Enable with Wild (no AI) Mon or "stupid" trainer when "choice moveset"
    ds 1

wCountActualDamageMove:: db
wCountActualZeroMove:: db

wMoveForgotPriority::
    ds 4

wNewMove::

wNewMoveNum:: db
wNewMoveEff:: db
wNewMovePwr:: db
wNewMoveTyp:: db
wNewMoveAcr:: db
wNewMoveEne:: db

wActualMoves::

wActualMove01Num:: db
wActualMove01Eff:: db
wActualMove01Pwr:: db
wActualMove01Typ:: db
wActualMove01Acr:: db
wActualMove01Ene:: db

wActualMove02Num:: db
wActualMove02Eff:: db
wActualMove02Pwr:: db
wActualMove02Typ:: db
wActualMove02Acr:: db
wActualMove02Ene:: db

wActualMove03Num:: db
wActualMove03Eff:: db
wActualMove03Pwr:: db
wActualMove03Typ:: db
wActualMove03Acr:: db
wActualMove03Ene:: db

wActualMove04Num:: db
wActualMove04Eff:: db
wActualMove04Pwr:: db
wActualMove04Typ:: db
wActualMove04Acr:: db
wActualMove04Ene:: db

; ─────────────────────────────────

NEXTU

wBlkCurrentPaletteColor: ; def0
    ds 1
wBlkCoordinateX1Left: ; def1
    ds 1
wBlkCoordinateY1Upper: ; def2
    ds 1
wBlkCoordinateX2Right: ; def3
    ds 1
wBlkCoordinateY2Lower: ; def4
    ds 1

NEXTU

wBattleValueToPrint: ; def0
    ds 2
wBattleValueCounter: ; def2
    ds 1

NEXTU

wBufferTypeEffects: ; def0
    ds DENIM_BUFFER_LENGHT
wBufferTypeEffectsEnd:

ENDU

wDenimBufferEnd:
    db

; ────────────────────────────────────────────────────

SECTION "wFlagGameBoyColor", WRAMX[$dfff], BANK[1]

wFlagGameBoyColor: ; dfff
    ds 1

SECTION "WRAM Bank 2", WRAMX, BANK[2]

    ds 135

wLastrBGPUsed: ; d087
    ds 1

wLastrOBP0Used: ; d088
    ds 1

wPointerToCurrentPaletteByteLSB: ; d089
    ds 1

wForceVRAM2Writing: ; d08a
    ds 1

    ds 116

wExceptionPaletteGbc ; d0ff
    ds 1

wPreLoadOfVRAM2: ; d100
    ds 1024

SECTION "SearchMoveToReplaceTestCase", WRAMX[$d500], BANK[2]

UNION

wPointerToNextTestCase:: dw

wDebugActualMoveList_Bank2:: ds 4
wMoveForgotPriority_Bank2:: ds 4
wNewMoveID_Bank2:: db

ds 9 * 100

ENDU