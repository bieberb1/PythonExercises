import os, sys

R_HOME = r"C:\Program Files\R\R-4.5.1"
R_BIN = R_HOME + r"\bin\x64"

os.environ["R_HOME"] = R_HOME
os.environ["PATH"] = R_BIN + ";" + os.environ["PATH"]

# Ensure output encoding is safe
os.environ["R_USER"] = os.environ["USERPROFILE"]  # helps avoid temp path issues
os.environ["LANG"] = "en_US.UTF-8"
os.environ["LC_ALL"] = "en_US.UTF-8"

if sys.version_info >= (3, 8):
    os.add_dll_directory(R_BIN)

import rpy2.robjects as ro
print(ro.r("R.version.string"))
