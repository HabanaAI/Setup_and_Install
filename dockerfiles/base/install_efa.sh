#!/bin/bash -ex

DEFAULT_EFA_INSTALLER_VER=1.34.0
efa_installer_version=${1:-$DEFAULT_EFA_INSTALLER_VER}

tmp_dir=$(mktemp -d)
wget -nv https://efa-installer.amazonaws.com/aws-efa-installer-$efa_installer_version.tar.gz -P $tmp_dir
tar -xf $tmp_dir/aws-efa-installer-$efa_installer_version.tar.gz -C $tmp_dir
RUN_EFA_INSTALLER="./efa_installer.sh -y --skip-kmod --skip-limit-conf --no-verify --minimal"
pushd $tmp_dir/aws-efa-installer
. /etc/os-release
case $ID in
    rhel)
        # we cannot install dkms packages on RHEL images due to OCP rules
        find RPMS/ -name 'dkms*.rpm' -exec rm -f {} \;
        find RPMS/ -name 'efa-*.rpm' -exec rm -f {} \;
    ;;
    ubuntu)
        apt-get update
    ;;
esac

eval $RUN_EFA_INSTALLER

case $ID in
    ubuntu)
        apt-get autoremove -y && rm -rf /var/lib/apt/lists/*
    ;;
esac

popd
rm -rf $tmp_dir
