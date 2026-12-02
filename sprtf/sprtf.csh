#!/bin/csh -f

#
# rat-wts1904.csh
# rnaseqload.csh
#

if ( ${?MGICONFIG} == 0 ) then
        setenv MGICONFIG /usr/local/mgi/live/mgiconfig
endif

source ${MGICONFIG}/master.config.csh

cd `dirname $0`

setenv LOG $0.log
rm -rf $LOG
touch $LOG
 
date | tee -a $LOG
rat-wts1904.csh | tee -a $LOG

date | tee -a $LOG
rnaseqload.csh | tee -a $LOG

date |tee -a $LOG

