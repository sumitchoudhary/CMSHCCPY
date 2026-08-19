/* jenner-check bundle derived from
   CMS-HCC software V2824.115.T2/Program/V2824T2M.sas (step3: "merge person
   and diagnosis files outputting one record per person with score and HCC
   variables for each input person level record")

   V2824T2M is the main CMS-HCC V28 scoring macro. Its core is a
   one-pass MERGE of a person-level file and a diagnosis-level file, both
   sorted and BY the same person ID, using FIRST.&IDVAR / LAST.&IDVAR to
   reset per-person accumulators on the first row of a person's group and
   emit the finished record on the last row -- the standard SAS
   "merge one-to-many, control-break on BY group" pattern, applied here to
   Medicare Beneficiary Identifiers (MBI) against however many diagnosis
   rows each beneficiary has. This bundle reproduces that MERGE/
   FIRST.MBI/LAST.MBI skeleton from Program/V2824T2M.sas's step3 (see
   the "IF FIRST.&IDVAR THEN DO" / "IF LAST.&IDVAR THEN DO" blocks around
   line 350-420 of that file), wired to the AGESEXV2 demographic macro
   (Program/AGESEXV2.sas, copied verbatim below) instead of the full
   115-HCC scoring chain, since the full model additionally needs the
   ~1,200-row published coefficient table and the ~8,000-row ICD10-to-CC
   crosswalk compiled as PROC FORMAT catalogs, which are shipped in this
   repo as raw CNTLIN-style text (Program/C2824T2N.sas,
   Program/F2824T1N.sas) rather than runnable format source.

   The person/diagnosis schema below (MBI, SEX, DOB, LTIMCAID, NEMCAID,
   OREC / MBI, DIAG) matches this repo's own Input/PERSON.csv and
   Input/DIAG.csv column layout exactly, but every row is fabricated --
   3 synthetic beneficiaries with 0, 1, and 3 diagnosis rows respectively,
   to exercise a beneficiary with no diagnoses, one with a single
   diagnosis, and one with multiple diagnoses merging onto the same
   person. No data from Input/PERSON.csv or Input/DIAG.csv is reused. */

%MACRO AGESEXV2(AGEF=, SEX=, OREC=);
     LENGTH
             F0_34  F35_44 F45_54 F55_59 F60_64 F65_69
             F70_74 F75_79 F80_84 F85_89 F90_94 F95_GT
             M0_34  M35_44 M45_54 M55_59 M60_64 M65_69
             M70_74 M75_79 M80_84 M85_89 M90_94 M95_GT
             DISABL
             ORIGDS
           3.;
     ARRAY   CELL(24)
             F0_34  F35_44 F45_54 F55_59 F60_64 F65_69
             F70_74 F75_79 F80_84 F85_89 F90_94 F95_GT
             M0_34  M35_44 M45_54 M55_59 M60_64 M65_69
             M70_74 M75_79 M80_84 M85_89 M90_94 M95_GT
             ;
     DISABL = (&AGEF < 65 & &OREC ne "0");
     ORIGDS  = (&OREC = '1')*(DISABL = 0);
     SELECT;
       WHEN(&SEX='2' & 0<= &AGEF <=34) _AGESEX  = 1;
       WHEN(&SEX='2' & 34< &AGEF <=44) _AGESEX  = 2;
       WHEN(&SEX='2' & 44< &AGEF <=54) _AGESEX  = 3;
       WHEN(&SEX='2' & 54< &AGEF <=59) _AGESEX  = 4;
       WHEN(&SEX='2' & 59< &AGEF <=64) _AGESEX  = 5;
       WHEN(&SEX='2' & 64< &AGEF <=69) _AGESEX  = 6;
       WHEN(&SEX='2' & 69< &AGEF <=74) _AGESEX  = 7;
       WHEN(&SEX='2' & 74< &AGEF <=79) _AGESEX  = 8;
       WHEN(&SEX='2' & 79< &AGEF <=84) _AGESEX  = 9;
       WHEN(&SEX='2' & 84< &AGEF <=89) _AGESEX  = 10;
       WHEN(&SEX='2' & 89< &AGEF <=94) _AGESEX  = 11;
       WHEN(&SEX='2' & &AGEF >94)      _AGESEX  = 12;
       WHEN(&SEX='1' & 0<= &AGEF <=34) _AGESEX  = 13;
       WHEN(&SEX='1' & 34< &AGEF <=44) _AGESEX  = 14;
       WHEN(&SEX='1' & 44< &AGEF <=54) _AGESEX  = 15;
       WHEN(&SEX='1' & 54< &AGEF <=59) _AGESEX  = 16;
       WHEN(&SEX='1' & 59< &AGEF <=64) _AGESEX  = 17;
       WHEN(&SEX='1' & 64< &AGEF <=69) _AGESEX  = 18;
       WHEN(&SEX='1' & 69< &AGEF <=74) _AGESEX  = 19;
       WHEN(&SEX='1' & 74< &AGEF <=79) _AGESEX  = 20;
       WHEN(&SEX='1' & 79< &AGEF <=84) _AGESEX  = 21;
       WHEN(&SEX='1' & 84< &AGEF <=89) _AGESEX  = 22;
       WHEN(&SEX='1' & 89< &AGEF <=94) _AGESEX  = 23;
       WHEN(&SEX='1' & &AGEF > 94)     _AGESEX  = 24;
       OTHERWISE;
     END;
     DO _I=1 TO 24;
        CELL(_I) = (_AGESEX  = _I);
     END;
     LABEL
     ORIGDS ="originally disabled dummy variable"
     DISABL ="disabled dummy variable"
    ;
%MEND AGESEXV2;

/* fabricated person-level file, same columns as Input/PERSON.csv */
data person;
   length mbi $8 sex $1 orec $1;
   input mbi $ sex $ dob : yymmdd8. ltimcaid nemcaid orec $;
   format dob yymmdd10.;
   datalines;
BENE1001 2 19551103 0 0 0
BENE1002 1 19480622 0 0 1
BENE1003 2 19600114 1 0 3
;
run;

/* fabricated diagnosis-level file, same columns as Input/DIAG.csv --
   BENE1001 has no diagnosis rows, BENE1002 has one, BENE1003 has three */
data diag;
   length mbi $8 diag $7;
   input mbi $ diag $;
   datalines;
BENE1002 E119
BENE1003 I10
BENE1003 E119
BENE1003 N183
;
run;

proc sort data=person; by mbi; run;
proc sort data=diag;   by mbi; run;

data scored(keep=mbi agef disabl origds n_diag has_diag
                 f65_69 f70_74 m65_69 m70_74);
   retain n_diag agef;
   merge person(in=in1) diag(in=in2);
   by mbi;

   if first.mbi then do;
      n_diag = 0;
      agef = floor((intck('month', dob, "01FEB2025"d)
             - (day("01FEB2025"d) < day(dob))) / 12);
      if agef < 0 then agef = 0;
   end;

   if in1 & in2 then n_diag + 1;

   if last.mbi then do;
      %AGESEXV2(AGEF=AGEF, SEX=SEX, OREC=OREC);
      has_diag = (n_diag > 0);
      output;
   end;
run;

proc print data=scored noobs;
   var mbi agef disabl origds has_diag n_diag f65_69 f70_74 m65_69 m70_74;
   title 'V2824T2M-style MERGE/FIRST.MBI/LAST.MBI control-break (synthetic beneficiaries)';
run;
