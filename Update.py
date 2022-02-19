import shutil, sys, yaml

def updateFolder(src, dest):
    print(f"Removing {dest}")
    try:
        shutil.rmtree(dest)
    except FileNotFoundError:
        print(f"Dest Folder Not Found, {dest}")

    print(f"Copying {src} to {dest}")
    shutil.copytree(src, dest)

try:
    with open('Config.yml', 'r') as ymlfile:
        config = yaml.load(ymlfile, Loader=yaml.FullLoader)
except OSError:
    print("Config.yml is not found, please set addonsFolder as a property")
    sys.exit()

# This line doesn't work
if config["addonsFolder"] is None:
    print("Addon Folder Not In Config")
    sys.exit()

octFolder = config["addonsFolder"] + r"\OverclockTools"

updateFolder("OverclockTools", octFolder)

if config["addonsFolderPtr"] is None:
    print("Addon Folder Not In Config")
    sys.exit()

octFolder = config["addonsFolderPtr"] + r"\OverclockTools"

updateFolder("OverclockTools", octFolder)