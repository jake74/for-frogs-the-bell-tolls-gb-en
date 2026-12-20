[//]: <> (This readme is in the markdown format. Please preview in a markdown parser.)

# For Frogs the Bell Tolls: English Version 1.0

## About
This is a translation patch for *Kaeru no Tame ni Kane wa Naru* for the Game Boy.

## Folders

* asm
	* Contains the asm files which are to be compiled with armips
* roms
	* Use this to store your roms
* script
	* Contains the dump script in Script.json. It contains the Japanese script and the English translation.
	* You can also store xlsx backups of the script here.
* tables
	* Contains table files
		* Files prefixed with "CHR" specify byte to character mapping.
		* Files prefixed with "Dictionary" specify dictionary mapping. A dictionary can be mapped to multiple character values.
		* Files with "Length" let you specify how wide, in pixels, characters are. This affects `spiro.exe`'s autolinebreaking logic.
* tools
	* cyproAce
		* A script editor 
	* spiro
		* Script dumper and inserter
	* xkas
		* Applies the assembly patches
	* bps.py
		* Creates and applies .bps patches (used by build-mac.sh when Flips isn't installed)

## Manual
Check out the repo [for-frogs-the-bell-tolls-gb-en-manual](https://github.com/romh-acking/for-frogs-the-bell-tolls-gb-en-manual) for manual resources. It contains two versions of the manual: one with all the Japanese text blanked out and one that is typesetted. Much thanks to Akane_Akiyama from archive.org for providing the scans of the manual. Check out the original scans here:

[https://archive.org/details/kaeru-no-tame-ni-kane-wa-naru-dmg-okj-gb-jp-manual-600-dpi](https://archive.org/details/kaeru-no-tame-ni-kane-wa-naru-dmg-okj-gb-jp-manual-600-dpi)

## Instructions
The tools are coded in C#. You'll have to mess with Wine if you want them to run in Linux. You'll also have to rewrite the bat files, which aren't complicated at all.

* If you want to dump the script for whatever reason (the Japanese and English script are already included in this repository), you can dump it by executing the bat file "Dump.bat" by double clicking it.
* To generate an NES rom file with the translation and patches included:
    * Place "Kaeru no Tame ni Kane wa Naru (Japan).gb" in the roms folder.
    * Execute the bat file "Write.bat" by double clicking it.
* On Mac or Linux, use `build-mac.sh` instead of "Write.bat":
    * Do the one-time setup listed at the top of the script: rgbds and .NET from Homebrew, plus armips built from the `gameboy` branch of [Prof9's fork](https://github.com/Prof9/armips) (upstream armips doesn't support the `.gb` directive).
    * Place "Kaeru no Tame ni Kane wa Naru (Japan).gb" in the roms folder and run `./build-mac.sh`.
    * It writes "Kaeru no Tame ni Kane wa Naru (NEW).gb" and a "Kaeru no Tame ni Kane wa Naru (English).bps" patch to the roms folder.

## Changelog
* Fork changes (branch upright-u)
    * The lowercase "u" is upright in both the dialogue (VWF) font and the 8x8 font used on the name entry screen and menus.
    * Added a Mac/Linux build script.
* 2026 December 20th: 1.1
    * Adjusted text around Mandola potion event. One line was mistakenly replaced with the character "c" due to a failed copy and paste, one was an overflowed string, and one was the diary entry (changing the word "able-bodied" to "super-charged"). The first string change fixes an unskippable softlock, so make sure to use the latest version.
* 2026 December 19th: 1.0
    * Initial release

## Credits

### Main Team
* FCC
    * ASM work
    * Utilities
    * Proofreader
    * Manual
* Eien Ni Hen
    * Original translation
* Geometrizer
    * Proofreader
* JuneforJosh
    * Partial proofread
* Her-saki
    * Manual translation

### Support
* Lazarus
    * Translation feedback
* ButThouMust
    * Translation feedback
* Bunkai
    * Translation feedback
* tobiasvl
    * VWF guidance
* toruzz
    * Font is taken from Toruzz's [Link's Awakening DX VWF version](https://romhack.ing/database/content/entry/mtNu5JQBNs8FWu0CWlcb/link-s-awakening-dx-vwf-version) hack.

### Beta Testers
* masaru
* missilelawnchair
* blueskyrunner
