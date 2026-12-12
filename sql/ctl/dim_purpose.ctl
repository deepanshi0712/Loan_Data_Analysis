OPTIONS (SKIP=1, DIRECT=TRUE)
LOAD DATA
CHARACTERSET UTF8
INFILE 'data/processed/oracle_tables/dim_purpose.csv'
BADFILE 'sql/ctl/dim_purpose.bad'
DISCARDFILE 'sql/ctl/dim_purpose.dsc'
TRUNCATE INTO TABLE dim_purpose
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"'
TRAILING NULLCOLS
(
    purpose_id,
    purpose,
    purpose_label
)
