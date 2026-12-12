-- Student: IRIZA NTAGANDA Ariella
-- Student ID: 29031
-- Group: B
-- Project: FarmTrack

OPTIONS (SKIP=1, ERRORS=0)
LOAD DATA
CHARACTERSET AL32UTF8
INFILE 'data/staging/raw_farmtrack.csv'
BADFILE 'data/staging/raw_farmtrack.bad'
INTO TABLE stg_farmtrack_raw
INSERT
FIELDS CSV WITH EMBEDDED
TRAILING NULLCOLS
(
    hhid CHAR(16000),
    Season CHAR(16000),
    s2q1 CHAR(16000),
    s2q2 CHAR(16000),
    s3_q3 CHAR(16000),
    s4_q4 CHAR(16000),
    s4_q5 CHAR(16000),
    s4_q5_o CHAR(16000),
    s3_q4_1 CHAR(16000),
    s3_q7_1 CHAR(16000),
    s3_q20_1 CHAR(16000),
    s3_q17_1 CHAR(16000),
    s3_q4_2 CHAR(16000),
    s3_q7_2 CHAR(16000),
    s3_q20_2 CHAR(16000),
    s3_q17_2 CHAR(16000),
    s3_q4_3 CHAR(16000),
    s3_q7_3 CHAR(16000),
    s3_q20_3 CHAR(16000),
    s3_q17_3 CHAR(16000),
    s3_q4_4 CHAR(16000),
    s3_q7_4 CHAR(16000),
    s3_q20_4 CHAR(16000),
    s3_q17_4 CHAR(16000),
    s3_q4_5 CHAR(16000),
    s3_q7_5 CHAR(16000),
    s3_q20_5 CHAR(16000),
    s3_q17_5 CHAR(16000),
    s3_q4_6 CHAR(16000),
    s3_q7_6 CHAR(16000),
    s3_q20_6 CHAR(16000),
    s3_q17_6 CHAR(16000),
    s3_q4_7 CHAR(16000),
    s3_q7_7 CHAR(16000),
    s3_q20_7 CHAR(16000),
    s3_q17_7 CHAR(16000)
)
