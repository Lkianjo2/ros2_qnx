#!/bin/bash

set -e
trap 'last_command=$current_command; current_command=$BASH_COMMAND' DEBUG

echo "Building ROS2 QNX Dependencies..."

start=$(date +%s.%N)

#find . -maxdepth 2 -mindepth 2 -type f -name build.sh -exec {} ';'

cd src

cd apr_vendor
./build.sh

cd ../apr_util_vendor
./build.sh

cd ../log4cxx_vendor
./build.sh

cd ../libxslt_vendor
./build.sh

cd ../lxml_vendor
./build.sh

cd ../asio_vendor
./build.sh

cd ../foonathan_memory_vendor
./build.sh

cd ../libpng16_vendor
./build.sh

cd ../opencv_vendor
./build.sh

cd ../eigen3_vendor
./build.sh

cd ../bullet3_vendor
./build.sh

cd ../netifaces_vendor
./build.sh

cd ../tinyxml2_vendor
./build.sh

cd ../numpy_vendor
./build.sh

cd ../yaml_cpp_vendor
./build.sh

cd ../pybind11_vendor
./build.sh

duration=$(echo "$(date +%s.%N) - $start" | bc)
execution_time=`printf "%.2f seconds" $duration`
echo "Build Successful. Build time: $execution_time"
