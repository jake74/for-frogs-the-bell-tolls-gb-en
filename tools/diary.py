import getopt
import sys
import textwrap
import os
import re

def readTableFile(tblFilepath):
    tblFile = open(tblFilepath, 'r', encoding='utf-8')

    largestLength = -1

    tbl = {}
    for line in tblFile:
        line = line.replace("\n", "")

        if line == "":
            continue
        if line.startswith("//"):
            continue

        hexVal, equiv = line.replace("\n", "").split('=', 1)
        tbl[equiv] = hexVal.upper()

        largestLength = max(largestLength, len(equiv))

    return tbl, largestLength

def readTableFileLength(tblFilepath):
    tblFile = open(tblFilepath, 'r', encoding='utf-8')

    tbl = {}
    for line in tblFile:
        line = line.replace("\n", "")

        if line == "":
            continue

        if line.startswith("//"):
            continue

        hexVal, equiv = line.replace("\n", "").split('=', 1)
        tbl[hexVal] = int(equiv)

    return tbl
    
def readReplaceFile(tblFilepath):
    tblFile = open(tblFilepath, 'r', encoding='utf-8')
    tbl = {}
    for line in tblFile:
        line = line.replace("\n", "")

        if line == "":
            continue

        find, replace = line.split('=',1)
        tbl[find]=replace
    return tbl

def hexToDec(hex):
    hex = hex.replace("{", "").replace("}", "")
    return int("0x" + hex, 0)

def getWordLength(chr, length, word):
    wordLength = 0
    for char in filter(None,  re.split("(\[.*?\])|(.)",  word)):
        charHex = chr[char]
        charLength = length[charHex]
        wordLength += charLength
    return wordLength
    
def main():
    print("Paste your line below.")

    # Read multiple lines until an empty line is entered
    data = ''
    while not data:
        data = input()

    chr, largestLength = readTableFile('../tables/CHR - New.tbl')
    length = readTableFileLength('../tables/CHR - Length.tbl')
    findAndReplace = readReplaceFile('../tables/FindAndReplace - New.tbl')

    for a in findAndReplace:
        data = data.replace(a, findAndReplace[a])

    chunks = re.split("(\(.*?\))|(\s+(?![^\(]*\))(?![^\[]*\]))|({.*?})|(\<.*?\>)", data)
    chunks = [x for x in chunks if x != '' and x != None]

    dumped = []

    i = 0

    maxLineLength = 128
    maxTotalLength = maxLineLength * 7

    lineLength = 0
    newTotalLength = 0
    newLine = ""

    while i < len(chunks):
        word = chunks[i]

        wordLength = getWordLength(chr, length, word)

        if lineLength + wordLength < maxLineLength:
            lineLength += wordLength
            newLine += word
            i += 1
            continue

        if (newLine.endswith(" ")):
            newLine = newLine.strip()
            lineLength -= length[chr[" "]]

        if lineLength != maxLineLength:
            if lineLength % 8 == 0:
               newLine += "(Next)"

        while lineLength != maxLineLength:
            slack = lineLength % 8 
            if slack != 0:
                lineLength += 8 - slack
            else:
                lineLength += 8
            
            newLine += "(Next)"

        newTotalLength += lineLength
        i += 1

        lineLength = 0

        if word != " ":
            newLine += word
            lineLength = wordLength
        

    newTotalLength += lineLength

    if newTotalLength > maxTotalLength:
        print(f"Error, line too long by :{newTotalLength-maxTotalLength}")
        exit()

    while newTotalLength != maxTotalLength:
        slack = newTotalLength % 8 
        if slack != 0:
            newTotalLength += 8 - slack
        else:
            newTotalLength += 8
        
        newLine += "(Next)"

    with open("out.txt", "w") as file:
        file.write(newLine)

    return

main()
