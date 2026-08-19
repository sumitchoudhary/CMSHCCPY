/* jenner-check bundle derived from
   CMS-HCC software V2824.115.T2/Program/SCOREVAR.sas

   SCOREVAR is the CMS-HCC V28 risk-adjustment scoring macro: given a list
   of regression variables (RLIST) and a coefficient-name prefix (CPREF),
   it accumulates PVAR = sum(var * &CPREF.var) for each name in RLIST --
   the dot-product step every one of the model's nine risk scores is built
   from in Program/V2824T2M.sas (see the %SCOREVAR(PVAR=..., RLIST=...,
   CPREF=...) calls there). The macro body below is byte-identical to the
   repo's Program/SCOREVAR.sas.

   The coefficient values used here (CNA_F65_69=0.33, CNA_F70_74=0.395,
   CNA_HCC1=0.301, CNA_HCC2=0.5) are copied from the repo's own
   Program/C2824T2N.sas, which is the published CMS Community NonDual
   Aged model coefficient table -- public reference data, not beneficiary
   data. The beneficiary-level dummy inputs (F65_69, F70_74, HCC1, HCC2)
   are fabricated to exercise a couple of representative score
   combinations; no data from Input/PERSON.csv or Input/DIAG.csv is used. */

%MACRO SCOREVAR( PVAR=, RLIST=, CPREF=);
%**********************************************************************
***********************************************************************
 1  MACRO NAME:     SCOREVAR
 2  PURPOSE:        calculate SCORE variable
 3  PARAMETERS:
                    PVAR    - SCORE variable name
                    RLIST   - regression variables list
                    CPREF   - coefficients Prefix: coefficients name
                              are the same as corresponding variable
                              name with thei prefix
***********************************************************************;
  %LOCAL I;
  %LET I=1;
  &PVAR=0;
  %DO %UNTIL(%SCAN(&RLIST,&I)=);
      &PVAR = &PVAR + %SCAN(&RLIST,&I)*&CPREF%SCAN(&RLIST,&I);
      %LET I=%EVAL(&I+1);
  %END;

%MEND SCOREVAR;

data mock_scored_cells;
   length case $20;
   /* published CNA (Community NonDual Aged) coefficients from
      Program/C2824T2N.sas, used as the &CPREF-prefixed vars SCOREVAR
      expects */
   CNA_F65_69 = 0.33;
   CNA_F70_74 = 0.395;
   CNA_HCC1   = 0.301;
   CNA_HCC2   = 0.5;

   /* case 1: female 65-69 with HIV/AIDS (HCC1) only */
   case = "female_65_69_hcc1"; F65_69=1; F70_74=0; HCC1=1; HCC2=0;
   %SCOREVAR(PVAR=SCORE_COMMUNITY_NA, RLIST=F65_69 F70_74 HCC1 HCC2, CPREF=CNA_);
   output;

   /* case 2: female 70-74 with sepsis (HCC2) only */
   case = "female_70_74_hcc2"; F65_69=0; F70_74=1; HCC1=0; HCC2=1;
   %SCOREVAR(PVAR=SCORE_COMMUNITY_NA, RLIST=F65_69 F70_74 HCC1 HCC2, CPREF=CNA_);
   output;

   /* case 3: no age/sex cell, both HCCs (illustrates additivity) */
   case = "hcc1_and_hcc2_only"; F65_69=0; F70_74=0; HCC1=1; HCC2=1;
   %SCOREVAR(PVAR=SCORE_COMMUNITY_NA, RLIST=F65_69 F70_74 HCC1 HCC2, CPREF=CNA_);
   output;
run;

proc print data=mock_scored_cells noobs;
   var case f65_69 f70_74 hcc1 hcc2 score_community_na;
   title 'SCOREVAR dot-product against published CNA coefficients';
run;
