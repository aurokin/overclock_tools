#!/usr/bin/python

# Imports
import os
import sys
import zipfile
from datetime import datetime

# Global Variables
main = os.getcwd()
folderChecked = True

# Functions
def folderCheck(check, path):
    if (check == True):
        check = os.path.exists(path)
    return check

def zipdir(base, path, zf):
    baseLen = len(base)
    for root, dirs, files in os.walk(path):
        for file in files:
            tempPath = os.path.join(root, file)
            zipPath = tempPath[baseLen:]
            zf.write(tempPath, zipPath)



# Check Folders
folderChecked = folderCheck(folderChecked, main)
folderChecked = folderCheck(folderChecked, main + "/OverclockTools")

if (not folderChecked):
    print("\nFolders Not Detected! Exiting...")
    sys.exit()

# Build Timestamp
d = datetime.now()

version = input("Enter what version this is: ")

# Build Zip
zf = zipfile.ZipFile(main + '/OverclockTools' + '_v' + version + '.zip', mode='w')
print("\nZipping Up Files...")
zipdir(main, main + "/OverclockTools", zf)
print("Zipped Up!!!")
