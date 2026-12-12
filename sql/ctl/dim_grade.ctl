OPTIONS (SKIP=1, DIRECT=TRUE)
LOAD DATA
CHARACTERSET UTF8
INFILE 'data/processed/oracle_tables/dim_grade.csv'
BADFILE 'sql/ctl/dim_grade.bad'
DISCARDFILE 'sql/ctl/dim_grade.dsc'
TRUNCATE INTO TABLE dim_grade
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"'
TRAILING NULLCOLS
(
    grade,
    grade_order,
    grade_risk_points,
    grade_description
)
