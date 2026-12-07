#!/bin/csh -f

#
# wts2-1886/sprt-419/Differential RNA-Seq Load
# sprt-414/Baseline RNA-Seq Load: experiments that require removal of genes (rows)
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
 
# 1. change mgi_set.name
cat - <<EOSQL | ${PG_DBUTILS}/bin/doisql.csh $0 | tee -a $LOG
update mgi_set set name = 'Differential RNASeq Load Experiments' where _set_key = 1057;
EOSQL

# 2. these steps may be done manually 
#switch (`uname -n`)
#    case bhmgidevapp01:
#	 scp bhmgiapp01:/data/loads/mgi/mgigff3/work/MGI.composite.lengths.tsv /data/loads/mgi/mgigff3/work
#	 cd /data/loads/mgi/rnaseqload
#	 rm -rf raw_input_baseline.tar raw_input_differential.tar
#	 tar -cvf raw_input_baseline.tar raw_input_baseline
#	 tar -cvf raw_input_differential.tar raw_input_differential
#        breaksw
#    case bhmgiapp01:
#	 scp bhmgidevapp01:/data/loads/mgi/rnaseqload/setload/baselinesetload.txt /data/loads/mgi/rnaseqload/setload
#	 scp bhmgidevapp01:/data/loads/mgi/rnaseqload/setload/differentialsetload.txt /data/loads/mgi/rnaseqload/setload
#	 scp bhmgidevapp01:/data/loads/mgi/rnaseqload/raw_input_baseline.tar /data/loads/mgi/rnaseqload
#	 scp bhmgidevapp01:/data/loads/mgi/rnaseqload/raw_input_differential.tar /data/loads/mgi/rnaseqload
#	 cd /data/loads/mgi/rnaseqload
#	 rm -rf raw_input_baseline
#	 tar -xvf raw_input_baseline.tar
#	 rm -rf raw_input_differential
#	 tar -xvf raw_input_differential.tar
#        breaksw
#endsw

# 3. if necessary...
#date | tee -a $LOG
#${RNASEQLOAD}/bin/run_downloadBaselineFiles.sh
#date | tee -a $LOG
#${RNASEQLOAD}/bin/run_downloadDiffFiles.sh
#date | tee -a $LOG

# 4. run:
date | tee -a $LOG
${RNASEQLOAD}/bin/run_rnaseqBaseline.sh | tee -a $LOG
date | tee -a $LOG
${RNASEQLOAD}/bin/run_rnaseqDiff.sh | tee -a $LOG
date | tee -a $LOG
${RNASEQLOAD}/bin/processWithdrawnMarkers.sh | tee -a $LOG

cat - <<EOSQL | ${PG_DBUTILS}/bin/doisql.csh $0 | tee -a $LOG
select count(*) from GXD_HTSample_RNASeqSet where _createdby_key = 1673;
select count(*) from GXD_HTSample_RNASeqSet where _createdby_key = 1613;
select count(*) from GXD_HTSample_RNASeqCombined where _createdby_key = 1673;
select count(*) from GXD_HTSample_RNASeqCombined where _createdby_key = 1613;
--select count(*) from GXD_HTSample_RNASeq where _createdby_key = 1673;
select count(*) from GXD_HTSample_RNASeq where _createdby_key = 1613;
EOSQL

# 5. rerun: https://www.informatics.jax.org/downloads/reports/gxdrnaseq/
#         http://bhmgijenkins01lp.jax.org:10081/job/Automated%20Processes/job/Run%20GXD%20RNA%20Seq%20Report/

# 6. on Test, make a backup
#	http://bhmgijenkins01lp.jax.org:10081/job/Restore%20From%20Backup/job/Dump%20Test%20Database/

date |tee -a $LOG

