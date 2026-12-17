REM LOAD CSV and header rows: header=auto says so when it finds no header row, rules
REM for missing columns are reported, a byte-order mark (Excel on Windows) is not part
REM of the first column's name, and line numbers count the lines skip= skips.
REM Failed checks raise errors.
DATABASE OPEN ":memory:"

REM All-text columns: header=auto finds no header row, and the rule checks nothing
LOAD CSV "data/headers_text.csv" CREATE TABLE t1 REJECTS INTO r1 OPTIONS "validate=email:REQUIRED"
REM EXPECT: Note: no header row found in 'data/headers_text.csv', so the columns are named C1 to C3.
REM EXPECT: Warning: validate= rule for column 'email' will have no effect because there is no such column. The columns are: C1, C2, C3.
IF (SELECT COUNT(*) FROM r1) <> 0 THEN ERROR 1, "a rule for a missing column rejected rows"

FUNCTION has_at(v)
    has_at = INSTR(v, "@") > 0
END FUNCTION
LOAD CSV "data/headers_text.csv" CREATE TABLE t2 OPTIONS "header=false" VALIDATE mail WITH has_at
REM EXPECT: Warning: VALIDATE mail WITH HAS_AT will have no effect because there is no such column.

REM With header=true the same file loads and rejects as it should, and no note is printed
LOAD CSV "data/headers_text.csv" CREATE TABLE t3 REJECTS INTO r3 OPTIONS "header=true, validate=email:REQUIRED"
IF (SELECT COUNT(*) FROM t3) <> 2 THEN ERROR 1, "header=true rows"
IF (SELECT name FROM r3) <> "bob" THEN ERROR 1, "header=true reject"

REM A byte-order mark is not part of the first column's name
LOAD CSV "data/headers_bom.csv" CREATE TABLE t4 OPTIONS "header=true"
IF (SELECT id FROM t4 WHERE name = 'ann') <> "1" THEN ERROR 1, "byte-order mark in the column name"

REM Line numbers count the lines skip= skips: bob is on line 5
LOAD CSV "data/headers_skip.csv" CREATE TABLE t5 REJECTS INTO r5 OPTIONS "skip=2, header=true, validate=email:REQUIRED"
IF (SELECT _linenum FROM r5) <> 5 THEN ERROR 1, "line number after skip="
REM EXPECT: Validation failed on line 5

PRINT "load_headers: all checks passed"
REM EXPECT: load_headers: all checks passed
