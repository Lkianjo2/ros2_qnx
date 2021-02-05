#!/usr/bin/python3
import os
import sys

qnx_deps_list =[]

def scan_dir(path, verbose, searched_file='package.xml'):

   assert os.path.isdir(path)
   dep_path = path + '/qnx_deps'

   for(root, dir_names, file_names) in os.walk(path):
      if root.startswith(dep_path):
         dir_names[:]=[]
         file_names[:]=[]

      else:
         for file_name in file_names:
            if file_name == searched_file:
                  found_file = os.path.join(root, file_name) #connects root to filename and returns once
                  scan_file(found_file, verbose)
                  yield found_file

def scan_file(path, verbose):
   fp = open(path, 'r+')
   needs_vendor = []
   has_vendor = []
   prev = pos = 0

   content = fp.readlines()

   for line in content:
      prev = pos
      pos = pos + 1 #tell() doesn't work
      if '<build_depend>' in line:
         for package in qnx_deps_list:
            if package in line and not((line[:-len("</build_depend>)")]).endswith("_vendor")) and not(package in needs_vendor):
               #not a qnx dependency vendor
               needs_vendor.append(package)
            elif package == "eigen3" and package[:-1] in line and not((line[:-len("</build_depend>)")]).endswith("_vendor")) and not(package in needs_vendor):
               #special case
               needs_vendor.append(package)
            elif package == "libpng16" and package[:-2] in line and not((line[:-len("</build_depend>)")]).endswith("_vendor")) and not(package in needs_vendor):
               #special case
               needs_vendor.append(package)
            elif package in line and ((line[:-len("</build_depend>)")]).endswith("_vendor")) and not(package in has_vendor):
               #vendor for qnx dependency exists
               has_vendor.append(package)
      elif '<depend>' in line:
         #some qnx dependencies presented like this
         for package in qnx_deps_list:
            if package in line and not((line[:-len("</depend>)")]).endswith("_vendor")) and not(package in needs_vendor):
               #not a qnx dependency vendor
               needs_vendor.append(package)
            elif package in line and ((line[:-len("</depend>)")]).endswith("_vendor")) and not(package in has_vendor):
               #vendor for qnx dependency exists
               has_vendor.append(package)
      if "</package>" in line:
         #insert build dependencies before the end of package.xml file
         needs_vendor=list(set(needs_vendor).difference(set(has_vendor)))

         for dep in needs_vendor:
            content.insert(prev, "  <build_depend>" + dep + "_vendor" + "</build_depend>\n")

         if needs_vendor:
            #only change is something needs to be changed
            if verbose:
               print("The following packages have been added to " + path + " : " + str(needs_vendor))

            fp.seek(0)
            fp.writelines(content)
         break

   fp.close()

def path_valid_check(verbose):
   provided_path = False
   if (len(sys.argv) <= 1):
      print("usage: check_deps.py [-h] [--path=] [-v]")
      print("check_deps.py: error: No src path provided. Please include command line argument --path=<insert src path>")
      return 1
   for index in range(1, (len(sys.argv))):
      src_path = sys.argv[index]
      if src_path != "-v" and src_path != "-h":
         if (not src_path.startswith('--path=')):
            print("usage: check_deps.py [-h] [--path=] [-v]")
            print("check_deps.py: error: Unrecognized argument: " + src_path)
            return 1

         #get proper path format
         src_path = src_path[len("--path="):]
         if src_path.endswith("/"):
            src_path = src_path[:-1]
               
         if (not os.path.exists(src_path)):
            print("usage: check_deps.py [-h] [--path=] [-v]")
            print("check_deps.py: error: " + src_path + " does not exist. Please include the entire path (pwd) or check if path exists in current directory.")
            return 1
         else:
            provided_path = True
            break
   if provided_path:
      if verbose:
         print("check_deps.py: comment: src path is set to " + src_path)
      return src_path #if valid
   else:
      print("usage: check_deps.py [-h] [--path=] [-v]")
      print("check_deps.py: error: No src path provided. Please include command line argument --path=<insert src path>")
      return 1

def main():
   if "-h" in sys.argv:
      print("usage: check_deps.py [-h] [--path=] [-v]\n")
      print("Patches package.xml files in the src path with necessary qnx dependency vendors.\n")
      print("required arguments:")
      print("  --path=<insert src path>  the path to source folder\n")
      print("optional arguments:")
      print("  -h                        show this message and exit")
      print("  -v                        increase verbosity")
      return 0

   if "-v" in sys.argv:
      verbose=True #debug mode
   else:
      verbose=False

   rc = path_valid_check(verbose)
   if(rc != 1):
      #Make a list of all qnx dependencies
      dep_path = rc + '/qnx_deps'
      for item in os.listdir(dep_path):
         if os.path.isdir(os.path.join(dep_path, item)):
            qnx_deps_list.append(item[:-(len("_vendor"))])

      #search for package.xml and patch
      for name in scan_dir(rc, verbose):
         continue


if __name__ == "__main__":
   main()
