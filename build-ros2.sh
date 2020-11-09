#!/bin/bash

set -e
trap 'last_command=$current_command; current_command=$BASH_COMMAND' DEBUG
start=$(date +%s.%N)

build(){
    
    if [ "${CPU}" == "aarch64" ]; then
        CPUVARDIR=aarch64le
        CPUVAR=aarch64le
    elif [ "${CPU}" == "armv7" ]; then
        CPUVARDIR=armle-v7
        CPUVAR=armv7le
		# TODO: Investigate incompatibility issue when building extensions using host 64-bit Python for a 32-bit processor.
		touch src/ros2/pybind11_vendor/COLCON_IGNORE
    elif [ "${CPU}" == "x86_64" ]; then
        CPUVARDIR=x86_64
        CPUVAR=x86_64
    else
        echo "Invalid architecture. Exiting..."
        exit 1
    fi

    echo "CPU set to ${CPUVAR}"
    echo "CPUVARDIR set to ${CPUVARDIR}"
    export CPUVARDIR CPUVAR
    export ARCH=${CPU}

    colcon --log-level 8 build --merge-install --cmake-force-configure \
        --build-base=build/${CPUVARDIR} \
        --install-base=install/${CPUVARDIR} \
        --cmake-args \
            -DCMAKE_TOOLCHAIN_FILE="${PWD}/platform/qnx.nto.toolchain.cmake" \
            -DCMAKE_VERBOSE_MAKEFILE:BOOL="ON" \
            -DBUILD_TESTING:BOOL="OFF" \
            -DCMAKE_BUILD_TYPE="Release" \
            -DTARGET_INSTALL_DIR="/opt/ros/${ROS2DIST}"
}

# Set this variable according to the path of package on target
ROS2_PACKAGE_TARGET_INSTALL_PATH=/opt/ros/${ROS2DIST}


if [ ! -d "${QNX_TARGET}" ]; then
    echo "QNX_TARGET is not set. Exiting..."
    exit 1
fi

#CPUS=("aarch64" "x86_64" "armv7")
CPUS=("aarch64" "x86_64")
if [ -z "$CPU" ]; then
    for CPU in ${CPUS[@]}; do
        build
    done
elif [ $CPU == "x86_64" ] || [ $CPU == "armv7" ] || [ $CPU == "aarch64" ] ; then
    build
else
    echo "invalid $CPU please set arch to one of the following x86_64, armv7, or aarch64 or unset arch to build all platforms"
    exit 1
fi

	# The three variables below are patched according to the installation of ros2 on target and the installation of the current package on target
    # Patching the scripts is done during the build process for convenience but can also be done on target if user chooses to do so
    # _colcon_prefix_chain_sh_COLCON_CURRENT_PREFIX --> package path on target
    # COLCON_CURRENT_PREFIX --> ros2 path on target
    # _colcon_prefix_sh_COLCON_CURRENT_PREFIX --> package path on target

    # setup.sh
#    grep -rl --include setup.sh "_colcon_prefix_chain_sh_COLCON_CURRENT_PREFIX=" install/ | xargs sed -i "s|_colcon_prefix_chain_sh_COLCON_CURRENT_PREFIX=/.*$|_colcon_prefix_chain_sh_COLCON_CURRENT_PREFIX=${ROS2_PACKAGE_TARGET_INSTALL_PATH}|g"
#    grep -rl --include setup.sh "COLCON_CURRENT_PREFIX=\"/" install/ | xargs sed -i 's|COLCON_CURRENT_PREFIX="/.*$|COLCON_CURRENT_PREFIX=\"${ROS2_PACKAGE_TARGET_INSTALL_PATH}\"|g'
    # local_setup.sh
#    grep -rl --include local_setup.sh "_colcon_prefix_sh_COLCON_CURRENT_PREFIX=\"/" install/ | xargs sed -i "s|_colcon_prefix_sh_COLCON_CURRENT_PREFIX=\"/.*\"|_colcon_prefix_sh_COLCON_CURRENT_PREFIX=\"${ROS2_PACKAGE_TARGET_INSTALL_PATH}\"|g"
#    grep -rl --include local_setup.sh "AMENT_CURRENT_PREFIX:=\"/" install/ | xargs sed -i "s|AMENT_CURRENT_PREFIX:=\"/.*\"|AMENT_CURRENT_PREFIX:=\"${ROS2_PACKAGE_TARGET_INSTALL_PATH}\"|g"

duration=$(echo "$(date +%s.%N) - $start" | bc)
execution_time=`printf "%.2f seconds" $duration`
echo "Build Successful. Build time: $execution_time"
exit 0
