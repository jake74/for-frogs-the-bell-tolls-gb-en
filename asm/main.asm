.gb

//Format hex to ASM db thing
//Find: [0-9A-Z][0-9A-Z]
//Replace: ,\$$&
//Replace example: xxxxxxxxx$&xxxxxxxxx

// Remove metadata from script dump
//                   "metadata": \{\r\n.*\r\n.*\r\n.*\r\n.*\r\n                  \},*\r\n

.open ".\roms\Kaeru no Tame ni Kane wa Naru (NEW).gb",0

TextMusicBuffer			equ 0xC482
TextSfxBuffer			equ 0xFBF0	// OLD: 0xc4a6
TextSpeedBuffer			equ TextSfxBuffer+TextBufferLineSize+TextBufferLineSize	// OLD: 0xC4CA

PlaySFX					equ	0x5B1E

ExpandedNameRAM			equ 0xD180	// OLD: 0xCBDF
ExpandedName1SRAM		equ 0xA5BE	// OLD: 0xA01D
ExpandedName2SRAM		equ 0xB5BE	// OLD: 0xB01D

ExpandedNameSize		equ 0x6 // OLD: 0x4

UnderscoreChar			equ 0x48
NullChar				equ 0xFF
SpaceChar				equ 0xFF
SpaceChar2				equ	0x49
NameScreenSpaceChar		equ 0xDF
NameSlotNumber			equ 0xFF8D
CurrentBank				equ 0xB0
TextType				equ 0xC473
NameLocation			equ 0xc406

// VWF
VramTileMapStart		equ 0xDA00
Width					equ VramTileMapStart+0x2
VramTileStart			equ Width+0x2
GFXIndexer				equ VramTileStart+0x2		// Basically stored the font chr location
CharToWrite				equ GFXIndexer+0x2
FontWidth				equ CharToWrite+0x2

Tile1Buffer				equ FontWidth+0x2
Tile2Buffer				equ Tile1Buffer+0x8
CurrentTileId			equ Tile2Buffer+0x8
DoIRQWrite				equ CurrentTileId+0x2
DoIRQWriteType			equ DoIRQWrite+0x1
DoTilemapWrite			equ DoIRQWriteType+0x1

// VWF constants
TileHeight				equ 0x8

TextboxPosition			equ 0xc471
TextBuffer				equ 0xCAC2
TextBufferLineSize		equ 0x23
DialogueTileStart		equ 0x95E0
DialogueStartTileId		equ 0x5E
DialogueTextOffset		equ 0x21
DialogueDelimeter		equ 0xff

VBlankVWFWriteFlag		equ 0x1

NewTextBuffer			equ 0xCB50

NextTileCharId			equ 0x7E
NextTileCharIdNoWrite	equ 0x7F
NextTileUntilCharId		equ 0x80

NumberDiff				equ 0x34


////////////////////////////////////
// Bank 00
////////////////////////////////////
	//----------------------------
	// Expand pointer from 2 bytes => 3 bytes
	//----------------------------

	Bank			equ 0x8A
	BankSwitch		equ 0x07A3

	.org 0x0000240A
		.fill 0x45
	.org 0x0000240A
	
	LABEL_240A:
		ldh a, (0xB0)
		push af
		
		// Switch to bank with pointer table
		ld a, 0x20 // Pointer table bank
		call BankSwitch
		
		push hl // HL contains the dialogue id
		
		// Get location of pointer entry
		
		sla l
		rl h
		sla l
		rl h

		ld de, 0x4000
		add hl, de
		
		// Read pointer. Map to CPU address
		
		inc hl
		inc hl
		ld a, (hl) // bank
		ldh (Bank), a
		dec hl
		dec hl
		
		ldi a, (hl) // lo
		ld h, (hl) // hi
		
		ld l, a
		ld de, 0x4000
		add hl, de
		
		ld d, h
		ld e, l
		ld hl, (0xC47F)
		ld (hl), e
		inc hl
		ld (hl), d
		
		pop hl
		ld b, h
		ld c, l
		ld hl, 0x5D68
		
		ldh a, (Bank)
		ld (0xC481), a
		pop af
		jp BankSwitch
	
	.headersize 0x0
	.org 0x00000203
		call VwfIrqHandling
		ei

	.org 0x000025F8
		call WriteVWFToVram
		ret

////////////////////////////////////
// Bank 01
////////////////////////////////////

	//----------------------------
	// Change default name
	//----------------------------
	.headersize 0x0
	.org 0x0000354D
		.loadtable ".\asm\tbl\CHR - New.tbl"
		.strn "____"

////////////////////////////////////
// Bank 02
////////////////////////////////////
	//----------------------------
	// Title intro: Adjust characters loaded into VRAM
	//----------------------------
	LineNumber			equ 0x8a

	// Set tilemap for "New Game"
	.headersize 0
	.org 0x0000B7A9
		.headersize 0x000077A9-0x0000B7A9
		NewGameOptionTilemap:
		db 0xB8,0x03,0x04,0x05,0x06,0x07,0x08,0xB8,0xB8
		
	// Set tilemap for "Continue"
	.headersize 0
	.org 0x0000B9D0
		.headersize 0x000077A9-0x0000B7A9
		ContinueOptionTilemap:
		db 0xB8,0x09,0x0A,0x0B,0x0C,0x0D,0x0E,0xB8,0xB8
		
	.headersize 0
	.org 0xB06D
		.fill 0x9
		
	.headersize 0
	.org 0x0000B06D
		.headersize 0x0000706D-0xB06D
		call TitleIntroWriteText_Startup
	
	// Change title screen => intro transition to reload startup asm
	.headersize 0
	.org 0xB4C1
		.headersize 0x0000733C-0xB33C
		call TitleIntroWriteText_Startup2
		
	// Remove old tilemap writing
	.headersize 0
	.org 0x0000B0EE
		.fill 0x68
	.org 0x0000B0EE
		.headersize 0x0000706D-0xB06D

		// Skip the writing the first line (messes with the border)
		ldh a, (LineNumber)
		cp 0x00
		jr z, IntroWriteExit

		ld a, 0x00
		
		IntroWriteLoop:
			push af
		
			// Set tile start
			//ld hl, CurrentTileId
			//ld a, 0x30
			//ld (hl), a
			
			// Setup tile start
			pop af
			push af
			add a,a
			ld c,a
			ld b,0x0
			
			ldh a, (LineNumber)
			bit 0, a
			jp z,IntroWriteLoop_IsEven
				ld hl,IntroTileStartTableTop
				jp IntroWriteLoop_EvenCheckDone
				
			IntroWriteLoop_IsEven:
				ld hl,IntroTileStartTableBottom
			IntroWriteLoop_EvenCheckDone:
			
			add hl,bc
			
			ld a,(hl+)
			ld d,a
			ld a,(hl+)
			ld e,a
			
			// Read pointer
			ldh a, (LineNumber)
			add a,a
			add a,a
			add a,a
			
			pop bc
			push bc
			
			add a,b
			add a,b
		
			ld b,0x0
			ld c,a
			
			ld hl,IntroTextPointerTable
			add hl,bc
			ld a,(hl+)
			ld b,a
			ld a,(hl+)
			ld h,a
			ld a,b
			ld l,a
			
			ld a,0x1
			ld (DoIRQWrite),a
			ld a,0x0
			ld (DoTilemapWrite),a
			
			call WriteVWFToVramNoIrqState
			
			pop af
			inc a
			
			cp 0x03
			jr nz, IntroWriteLoop
			
		IntroWriteExit:
			ld a, 0x81
			ldh (0x8b), a
			ld hl, 0xc45c
			inc (hl)
			ret
				
	//----------------------------
	// Title screen: expand menu size
	//----------------------------
	
	NewGameVramLocation		equ 0x99C6	// 0x99C8
	ContinueVramLocation	equ 0x9E06	// 0x9E08
	TextSize				equ	0x09	// 0x5
	
	// New game
	.headersize 0
	.org 0x0000B2BB // Expand string size
		ld a, 0x1A
	.org 0x0000B2C6
		ld b, TextSize
	
	.org 0x0000B2CB // Move new game to left
		ld bc, NewGameVramLocation // ld bc, 0x99C8
	
	
	// Continue
	.org 0x0000B2DE
		ld hl, ContinueOptionTilemap
	.org 0x0000B2D9
		ld a, 0x1A
	.org 0x0000B2E4
		ld b, TextSize
	.org 0x0000B2E9
		ld bc, ContinueVramLocation
		
	//----------------------------
	// Title screen: Adjust blanking code
	//----------------------------
		
	.org 0x0000B32B
		ld hl, NewGameVramLocation
		ld b, TextSize
		ld a, 0xBF
		call 0xF11
		ld hl, ContinueVramLocation
		ld b, TextSize
		ld a, 0xBF
		call 0xF11
		
	//----------------------------
	// Title screen: Cursor position
	//----------------------------
	
	.org 0x0000B381
		ld b, 0x30

	//----------------------------
	// Name Screen: Change backspace action
	//----------------------------
	.headersize 0x0
	.org 0x0000B5C6
		.fill 0x3
	.org 0x0000B5C6
		.headersize 0x000075C6-0x0000B5C6
		jp NameBackspace
		NameBackspaceOut:
		
	//----------------------------
	// Name Screen: Relocate name read
	//----------------------------
	.headersize 0x0
	.org 0x0000B5AE
		ld hl, ExpandedNameRAM
		
	//----------------------------
	// Name Screen: Print to VRAM
	//----------------------------
	NameScreenVRAM		equ 0x9868
	
	.headersize 0x0
	.org 0x0000B5D6
		.fill 0x2F
	.org 0x0000B5D6
		.headersize 0x000075D6-0x0000B5D6
		ld a, ExpandedNameSize+0x10
		ld (0xC200), a
		
		ld b, ExpandedNameSize+1
		ld hl,ExpandedNameRAM
		ld de, 0xC200
		
		NameScreenPrintLoop:
			ld (de), a
			ld a, (hl)
			call 0x7605
			inc hl
			inc de
			dec b
		jp nz,NameScreenPrintLoop
		
		ld bc, NameScreenVRAM
		jp 0x537
		
	//----------------------------
	// Name Screen: Transfer name
	//----------------------------
	.headersize 0x0
	.org 0x0000B55A
		.fill 0x38
	.org 0x0000B55A
		.headersize 0x0000755A-0x0000B55A
		ld hl, ExpandedNameRAM-1
		ld b, ExpandedNameSize+1
		TransferNameLoop:
			ldi (hl), a
			ld a, (hl)
			call 0x7595
			dec b
		jp nz,TransferNameLoop
		
		ldi (hl), a
		ld a, 0x01
		ldh (0xC8), a
		ld a, 0x00
		ld (0xC427), a
		xor a
		ld (0xC45C), a
		ret
		
	//----------------------------
	// Name Screen: Forward limit
	//----------------------------
	
	.headersize 0x0
	.org 0x0000B5BD
		cp ExpandedNameSize
		
	//----------------------------
	// Name Screen: Forward limit
	//----------------------------
		.headersize 0x0
		.org 0x0000B41C
			.fill 0x3
		.org 0x0000B41C
			.headersize 0x0000741C-0x0000B41C
			call NameRamTransfer
			
	//----------------------------
	// Game: Name size (printing)
	//----------------------------
		.headersize 0x0
		.org 0x0000B555
			ld a, ExpandedNameSize+0x20
	
	//----------------------------
	// Name screen: block whitespace input
	//----------------------------
		.org 0x0000B5AB
			.headersize 0x000075AB-0x0000B5AB
			jp WhitespaceSkip
			WhitespaceSkipOut:
			
	//----------------------------
	// Name Screen: Adjust characters loaded into VRAM
	//----------------------------
	.headersize 0x0
	.org 0x0000B3E2
		ld hl, 0x3B00
	
	.org 0x0000B3EA
		ld hl, 0x8E00
	
	.org 0x0000B3FD
		cp 0x80
		
	//----------------------------
	// Name Screen: add label printing
	//----------------------------	
		
	.org 0x0000B40C
		.fill 0x3
	.headersize 0x0
	.org 0x0000B40C
		.headersize 0x0000740C-0x0000B40C
		call NameScreenPrintLabels
	
	//----------------------------
	// Name Screen: etc
	//----------------------------
	
	// Name cursor (TOP) X
	.headersize 0x0
	.org 0x0000B4D8
		add a, 0x3C

	//----------------------------
	// Name Screen: Adjust input
	//----------------------------
	
	.headersize 0x0
	.org 0x0000B60C
		add a, 0x00
	
	.org 0x0000B7D7
		.loadtable ".\asm\tbl\CHR - New.tbl"
		.strn "ABCDEFGHIJKLMNO"
		.strn "PQRSTUVWXYZ    "
		.strn "abcdefghijklmno"
		.strn "pqrstuvwxyz    "
		.strn "               "
		.strn "               "
	
////////////////////////////////////
// Bank 03
////////////////////////////////////

		
	//----------------------------
	// Name printing: Size in dialouge
	//----------------------------
	.headersize 0x0
	.org 0x0000DEA0
		ld a, ExpandedNameSize
		
	//----------------------------
	// Name printing: Trim
	//----------------------------
	.headersize 0x0
	.org 0x0000D85B
		.fill 0x3
	.org 0x0000D85B
		.headersize 0x0000585B-0x0000D85B
		call PrintName
	
	.headersize 0x0
	.org 0x0000D859
		.fill 1
		
	//----------------------------
	// Name printing: Tilemap
	//----------------------------	
	.org 0x4F520
	.loadtable ".\asm\tbl\CHR - New.tbl"
	
	.strn "                    "
	.strn " ",0x50,0x51,0x52,0x53,0x54,0x55,0x56,0x57,0x58,0x59,0x5A,0x5B,0x5C,0x5D,"     "
	.strn "                    "
	.strn "    ",0x60,0x61,0x62,0x63,"______      "
	.strn "                    "
	.strn "╔══════════════════╗"
	.strn "║ABCDE FGHIJ KLMNO ║"
	.strn "║                  ║"
	.strn "║PQRST UVWXY Z     ║"
	.strn "║                  ║"
	.strn "║abcde fghij klmno ║"
	.strn "║                  ║"
	.strn "║pqrst uvwxy z     ║"
	.strn "║                  ║"
	.strn "║                  ║"
	.strn "║                  ║"
	.strn "║                  ║"
	.strn "╚══════════════════╝"
	
	

	//----------------------------
	// Diary Screen
	//----------------------------
	// There's hardcoded pointers but it's really not worth reading them

	// セラワェ王子　日Xちょう
	//　どうしますか？
	
	.loadtable ".\asm\tbl\CHR - Short - New.tbl"
	.org 0x0000E208
		.headersize -0x00008000
		DiaryDiary:
		// 0xE210:　日記ちょう
			.strn "######Diary########"

		//0xE242:　どの日記で
		//0xE24E:　はじめますか？
		DiaryHeading:
			.strn "  The Diary of########"

		DiaryLoadWhich:
			.strn "#Load####"
			.strn "#which####"
			.strn "#diary####"
			.strn "#entry?####"
			
		//0xE27A:　どの日記を
		//0xE288:　けしますか？
		DiaryEraseWhich:
			.strn "#Erase###"
			.strn "#which####"
			.strn "#diary####"
			.strn "#entry?##########"
		
		// 0xE2B0:　どうしますか？
		DiaryWhich:
			.strn "#Which###"
			.strn "#one?####"
			.strn "########"
			.strn "########"
		
		DiaryBlank:
			.strn "#######"
			.strn "#######"
			.strn "#######"
			.strn "#######"
			.strn "#######"

		// 0xE304:　どのぺーじからよみますか？
		DiaryChoose:
			.strn "#Choose a##"
			.strn "#page to###"
			.strn "#read.###"
			.strn "########"
		
		// 0xE33E:　どの日記に
		// 0xE34C:　きろくする？
		DiaryWriteWhich:
			.strn "#Write to##"
			.strn "#which####"
			.strn "#entry?###"

		//0xE374:　きろくしました
		//0xE390:　たびを
		//0xE39E:　つづけますか？
		DiaryContinue:
			.strn "#Progress#"
			.strn "#recorded.#"
			.strn "#Continue##"
			.strn "#playing?##"
			
		// 0xE3AE:　日記けす
		DiaryErase:
			.strn "#Erase##"
		
		// 0xE3BC:　もどる
		DiaryBack:
			.strn "#Back####"

		// 0xE3CA:　日記つける
		// 0xE3E6:　日記たる
		DiaryWrite:
			.strn "#Write##"
			.strn "#########"
			.strn "#Read####"
			.strn "#########"
		
		// 0xE402:　YES
		// 0xE41E:　NO
		DiaryYesNo:
			.strn "#Yes#####"
			.strn "#######"
			.strn "#No######"
			.strn "#######"
	
		// 王子 ___ Ch #
		DiaryNameBlank:
			.strn "#____###"
			.strn "#######"
			.strn "#____###"
			.strn "#######"
		
	//----------------------------
	// Diary screen: Expand name
	//----------------------------
	// Exiting journal entry
	.headersize 0x0
	.org 0x0000C8F9
	    ld hl, NameLocation
		ld de, 0x080d
			
	//----------------------------
	// Diary screen
	//----------------------------
	
	.org 0x0000C612
		.fill 48
	.org 0x0000C612
		.headersize 0x00004612-0x0000C612
		ld hl, DiaryHeading
		ld de, 0x0014
		call WriteVWFToVram
		ld hl, DiaryWhich
		ld de, 0x0e2F
		call WriteVWFToVram
		ld hl, DiaryWrite
		ld de, 0x2a4A
		call WriteVWFToVram
		ld hl, DiaryBack
		ld de, 0x464E
		call WriteVWFToVram
		call 0x5f04
		ld hl, NameLocation
		ld de, 0x080d
		call WriteVWFToVram

	.headersize 0x0
	.org 0x0000CC76
		.headersize 0x00004C76-0x0000CC76
		ld hl, DiaryBlank
		ld de, 0x2a4c
		call WriteVWFToVram

	.headersize 0x0
	.org 0x0000C6C9
		.headersize -0x8000
		ld hl, DiaryWriteWhich
		ld de, 0x0E29
		call WriteVWFToVram

	.headersize 0x0
	.org 0x0000C959
		.headersize -0x8000
		ld hl, DiaryNameBlank
		ld de, 0x2A47
		call WriteVWFToVram

	.headersize 0x0
	.org 0x0000C787
		.headersize -0x8000
			ld hl, DiaryContinue
			ld de, 0x0E37
			call WriteVWFToVram
			ld hl, DiaryYesNo
			ld de, 0x2a47
			call WriteVWFToVram
			ld hl, DiaryBlank
			ld de, 0x464c
			call WriteVWFToVram

	.headersize 0x0
	.org 0x0000C71C
		.headersize -0x8000
			ld hl, DiaryWhich
			ld de, 0x0e2F
			call WriteVWFToVram
			ld hl, DiaryWrite
			ld de, 0x2a4A
			call WriteVWFToVram
			ld hl, DiaryBack
			ld de, 0x464E
			call WriteVWFToVram

	.headersize 0x0
	.org 0x0000C69E
		.headersize -0x8000
			ld hl, DiaryChoose
			ld de, 0x0e34
			call WriteVWFToVram

	.headersize 0x0
	.org 0x0000C84A
		.headersize -0x8000
			ld hl, DiaryWhich
			ld de, 0x0e2F
			call WriteVWFToVram
			ld hl, DiaryWrite
			ld de, 0x2a4A
			call WriteVWFToVram
			ld hl, DiaryBack
			ld de, 0x464E
			call WriteVWFToVram

	.headersize 0x0
	.org 0x0000C8ED
		.headersize -0x8000
		ld hl, DiaryHeading
		ld de, 0x0014
		call WriteVWFToVram
		call 0x5f04
		ld hl, NameLocation
		ld de, 0x080d
		call WriteVWFToVram
		ld hl, DiaryChoose
		ld de, 0x0e34
		call WriteVWFToVram
	
	// Load/write day/page label print
	.headersize 0x0
	.org 0x0000C970
		ld d, 0x33
	.org 0x0000C98D
		ld d, 0x41

	// Diary Entry
	.headersize 0x0
	.org 0x0000CD35
		.headersize -0x8000
		ld hl, 0xcac2
		ld de, 0x00ff
		jp WriteVWFToVram

	// Continue screen
	.headersize 0x0
	.org 0x0000C3EC
		.headersize -0x8000
		ld hl, DiaryDiary
		ld de, 0x0020
		call WriteVWFToVram
		ld hl, DiaryLoadWhich
		ld de, 0x0E34
		call WriteVWFToVram
		ld hl, DiaryErase
		ld de, 0x464E
		call WriteVWFToVram
	
	// Continue: Erase
	.headersize 0x0
	.org 0x0000C469
		.headersize -0x8000
		ld hl, DiaryEraseWhich
		ld de, 0x0e30
		call WriteVWFToVram
		ld hl, DiaryBack
		ld de, 0x464E
		call WriteVWFToVram
		
	// Continue
	.headersize 0x0
	.org 0x0000C5D7
		.headersize -0x8000
		ld hl, DiaryLoadWhich
		ld de, 0x0e30
		call WriteVWFToVram
		ld hl, DiaryErase
		ld de, 0x464E
		call WriteVWFToVram
		
	
	// Page number
	.headersize 0x0
	.org 0x0000CC8D
		ld d, 0x2C-1 // Line #1: VRAM start
	.org 0x0000CC9D
		ld d, 0x3A-1 // Line #2: VRAM start
	.org 0x0000CCAC
		ld d, 0x48-1 // Line #3: VRAM start
		
	.org 0x00001898
		ld c, 0x0a
		
	
	// Diary Screen (Name Print) (Blank underscore)
	.headersize 0x0
	.org 0x0000C981
		.headersize -0x8000
		call DiaryPrintNameNoUnderscore
	.headersize 0x0
	.org 0x0000C99E
		.headersize -0x8000
		call DiaryPrintNameNoUnderscore
		
	//----------------------------
	// Diary screen: Rearrange page text
	//----------------------------
	// Original: 	##日め
	// New:			Pg##
	
	.headersize 0x0
	.org 0x0000CCAE
		.fill 61
	.org 0x0000CCAE
		call PrintPageNumber

	//----------------------------
	// Diary Screen (Name Print)
	//----------------------------
		
	.headersize 0x0
	.org 0x0000C975
		ld de, ExpandedName1SRAM
		
	.headersize 0x0
	.org 0x0000C992
		ld de, ExpandedName2SRAM

	//----------------------------
	// Game: Change print #2
	//----------------------------
	.headersize 0x0
	.org 0x0000DF04
		.fill 0x13
	.org 0x0000DF04
		.headersize 0x00005F04-0x0000DF04
		ld de, ExpandedNameRAM
		call DiaryNamePrint
		
	.headersize 0x0
	.org 0x0000DF21
		add a, 0x00

	//----------------------------
	// Game: Name length
	//----------------------------
	.headersize 0x0
	.org 0x0000DEAB
		ld b, ExpandedNameSize*2
		
	//----------------------------
	// Diary Write: Name #1 length
	//----------------------------
	.org 0x0000C97E
		ld de, 0x2B30 // 0x2B2E
		
	//----------------------------
	// Diary Write: Name #1 length
	//----------------------------
	.org 0x0000C99B
		ld de, 0x393E // 0x393C
		
	//----------------------------
	// Name screen: Parse trailing whitespace
	//----------------------------
		
	.org 0x0000B595
		cp UnderscoreChar
		ret nz
		ld a, NullChar
		ret
		
		
	//----------------------------
	// Dialogue VWF: disable VRAM tile write
	//----------------------------

	.org 0x0000D717
		.headersize 0x00005710-0x0000D717
		call PrintVramTile
		//call _LABEL_D97E_ CD 7E 59
		//.fill 3

	//----------------------------
	// Dialogue VWF: disable VRAM tile write
	//----------------------------
		
	.headersize 0x0
	.org 0x0000DA22
		//ret
		
	//----------------------------
	// Dialogue VWF: Hijack some code
	//----------------------------
	.org 0x0000D9F9
		call WriteDialogue
		ret

	//----------------------------
	// Dialogue VWF: remove (han)dakuten writing
	//----------------------------
	.headersize 0x0
	.org 0x0000D751
		.fill 13
	.org 0x0000D751
		ld hl, TextBuffer
		ld a, b
		add a, l
		ld l, a
		ld a, 0x00
		adc a, h
		ld h, a
	// Extend text buffer limit
	.org 0x0000D785
		ld a, 0xFF
		
	//----------------------------
	// Dialogue: remove (han)dakuten writing (Name printing)
	//----------------------------
	.org 0x0000D84D
		.fill 1
	.org 0x0000DF23
		.fill 3
		
	//----------------------------
	// Dialogue: repurpose control code F3 for (PAGE) control code
	//----------------------------
	.org 0x0000D7FD
		.fill 11
	.org 0x0000D7FD
		// Set control code size to 1 (zero arguments)
		ld c,0x1
        jp 0x58DA
		
	//----------------------------
	// Dialogue: remove (han)dakuten printing
	//----------------------------
	.headersize 0x0
	.org 0x0000D905
		LoadVramTileIds:
			ld hl, 0xc4ee
			ld b, 0x40
			ld a, 0xff
			call 0x0ebe
			xor a
			ld (0xc52e), a
			ld b, 0x00
		BranchF:
			ld c, 0x00
		BranchE:
			ld hl, 0xcac2
			ld a, b
			nop
			add a, l
			ld l, a
			ld a, 0x00
			adc a, h
			ld h, a
			ld a, (hl)
			cp 0xfb
			jr nc, NotACharacter
			nop
			ld e, (hl)
			ld hl, 0xc4ee
			ld a, c
			call 0x102d
			ld a, (hl+)
			cp d
			jr nz, IsUnused
			ld a, (hl)
			cp e
			jr z, IsUsed
		IsUnused:
			inc c
			ld a, (0xc52e)
			cp c
			jr nc, BranchE
			dec c
			ld hl, 0xc4ee
			ld a, c
			call 0x102d
			ld a, d
			ld (hl+), a
			ld (hl), e
			ld hl, 0xc52e
			inc (hl)
		IsUsed:
			ld hl, 0xcb50
			ld a, b
			add a, l
			ld l, a
			ld a, 0x00
			adc a, h
			ld h, a
			ld (hl), c
		BranchJ:
			inc b
			ld a, 0x2d
			cp b
			jr nc, BranchF
			ret
		NotACharacter:

	//----------------------------
	// Dialogue: remove tilemap write
	//----------------------------
	.org 0x0000D6D5
		call TilemapWrite
	
	//----------------------------
	// Dialogue: extended line limit
	//----------------------------
	.org 0x0000D781
		ld a, TextBufferLineSize+TextBufferLineSize-1

	//----------------------------
	// Dialogue: extended line limit: change linebreak control code padding
	//----------------------------
	//.org 0x0000D8DA
	//	ld b, TextBufferLineSize+TextBufferLineSize-1
	.org 0x0000D95A
		ld a, TextBufferLineSize+TextBufferLineSize-1
		
	//----------------------------
	// Dialogue buffers: Fix buffer alignments after linebreaks 
	//----------------------------
	.headersize 0
	.org 0x0000D8D4
		.fill 19
	.org 0x0000D8D4
		.headersize 0x000058D4-0x0000D8D4
		cp TextBufferLineSize
		jr c, label_aa
		jr z, label_bb
	ControlCodeLineA:
		ld b, TextBufferLineSize+TextBufferLineSize-1
		jp 0x5761
	label_aa:
		and a
		jr z, label_bb
		ld b, TextBufferLineSize
		jp 0x577a
	label_bb:
		jp DialogueAdjust3
	
	.headersize 0
	.org 0x0000D7EC
		.fill 1
	.org 0x0000D7EF
		.headersize 0x000058EF-0x0000D8EF
		jp DialogueAdjust2
		
	
	//----------------------------
	// Dialogue: Redirect text buffer
	//----------------------------
	// Redirect text buffer so it's not overwritten
	.headersize 0
	.org 0x0000D94E	// Tilemap write
		ld hl, NewTextBuffer
	.org 0x0000DA33	// Small text tilemap read
		ld hl, NewTextBuffer
	.org 0x0000DAA5
		ld hl, NewTextBuffer
	.org 0x0000D96F
		ld hl, NewTextBuffer
		
	//----------------------------
	// Dialogue: Adjust indent character
	//----------------------------
	.org 0x0000DF36
	.loadtable ".\asm\tbl\CHR - Short - New.tbl"
		.strn "###",0xFF
		
	//----------------------------
	// Debt Count Fix
	//----------------------------
	// Don't blank entire routine because the last part is used by the name printing routine.
	.headersize 0x0
	.org 0x0000DED5
		.fill 44
	.org 0x0000DED5
		.headersize 0x00005EEF-0x0000DEEF
		jp PrintDebtCounter
		
	//----------------------------
	// Shop quantity select
	//----------------------------
	
	ItemQuantity			equ 0xC475
	HexToDecimal			equ 0x1897

	.headersize 0x0
	.org 0x0000DCCF
		.fill 24
	.org 0x0000DCCF
		ld a, 0x7E
		ld (0xc201), a
		ld a, 0x7F
		ld (0xc202), a
		
	//----------------------------
	// Shop quantity select
	//----------------------------
	.headersize 0x0
	.org 0x0000D8B7
		.fill 4
	.org 0x0000D8B7
		.headersize 0x000058B7-0x0000D8B7
		jp PrintQuantityStart
		
	//----------------------------
	// Shop quantity select: Disable number printing
	//----------------------------
	.headersize 0x0
	.org 0x0000D71D
		.fill 8
	//----------------------------
	// Shop quantity select: Increase
	//----------------------------
	.headersize 0x0
	.org 0x0000DCBB
		.headersize 0x00005CBB-0x0000DCBB
		jp nz, IncreaseQuantity
		
	//----------------------------
	// Shop quantity select: Increase
	//----------------------------
	.headersize 0x0
	.org 0x0000DCC2
		.headersize 0x00005CC2-0x0000DCC2
		jp nz, DecreaseQuantity
		
	//----------------------------
	// Shop quantity select: Increase
	//----------------------------
	.headersize 0x0
		.org 0x0000CD3B
		.headersize 0x00004D3B-0x0000CD3B
		jp PrintDiaryEntry
		
	//----------------------------
	// Shop quantity: tilemap location
	//----------------------------
	.headersize 0x0
		.org 0x0000DCED
		  ld de, 0x2B

	//----------------------------
	// Dialogue box tilemap
	// (to account for: Move HUD graphics to expand dialogue tile space)
	//----------------------------
	.headersize 0x0
		.org 0x0000E01A
		.incbin ".\asm\gfx\dialogue box tilemap.bin"

		.org 0x0000DBF0
		  ld a, 0x5B
		.org 0x0000DBFA
			add a, 0x54
			
	//----------------------------
	// Dialogue item icon adjust print location
	//----------------------------
		.org 0x0000DE49
			ld de, 0x0021

	//----------------------------
	// Yes / No text: pointer
	//----------------------------
	.headersize 0x0
		.org 0x0000DF31
			.headersize 0x00004D31-0x0000CD31
			.loadtable ".\asm\tbl\CHR - Short - New.tbl"
			db YesNoText&0xFF,YesNoText>>8&0xFF

	//----------------------------
	// News bulletin text: pointer
	//----------------------------
	.headersize 0x0
		.org 0x0000DF33
			.headersize 0x00004D3B-0x0000CD3B
			.loadtable ".\asm\tbl\CHR - Short - New.tbl"
			db NewsBulletinText&0xFF,NewsBulletinText>>8&0xFF

	//----------------------------
	// Big text: small text id => to big text id
	//----------------------------
	.headersize 0x0
		.org 0x0000D997
			.fill 6
		.org 0x0000D997
			call SmallTextIdToBigTextId
			
	//----------------------------
	// Speed table relocate
	//----------------------------	
		.org 0x0000D6B0
			ld hl, TextSpeedBuffer
		.org 0x0000D76C
			ld hl, TextSpeedBuffer
		.org 0x0000DB48
			ld hl, TextSfxBuffer
		.org 0x0000D87E
			ld hl, TextSfxBuffer
			
		.org 0x0000DB23
			ld hl, TextMusicBuffer
			
	//----------------------------
	// Buffer tables clear logic (Relocate tables)
	//----------------------------
		.org 0x0000D692
			ld hl, TextBuffer
			ld b, 0x00
			ld a, 0xff
			call 0x0ebe
			
			ld hl, TextMusicBuffer
			ld b, TextBufferLineSize+TextBufferLineSize
			ld a, 0xfe
			call 0x0ebe
			
			ld hl, TextSfxBuffer
			ld b, TextBufferLineSize+TextBufferLineSize
			ld a, 0xfe
			call 0x0ebe
			
			ld hl, TextSpeedBuffer
			ld b, TextBufferLineSize+TextBufferLineSize
			xor a
			call 0x0ebe

////////////////////////////////////
// Bank 13
////////////////////////////////////
	//----------------------------
	// Move HUD graphics to expand dialogue tile space
	//----------------------------	
	
	.headersize 0x0
	.org 0x0004c520
		.incbin ".\roms\Kaeru no Tame ni Kane wa Naru (NEW).gb",0x0004c540,0x000000A0
		.fill 0x20

	//----------------------------
	// Title: CHR
	//----------------------------
	.headersize 0x0
	.org 0x4d770
		.incbin ".\asm\gfx\title.chr"

	//----------------------------
	// Title screen tilemap: remove part of title screen tilemap 
	// (because occupied by New Game / continue text)
	//----------------------------
	.org 0x0004F4ED
		.fill 11,0xBF
	
		
	//----------------------------
	// Font: CHR
	//----------------------------
	.org 0x50000
		.incbin ".\asm\gfx\font 1.chr"
	.org 0x0051800
		.incbin ".\asm\gfx\font 2.chr"
		
////////////////////////////////////
// Bank 2C
////////////////////////////////////

.headersize 0x0
.org 0x000B0000
	.headersize 0x4000-0x000B0000
	//----------------------------
	// Font Metadata
	//----------------------------

	VWFFont:
		.incbin ".\asm\gfx\vwf font.chr"

	VWFWidths:

		db 0x6,0x6,0x6,0x6,0x5,0x5,0x6,0x6,0x4,0x6,0x6,0x5,0x8,0x7,0x6,0x6
		db 0x7,0x6,0x6,0x6,0x6,0x6,0x8,0x6,0x6,0x6,0x5,0x5,0x5,0x5,0x5,0x4
		db 0x5,0x5,0x2,0x3,0x5,0x2,0x8,0x5,0x5,0x5,0x5,0x5,0x5,0x4,0x6,0x6
		db 0x6,0x6,0x5,0x5,0x6,0x6,0x6,0x6,0x6,0x6,0x6,0x6,0x6,0x6,0x4,0x7
		db 0x7,0x3,0x8,0x6,0x3,0x3,0x3,0x6,0x8,0x3,0x5,0x5,0x8,0x8,0x9,0x9
		db 0x8,0x6,0x5,0x4,0x7,0x6,0x8,0x8
	
	.macro IRQOrLocal, FuncCall, flag
		ld a,(DoIRQWrite)
		or a
		jp nz,NotLocal
			call FuncCall
			jp Out
		NotLocal:
			ld a,flag
			ld (DoIRQWriteType),a
		Out:
		IRQCheckLoop:
			ld a,(DoIRQWriteType)
			or a
			jp nz,IRQCheckLoop
	.endmacro
	
	.macro TileMapWrite, FuncCall
		ld a,(DoTilemapWrite)
		or a
		jp z,DoNotWrite
			call FuncCall
		DoNotWrite:
	.endmacro
	
	//----------------------------
	// Check PPU Usage
	//----------------------------
	.macro CheckPpuUsage
		push hl
		ld hl, 0xFF41		; STAT Register
		Wait:
		bit 0x1,(hl)	; Wait until Mode is 0 or 1
		jr nz, Wait
		pop hl
	.endmacro
	
	.macro MoveNextVramTile
		ld a,(VramTileStart+0)
		ld l,a
		ld a,(VramTileStart+1)
		ld h,a
			
		ld bc,0x10
		add hl,bc
		ld a,l
		ld (VramTileStart),a
		ld a,h
		ld (VramTileStart+1),a
	.endmacro
	
	.macro BlankBuffer
		ld de,Tile1Buffer
		ld hl,Tile2Buffer
		ld b,0x8
		
		ld a,0x0
			
		BlankTileBuffer:
			ld (de),a
			ld (hl+),a
			inc de
			dec b
		jp nz,BlankTileBuffer
	.endmacro
	
	//----------------------------
	// General
	//----------------------------

		PrintVWFChar:
			ld (CharToWrite), a
			
			cp NextTileCharId
			jp z,IsNextTileChar
			
			cp NextTileCharIdNoWrite
			jp z,IsNextTileCharNoWrite
			
			push af
			and NextTileUntilCharId
			cp NextTileUntilCharId
			jp z,IsNextTileUntilChar
			pop af
			
				call PrintCharacter
				ret
			
			IsNextTileChar:
				IRQOrLocal WriteCharToVRAM, VBlankVWFWriteFlag

			IsNextTileCharNoWrite:
				BlankBuffer
			
				ld a,0x0
				ld (Width), a
				MoveNextVramTile
				
				ld a,(VramTileMapStart)
				inc a
				ld (VramTileMapStart),a
				
				ld a,(CurrentTileId)
				inc a
				ld (CurrentTileId),a
				
				ret
			// Covers VRAM tile range 90 00 through 9F F0
			// 1 xxx yyyy => 1001 0xxx yyyy 0000 
			IsNextTileUntilChar:
				pop af
				ld   b,a

				// yyyy0000
				and  0x0F
				rlc a
				rlc a
				rlc a
				rlc a
				ld c, a
				
				// 10010xxx
				ld a, b
				and 0x70
				sra a
				sra a
				sra a
				sra a
				or   0x90 // make 10010xxx
				
				ld   d,a
				ld   e,c
				
				push de
				
				IsNextTileUntilChar_loop:
					ld hl, (VramTileStart)
					ld b, (hl)
					inc hl
					ld c, (hl)
				
					pop de
					push de
					
					ld a, d
					cp c
					jp nz, IsNextTileUntilChar_loop_body

					ld a, e
					cp b
					jp z, IsNextTileUntilChar_loop_done    ; DE = BC

				IsNextTileUntilChar_loop_body:
					call IsNextTileChar
					jp IsNextTileUntilChar_loop

				IsNextTileUntilChar_loop_done:
				pop de
				
				ret
			

		PrintCharacter:
			push af
			push bc
			push de
			push hl
			
			// Set up font gfx indexing
			ld a,(CharToWrite)
			ld l,a
			ld a,(CharToWrite+1)
			ld h,a
			add hl,hl
			add hl,hl
			add hl,hl
			ld de,VWFFont
			add hl,de
			
			ld a,l
			ld (GFXIndexer),a
			ld a,h
			ld (GFXIndexer+1),a
			
			// Load (GFXIndexer) into hl
			ld a,(GFXIndexer)
			ld l,a
			ld a,(GFXIndexer+1)
			ld h,a
			
			// Get the width of the font
			ld a,(CharToWrite)
			ld l,a
			ld a,(CharToWrite+1)
			ld h,a
			
			ld de,VWFWidths
			add hl,de
			ld a,(hl)
			
			ld (FontWidth),a
			
			ld b,TileHeight
			push bc
			
			// Set up indexer
			ld hl,Tile1Buffer
			push hl
			
			PrintCharacterLoop:
				// Write the left part of the graphic
				ld a,(Width)
				ld c,a
				
				ld a,(GFXIndexer)
				ld e,a
				ld a,(GFXIndexer+1)
				ld d,a
				ld a,(de)
				ld h,a
				ld l,0x0
				
				// c has the width
				ld a,c
				cp 0x0
				jp z,ShiftRightExit
				
				ShiftRightLoop:
					srl h
					rr l
					dec a
					jp nz,ShiftRightLoop
					
				ShiftRightExit:
				push hl
				pop de
				
				pop hl
				push hl
				
				// The left part of the font
				ld a,d
				or (hl)
				ld (hl),a
				
				ld bc,0x8
				add hl,bc
				
				ld a,e
				or (hl)
				ld (hl),a
				
				// Increment tile buffer indexer & decrement tile height counter
				ld hl,GFXIndexer
				inc (hl)
				ld a,(hl)
				cp 0x00
				jp nz,IsNotOverflow
					ld hl,GFXIndexer+1
					inc (hl)
				
				IsNotOverflow:
				pop hl
				inc hl
				
				pop bc
				dec b
				push bc
				push hl
				jp nz,PrintCharacterLoop
				
			pop bc
			pop bc
			
			ld a,(FontWidth)
			ld l,a
			ld a,(FontWidth+1)
			ld h,a
			
			ld a,(Width)
			ld c,a
			ld a,(Width+1)
			ld b,a
			
			add hl,bc
			push hl
			pop bc

			ld hl,Width
			ld (hl),c
			inc hl
			ld (hl),b
			
			IRQOrLocal WriteCharToVRAM, VBlankVWFWriteFlag
			
			pop hl
			pop de
			pop bc
			pop af
		
		ret
				
////////////////////////////////////
// Bank 00 (Free space)
////////////////////////////////////

	//----------------------------
	// Print dialogue (Macro)
	//----------------------------
	// Print all characters of line or until we see a FF, which indicates the line is over
	// AudioCounter: The game has two audio trigger tables $C482 (SFX) and $C4A6 (Music).
	// This value indicates the start of the indexer for the triggers

	.macro PlaySfxMacro
		ldh a, (CurrentBank)
		push af
		ld a, 0x3
		call BankSwitch
		
		ld b, c
		// Write Music and SFX cues and trigger voice SFX
		call PlaySFX
			
		pop af
		
		call BankSwitch
		
		pop af
		push af
		
		cp SpaceChar2
		jp nz,isNotSpaceChar
			// Handle printing a space. Don't play a voice SFX
			//ldh a, (CurrentBank)
			//push af
			//ld a, 0x3
			//call BankSwitch
		
			//call 0x5b0f
			xor a
			ld (0xC3AB), a
			
			//pop af
			//call BankSwitch
		isNotSpaceChar:
	.endmacro

	.macro PrintDialogueLine, AudioCounter
		ld c,AudioCounter
		ld b,TextBufferLineSize
		WriteTextLoop:
			ld a,(hl+)
			cp DialogueDelimeter
			jr z, WriteTextLoopOut
			
			push hl
			push bc
			push af
			
			// Character speed check
			ld hl, TextSpeedBuffer
			ld a, c
			add a, l
			ld l, a
			ld a, 0x00
			adc a, h
			ld h, a
			ld a, (hl)
			and a
			push bc
			call nz, 0x02d8
			pop bc
			
			// Wavey IRQ Check (Used when hallucinating after eating the joy fruit)
			ld a, (0xC476)
			and a
			call nz, 0x206A
			
			

			PlaySfxMacro
			
			pop af
			call PrintVWFChar
			pop bc
			pop hl
			
			inc c
			dec b
			
			jr nz, WriteTextLoop
		WriteTextLoopOut:
		
		push af
		
		// Acccount for "off by one" by running a macro after the loop
		// The "(Pause){00}" control code has an in-engine bug where it will write a SFX if it's at the end of a line, so we want to avoid that
		PlaySfxMacro
		
		pop af
	.endmacro

	//----------------------------
	// Print dialogue
	//----------------------------
	.headersize 0x0
	.org 0x00003C30
		.headersize 0x3C30-0x00003C30
		WriteDialogue:
		
		// Setup
		push af
		push bc
		push de
		push hl
		
		ld a,0x1
		ld (DoIRQWrite),a
		ld (DoTilemapWrite),a
		
		ldh a, (CurrentBank)
		push af
		ld a, 0x2C
		call BankSwitch

		ld hl, VramTileStart
		ld de,DialogueTileStart
		ld (hl), e
		inc hl
		ld (hl), d
		
		// (VramTileMapStart) = (TextboxPosition) + DialogueTextOffset
		ld hl,TextboxPosition
		ld c,(hl)
		inc hl
		ld b,(hl)
		ld l,c
		ld h,b
		ld de, DialogueTextOffset
		add hl,de
		ld de,VramTileMapStart
		ld a,l
		ld (de), a
		inc de
		ld a,h
		ld (de), a
		
		push hl
		
		// Blank out width
		ld a,0x00
		ld (Width),a
		
		ld a,DialogueStartTileId
		ld (CurrentTileId), a
		
		// Print first line
		ld hl,TextBuffer
		PrintDialogueLine 0x00
		
		// Print line 2
		MoveNextVramTile
		ld a,0x00
		ld (Width),a
		
		ld a,(CurrentTileId)
		inc a
		ld (CurrentTileId),a
		
		BlankBuffer
		
		pop hl
		ld de, 0x40
		add hl, de
		
		// Handle writing outside the PPU window by wrapping to the start
		ld a, h
		and 0xfb
		ld h, a
		
		ld de,VramTileMapStart
		ld a,l
		ld (de), a
		inc de
		ld a,h
		ld (de), a
		
		ld hl,TextBuffer+TextBufferLineSize
		PrintDialogueLine TextBufferLineSize
		
		BlankBuffer
		
		pop af
		call BankSwitch
		
		ld a,0x0
		ld (DoIRQWrite),a
		ld (DoTilemapWrite),a
		
		pop hl
		pop de
		pop bc
		pop af
		
		ret
	VwfIrqHandling:
		CALL 0x426

		ld a,(DoIRQWrite)
		or a
		jp z,Local
		
		ld a,(DoIRQWriteType)
		or a
		jp z,VwfIrqHandlingOut
		
		cp VBlankVWFWriteFlag
		jp z,VRAMInteractionWriteChar
		
		VwfIrqHandlingOut:
			ld a,0x00
			ld (DoIRQWriteType), a
		Local:
			ret
		VRAMInteractionWriteChar:
			call WriteCharToVRAM
			jp VwfIrqHandlingOut
			
		WriteTile:
		ld a,(VramTileMapStart+0)
		ld l,a
		ld a,(VramTileMapStart+1)
		ld h,a
		
		ld a,(CurrentTileId+0)
		
		//di			   
		CheckPpuUsage
		ld (hl),a
		
		//ei
						
		ret

	WriteChar:
		ld hl,Tile1Buffer
		
		ld a,(VramTileStart)
		ld e,a
		ld a,(VramTileStart+1)
		ld d,a
		
		ld b,0x8
		// Write GFX to VRAM
		WriteCharToVRAMLoop:
			//https://gbdev.io/pandocs/Accessing_VRAM_and_OAM.html
			
			//di	  
			CheckPpuUsage
		
			ld a,(hl+)
			ld (de), a
			inc de
			ld (de), a
			
			//ei
			 
			inc de
			
			dec b
			jp nz,WriteCharToVRAMLoop
		ret
		
	// Convert 1BPP to 2BPP
	WriteCharToVRAM:
		call WriteChar
		
		// Move tiledata in buffers if we've exceeded a width of 8
		ld a,(Width)
		cp 0x9
		jp c,WriteSecondTileExit
		
		WriteSecondTile:
			// Move to the next tile
			MoveNextVramTile
		
			call MoveToNextTileBuffer
			call WriteChar
			
			ld a,(Width)
			sub 0x08
			ld (Width),a
			
			TileMapWrite WriteTile

			ld a,(CurrentTileId)
			inc a
			ld (CurrentTileId),a
			
			ld a,(VramTileMapStart+0)
			ld e,a
			ld a,(VramTileMapStart+1)
			ld d,a
			
			inc de
			ld a,e
			ld (VramTileMapStart+0),a
			ld a,d
			ld (VramTileMapStart+1),a
			
		WriteSecondTileExit:
		TileMapWrite WriteTile
		
		ret
		
	MoveToNextTileBuffer:
		// Switch Tile2Buffer with Tile1Buffer if width is 8 or more.
		// Also blank Tile2Buffer in the process
		ld de,Tile1Buffer
		ld hl,Tile2Buffer
		ld b,0x8
			
		MoveTilemapLoop:
			ld a,(hl)
			ld (de),a
			ld (hl),0x0
			
			inc de
			inc hl
			
			dec b
		jp nz,MoveTilemapLoop

		ret

	// LD HL, $6304 // Read location
	// LD DE, $0E29	// (Start) : (End)
	// CALL $25F8
	
	WriteVWFToVram:
		// Setup
	
		ld a,0x0
		ld (DoIRQWrite),a
		ld (DoTilemapWrite),a
		
		WriteVWFToVramNoIrqState:
		
		// Read location
		push hl
		
		// Set up tile write location
		ld a, d
		ld hl, 0x9000
		call 0x0ffc
		
		ld a,l
		ld (VramTileStart),a
		ld a,h
		ld (VramTileStart+1),a

		// Blank out width
		ld a,0x00
		ld (Width),a
		
		//ld a,DialogueStartTileId
		//ld (CurrentTileId), a
		
		// Get length as interator
		ld a,e
		inc a
		sub d
		ld b,a

		pop hl
		WriteTextLoop:
			ld a,(hl+)
			cp DialogueDelimeter
			jr nz, NotDelimeter
				// ld a,NextTileCharId
				jp WriteTextLoopOut
			NotDelimeter:
			push bc
			push hl
			
			// Store character in c register temporarily
			ld c,a
			
			ldh a, (CurrentBank)
			push af
			ld a, 0x2C
			call BankSwitch
			
			ld a,c
			call PrintVWFChar
			
			pop af
			call BankSwitch

			pop hl
			pop bc
			dec b
			jr nz, WriteTextLoop
		WriteTextLoopOut:
		
		BlankBuffer
		
		ld a,0x0
		ld (DoIRQWrite),a
		
		ret

	PrintQuantity:
		push bc
		push de
		push hl
		
		ld a, (ItemQuantity)
		call HexToDecimal
		push af
		and 0xf0
		swap a
		add a,NumberDiff
		ld (TextBuffer+0x40),a
		
		pop af
		and 0x0F
		add a,NumberDiff
		ld (TextBuffer+0x40+1),a
		
		ld a,0x1
		ld (DoIRQWrite),a
		
		// Blank out width
		ld a,0x00
		ld (Width),a
		
		BlankBuffer
		
		ld hl, VramTileStart
		ld de,0x97E0
		ld (hl), e
		inc hl
		ld (hl), d
		
		ldh a, (CurrentBank)
		push af
		ld a, 0x2C
		call BankSwitch
		
		ld hl,TextBuffer+0x40
		ld b,0x2
		WriteTextLoop2:
			ld a,(hl+)
			push hl
			push bc
			call PrintVWFChar
			pop bc
			pop hl
			dec b
			jr nz, WriteTextLoop2
			
		
		BlankBuffer
		// Blank out width
		ld a,0x00
		ld (Width),a
		
		pop af
		call BankSwitch

		ld a,0x0
		ld (DoIRQWrite),a
		
		pop hl
		pop de
		pop bc
		ret
	PrintQuantityStart:
		call PrintQuantity
		jp 0x5761

////////////////////////////////////
// Bank 02 (Free space)
////////////////////////////////////

	//----------------------------
	// Name Screen: Backspace erase
	//----------------------------

	.headersize 0x0
	.org 0x0000BA00
		.headersize 0x00007A00-0x0000BA00
		NameBackspace:
			
			// Load position
			ld hl, NameSlotNumber
			ld e, (hl)
			ld d,0x0
			
			ld hl,ExpandedNameRAM
			add hl, de
			
			ld (hl), UnderscoreChar
			
			// Update VRAM with new name
			call 0x75D6
			
			ld hl, NameSlotNumber
			
			jp NameBackspaceOut
	
	//----------------------------
	// Name Screen: Transfer default save data to RAM
	//----------------------------
		NameRamTransfer:
			call 0xE82
			
			ld b,ExpandedNameSize+0x1
			ld hl, ExpandedNameRAM
			
			NameRamTransferLoop:
				ld (hl), UnderscoreChar
				
				inc hl
				dec b
				jr nz, NameRamTransferLoop
			ret
			
	//----------------------------
	// Name Screen: Whitespace skip
	//----------------------------
	 WhitespaceSkip:
		ld a, (hl)
		cp NameScreenSpaceChar
		jr z, WhitespaceSkipQuickExit
		
		ld b, (hl)
		ldh a, (0x8D)
		jp WhitespaceSkipOut
		
		WhitespaceSkipQuickExit:
		jp 0x75D6
		
	//----------------------------
	// Title Intro text
	//----------------------------
	
	IntroTileMapStartTable:
		// Top
		db 0x98,0xC2
		db 0x99,0x02
		db 0x99,0x42
	
		// Bottom
		db 0x9A,0xC2
		db 0x9B,0x02
		db 0x9B,0x42
		
	IntroTileStartTableTop:
		db 0x20,0x3C
		db 0x30,0x4C
		db 0x40,0x5C
	IntroTileStartTableBottom:
		db 0x50,0x6C
		db 0x60,0x7C
		db 0x70,0x8C
		
	IntroTextPointerTable:
		db IntroText1_1&0xFF,IntroText1_1>>8&0xFF
		db IntroText1_2&0xFF,IntroText1_2>>8&0xFF
		db IntroText1_3&0xFF,IntroText1_3>>8&0xFF
		db 0xFF,0xFF
		
		db IntroText2_1&0xFF,IntroText2_1>>8&0xFF
		db IntroText2_2&0xFF,IntroText2_2>>8&0xFF
		db IntroText2_3&0xFF,IntroText2_3>>8&0xFF
		db 0xFF,0xFF
		
		db IntroText3_1&0xFF,IntroText3_1>>8&0xFF
		db IntroText3_2&0xFF,IntroText3_2>>8&0xFF
		db IntroText3_3&0xFF,IntroText3_3>>8&0xFF
		db 0xFF,0xFF
		
		db IntroText4_1&0xFF,IntroText4_1>>8&0xFF
		db IntroText4_2&0xFF,IntroText4_2>>8&0xFF
		db IntroText4_3&0xFF,IntroText4_3>>8&0xFF
		db 0xFF,0xFF
		
		db IntroText5_1&0xFF,IntroText5_1>>8&0xFF
		db IntroText5_2&0xFF,IntroText5_2>>8&0xFF
		db IntroText5_3&0xFF,IntroText5_3>>8&0xFF
		db 0xFF,0xFF
		
	IntroText1_1:
		.strn "Once upon a time in two lands#"
	IntroText1_2:
		.strn "at peace, there were      ###"
	IntroText1_3:
		.strn "two princes.        #########"
		
	IntroText2_1:
		.strn "One was the cunning prince###"
	IntroText2_2:
		.strn "of the Custard Kingdom.###"
	IntroText2_3:
		.strn "                    #########"
		
	IntroText3_1:
		.strn "The other was the hasty######"
	IntroText3_2:
		.strn "prince of the Sablé Kingdom.#"
	IntroText3_3:
		.strn "                    #########"
		
	IntroText4_1:
		.strn "Ever since they were young,#"
	IntroText4_2:
		.strn "no matter what, they were##"
	IntroText4_3:
		.strn "rivals in everything.    ####"
				
	IntroText5_1:
		.strn "This is the adventurous###"
	IntroText5_2:
		.strn "tale of these two princes.##"
	IntroText5_3:
		.strn "                    #########"

	TitleText:
	    .loadtable ".\asm\tbl\CHR - Short - New.tbl"
		.strn "New Game#Continue"
	
	IntroBlank:
		.strn "################"
		.strn "################"
		.strn "################"

	IntroTileMapIdStart				equ 0x20
	TotalVramTileMapStartEntries	equ 0x06
	
	TitleIntroWriteText_Startup:
		ld hl, TitleText
		ld de, 0x0313
		call WriteVWFToVram
		
		ld hl, IntroText1_1
		ld de, 0x5070
		call WriteVWFToVram
		
		ld hl, IntroText1_2
		ld de, 0x6080
		call WriteVWFToVram
		
		ld hl, IntroText1_3
		ld de, 0x708A
		call WriteVWFToVram
		
		ld a, IntroTileMapIdStart
		ld b, TotalVramTileMapStartEntries
		ld hl, IntroTileMapStartTable
		
		TitleIntroWriteText_Startup_loop:
			push af
			ld a, (hl+)
			ld d, a
			ld a, (hl+)
			ld e, a
			
			ld c, 0x10
			pop af
			
			TitleIntroWriteText_Startup_write:
				CheckPpuUsage
				ld (de), a
				inc de
				inc a
				dec c
				jr nz, TitleIntroWriteText_Startup_write
				
			dec b
			jr nz, TitleIntroWriteText_Startup_loop

		ret

	TitleIntroWriteText_Startup2:
		// Original code
		call 0x05b3
		
		// New code
		di
		
		// Blank tiles of top line of intro text
		ld hl, IntroBlank
		ld de, 0x204F
		call WriteVWFToVram
 
		call TitleIntroWriteText_Startup
		ei
		
		ret
		
	NameScreenPrintLabels:
		// Old routine (prints screen tilemap)
		call 0x1CC0
		
		ld hl, LabelNameEntry
		ld de, 0x5066
		call WriteVWFToVram
		
		ld hl, LabelPrince
		ld de, 0x6068
		call WriteVWFToVram
		
		ret
		
	// あなたの なまえを かきこんで下さい
	LabelNameEntry:
			.strn "Please enter your name."
	LabelPrince:
			.strn "Prince"

////////////////////////////////////
// Bank 03 (Free space)
////////////////////////////////////
	.headersize 0x0
	.org 0x0000E560
		.headersize 0x00006560-0x0000E560
		PrintName:
		//ld hl,ExpandedNameRAM
		push bc
		PrintNameLoop:
			ldi a, (hl)
			
			// Stop printing if we encounter a null character
			cp NullChar
			jr z, PrintNameLoopOut
			
			ld (de), a
			inc de
			dec b
		jr nz, PrintNameLoop
		
		PrintNameLoopOut:
		
		pop af
		sub b
		
		pop hl
		pop bc
		push af
		push hl
		ret
		
		DiaryNamePrint:
			ld hl, 0xC406
			ld b, ExpandedNameSize+1
			GamePrintLoop:
				ld a, (de)
				
				//cp NullChar
				//jr z, DiaryNamePrintLoopOut
				
				call 0x5F17
				dec b
				jp nz,GamePrintLoop
			DiaryNamePrintLoopOut:
			ret
		
		TilemapWrite:
			ld a, (TextType)
			and a
			jp nz, isBigText
				
				ret
			isBigText:
				call 0x5905
				ret
		PrintVramTile:
			ld a, (TextType)
			and a
			jp nz, isBigText2
				ret
			isBigText2:
				call 0x597E
				ret
				
	PageName1			equ 0xC406
	PageName2			equ PageName1+0x1
	PageName3			equ PageName2+0x1
	PageName4			equ PageName3+0x1
	PageNumber1			equ PageName4+0x1
	PageNumber2			equ PageNumber1+0x1
	PageNumber3			equ PageNumber2+0x1
	PageNumber4			equ PageNumber3+0x1
	
	PrintPageNumber:
		ld e, d
		inc e
		inc e
		inc e
		inc e
		inc e
		inc e
		inc e
		ld hl, 0xc406
		
		push af
		and 0xf0
		jr z, Print1Digit
		
		Print2Digits:
			swap a
			add a,NumberDiff
			ld (PageNumber1), a	// Tens place of page #
			pop af
			and a,0x0F
			add a,NumberDiff
			ld (PageNumber2),a
			ld a, NextTileCharId
			ld (PageNumber3), a
			ld (PageNumber4), a
		
			jr PrintPageLabel
		
		Print1Digit:
			pop af
			and a,0x0F
			add a,NumberDiff
			ld (PageNumber1),a
			ld a, NextTileCharId
			ld (PageNumber2), a
			ld (PageNumber3), a
			ld (PageNumber4), a

		PrintPageLabel:	
			ld a,0x03
			ld (PageName1),a
			ld a,0x1A
			ld (PageName2),a
			ld a,0x32
			ld (PageName3),a
			ld a,SpaceChar2
			ld (PageName4),a
			
		ret
		
	IncreaseQuantity:
		call 0x105B
		call PrintQuantity
		ret z
		ret
		
	DecreaseQuantity:
		call 0x1063
		call PrintQuantity
		ret z
		ret
	PrintDiaryEntry:
		// Allow for the screen to complete scrolling when going to a new entry
		ld a,0x0
		ldh (0xAD),a
		jp WriteVWFToVram
	
	// (Special){04}
	YesNoText:
		.db 0x0D
		.strn "#Yes#######No"
	
	// (Special){05}
	NewsBulletinText:
		// Literally the only place where I use "NextTileCharIdNoWrite"
		// The auto-linebreaking is set to trigger on the border to not interfere
		// with my script inserter's auto-linebreaking
		// But the News Bulletin relies on the game's autolinebreaking.
		// This is a hack to trigger the game's auto-linebreaking without overwriting the border.
		
		// かべしんぶん　ミルフィーユ・タイムズ
		// No・＃
		.db 0x2E
		.strn "##Mille-Feuille Times Bulletin",NextTileCharIdNoWrite,NextTileCharIdNoWrite,NextTileCharIdNoWrite
		.strn "#########No. "
	SmallTextIdToBigTextId:
		ld hl, BigText
		add hl, bc
		ld a, (hl)
		ld c, a
	
		ld hl, 0x5800
		call 0x1073
		ret
	
	BigText:
		db 0x19,0xFF,0xFF,0xFF,0xFF,0xFF,0x07,0x00,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0x06
		db 0xFF,0xFF,0x05,0xFF,0xFF,0xFF,0x01,0xFF,0xFF,0x04,0x08,0xFF,0xFF,0xFF,0x0D,0x10
		db 0x1A,0x09,0x1B,0xFF,0xFF,0xFF,0x11,0xFF,0x0B,0x12,0xFF,0x17,0x0F,0x0A,0xFF,0x1C
		db 0xFF,0xFF,0x0C,0x0E,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0x15,0x14
		db 0xFF,0xFF,0x16,0x13,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF
		db 0xFF,0xFF,0xFF,0xFF
		
		// ...
		db 0x18

	PrintDebtCounter:
		// Write counter
		ld de, 0x0000

		// Number read counter
		ld bc, 0x0000

		branch_a:
		  ld hl, 0xc41c
		  add hl, bc
		  
		  // Read number
		  ld a, (hl)
		  sub 0x5c
		  push af
		  
		  ld hl, 0xc537
		  add hl, de
		  
		  ld a,e
		  cp 0x01
		  jp z,IsOne
		  cp 0x05
		  jp z,IsFive
		  jp NotCommaPlace
		IsOne:
		IsFive:
		  ld a,0x45
		  ld (hl+), a
		  inc e
		NotCommaPlace:
		  pop af
		  ld (hl), a
		  inc c
		  
		  inc e
		 
		  ld a, c
		  cp 0x07
		  jr nz, branch_a
		  
          ld a, e
		  ld (0xc536), a
		  xor a
		  ret
	DialogueAdjust:
		ld c, 0x01
		ld hl, 0xc47f
		ld a, (hl)
		add a, c
		ld (hl+), a
		ld a, 0x00
		adc a, (hl)
		ld (hl), a

		ret
	DialogueAdjust2:
		call DialogueAdjust
		call DialogueAdjust
		jp 0x577a
		
	DialogueAdjust3:
		call DialogueAdjust
		jp 0x577a
		
	DiaryPrintNameBlanking:
		.strn "######"
	DiaryPrintNameNoUnderscore:
		push hl
		push de
		
		ld hl, DiaryPrintNameBlanking
		call WriteVWFToVram
		
		pop de
		pop hl
		call WriteVWFToVram
		ret
.close
