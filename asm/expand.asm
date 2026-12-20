.gb

.open "./roms/Kaeru no Tame ni Kane wa Naru (NEW).gb",0

//////////////////
// Expand rom
//////////////////
	// https://gbdev.io/pandocs/The_Cartridge_Header.html#0148--rom-size
	// Adjust header to a rom size of 1MB
	.org 0x0148
		db 0x05
	
	.org 0xFFFFF
		db 0x00

.close