#!/bin/bash

CWD=$(pwd)

cd /tmp/
git clone --depth 1 https://github.com/EnterpriseDB/kubectl-cnp-diagnostic.git

cd $CWD
cp /tmp/kubectl-cnp-diagnostic/kubectl-edbdiag .
chmod +x kubectl-edbdiag
 
ls -l kubectl*
