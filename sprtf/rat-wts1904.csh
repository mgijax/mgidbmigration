#!/bin/csh -f

#
# 1. create new organism (MGI_Organism)
# 2. move GXD_Antibody to new Organism
# 3. move PRB_Source to new Organism
# 4. move MGI_Organism_MGIType from 40 to 198 for  _mgitype_key in (3,6,7) Segment (Probe Source), Antibody, Antigen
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
 
cat - <<EOSQL | ${PG_DBUTILS}/bin/doisql.csh $0 | tee -a $LOG
select max(_organism_key) + 1 from MGI_Organism;
insert into mgi_organism values(198, 'rat, generic', 'Rattus', 1064, 1064, now(), now());
update GXD_Antibody set _Organism_key = 198 where _Organism_key = 40;
update PRB_Source set _Organism_key = 198 where _Organism_key = 40;
update MGI_Organism_MGIType set _Organism_key = 198 where _Organism_key = 40 and _mgitype_key in (3,6,7);
EOSQL

cat - <<EOSQL | ${PG_DBUTILS}/bin/doisql.csh $0 | tee -a $LOG

select _organism_key, count(*) from GXD_Antibody where _Organism_key in (40,198) group by 1;
select _organism_key, count(*) from GXD_HTSample where _Organism_key in (40,198) group by 1;
select _organism_key, count(*) from GXD_HTSample_RNASeqSet where _Organism_key in (40,198) group by 1;
select _organism_key, count(*) from MGI_SynonymType where _Organism_key in (40,198) group by 1;
select _organism_key, count(*) from MRK_Chromosome where _Organism_key in (40,198) group by 1;
select _organism_key, count(*) from MRK_Marker where _Organism_key in (40,198) group by 1;
select _organism_key, count(*) from PRB_Source where _Organism_key in (40,198) group by 1;
select _organism_key, count(*) from SEQ_Sequence where _Organism_key in (40,198) group by 1;

select m1._organism_key, m1._mgitype_key, m2.name from MGI_Organism_MGIType m1, ACC_MGIType m2 
where m1._Organism_key in (40,198) 
and m1._mgitype_key = m2._mgitype_key
order by m1._Organism_key, m1._mgitype_key;

EOSQL

date |tee -a $LOG

