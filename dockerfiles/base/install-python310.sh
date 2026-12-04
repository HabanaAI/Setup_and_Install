#!/bin/bash
set -e

_BASE_NAME=${1:-"ubuntu22.04"}
_SSL_LIB=""

# preinstall dependencies and define variables
case "${_BASE_NAME}" in
    *ubuntu22.04* | *ubuntu24.04*)
        echo "Skip installation of Python 3.10 from sources on Ubuntu 22.04 and Ubuntu 24.04"
        exit 0;
    ;;
    *rhel*)
        dnf install -y sqlite-devel readline-devel xz-devel
    ;;
esac

# install Python
wget -nv -O /opt/Python-3.10.22.tgz https://www.python.org/ftp/python/3.10.22/Python-3.10.22.tgz
cd /opt/
tar xzf Python-3.10.22.tgz
rm -f Python-3.10.22.tgz
cd Python-3.10.22
./configure --enable-optimizations --enable-loadable-sqlite-extensions --enable-shared $_SSL_LIB --with-ensurepip=no
make -j && make altinstall

# post install
case "${_BASE_NAME}" in
    *rhel9*)
        alternatives --install /usr/bin/python3 python3 /usr/local/bin/python3.10 2 && \
        alternatives --install /usr/bin/python3 python3 /usr/bin/python3.9 1 && \
        alternatives --set python3 /usr/local/bin/python3.10
        export LD_LIBRARY_PATH=/usr/local/lib:$LD_LIBRARY_PATH
    ;;
esac
