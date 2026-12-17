#!/bin/bash

set -e -u -x

apt-get update -y

distribution="${1}"

workspace="${CI_PROJECT_DIR:-$(pwd)}"
target_branch="${CI_DEFAULT_BRANCH:-master}"

cd "${workspace}"

commit_id="${CI_COMMIT_SHA:-$(git rev-parse HEAD)}"

git config --global user.email "gitlab-ci@nowhere.org"
git config --global user.name "GitLab CI"

git submodule update --init

git fetch origin "debian/dist/${distribution}/${target_branch}"
git checkout "origin/debian/dist/${distribution}/${target_branch}"

export DEBIAN_FRONTEND=noninteractive
echo "y" | mk-build-deps --install debian/control

git checkout "${commit_id}"

./autogen.sh
./configure
make dist

basever="$(cat configure.ac | grep "AC_INIT" | sed -E 's:AC_INIT\(jsprog, ([0-9.]+), .+:\1:')"

cd ..
tar xf "${workspace}/jsprog-${basever}.tar.gz"

cd "jsprog-${basever}"
./configure
make
make install
