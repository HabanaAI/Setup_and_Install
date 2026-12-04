#!/bin/bash
set -ex
PYTHON_SUFFIX="${PYTHON_SUFFIX:-}"
TORCH_TYPE="${TORCH_TYPE:-fork}"
PYPI_URL="${PYPI_URL:-https://pypi.org/simple/}"
if [ -z "$PYTHON_SUFFIX" ]; then
    PT_PACKAGE_NAME="pytorch_modules-v${PT_VERSION}_${VERSION}_${REVISION}.tgz"
else
    PT_PACKAGE_NAME="pytorch_modules_${PYTHON_SUFFIX}-v${PT_VERSION}_${VERSION}_${REVISION}.tgz"
fi
case "${BASE_NAME}" in
    *ubuntu22.04*)
        OS_STRING="ubuntu2204"
    ;;
    *ubuntu24.04*)
        OS_STRING="ubuntu2404"
    ;;
    *rhel9.6*)
        OS_STRING="rhel96"
    ;;
    *rhel9.8*)
        OS_STRING="rhel98"
    ;;
    *rhel10.2*)
        OS_STRING="rhel102"
    ;;
esac
PT_ARTIFACT_PATH="https://${REPO_SERVER}/gaudi-pt-modules/${VERSION}/${REVISION}/pytorch/${OS_STRING}"

TMP_PATH=$(mktemp --directory)
wget --no-verbose "${PT_ARTIFACT_PATH}/${PT_PACKAGE_NAME}"
tar -zxf "${PT_PACKAGE_NAME}" -C "${TMP_PATH}"/.
pushd "${TMP_PATH}"
PYTHON_INDEX_URL="--extra-index-url ${PYPI_URL}" ./install.sh $VERSION $REVISION $TORCH_TYPE
popd

rm -rf "${TMP_PATH}" "${PT_PACKAGE_NAME}"
