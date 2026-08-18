/* jenner-check autoexec for t001_sg_daily_report
   Prepares WORK.DPS_APPLY_INFO&day. so "S & G Daily Report.sas" can run unmodified.

   %datechange() is reproduced verbatim from this same org's sibling repo
   OneyOperationSupport/Macro-Sysinfo ("Macro & Sysinfo.sas") -- it is the
   macro the daily report calls but does not itself define. &day. is derived
   the same way that sibling script derives it (call symput off &sysdate),
   so this bundle wires two of the org's own scripts together rather than
   inventing new logic. */

options obs=100; /* cap input rows for the captured run */

%macro datechange(var);
year_update=substr(&var,1,4)*1;
month_update=substr(&var,6,2)*1;
day_update=substr(&var,9,2)*1;
hour_update=substr(&var,12,2)*1;
minut_update=substr(&var,15,2)*1;
sec_update=substr(&var,18,2)*1;
date_update=mdy(month_update,day_update,year_update);format date_update date10.;
&var._update=dhms(date_update,hour_update,minut_update,sec_update);
format &var._update datetime.;
%mend datechange;

data _null_;
    call symput("day",left(compress(put("&sysdate"d,yymmdd10.),"-"," ")));
run;

/* Sample input, shaped like WORK.DPS_APPLY_INFO&day.: a daily batch of loan
   applications with the APPLYDATE/APPROVETIME/FINISHDATE/INPUTDATE strings
   %datechange() expects ("YYYY-MM-DD-HH.MM.SS"). Two rows are dated
   yesterday (today()-1) so the report's own filter keeps them; the rest
   fall outside the window on purpose, the same way a real day's batch would
   contain more than one day of records. */
data work.dps_apply_info&day.;
    length FULLNAME $20 APPLYCODE $10 APPLYDATE $19 APPROVETIME $19
           FINISHDATE $19 INPUTDATE $19 INPUTER $10 CONTRACTOPER $10
           SIGNCONTRACT $4 DEFPHASES $4 STATUS $10 APPROVER $10
           POSCODE $10 POSNAME $20;
    format PROCFEE SERVICEFEE SUPPORTFEE TOTALDEFPRICE TOTALPRICE 10.2;

    yest_date = put(today()-1,yymmdd10.);
    old_date  = put(today()-9,yymmdd10.);

    FULLNAME="Zhang Wei";     APPLYCODE="AP000101"; INPUTER="op01"; CONTRACTOPER="op01";
    SIGNCONTRACT="Y"; DEFPHASES="3"; STATUS="Approved"; APPROVER="mgr01";
    POSCODE="P001"; POSNAME="Downtown Store"; PROCFEE=50; SERVICEFEE=120; SUPPORTFEE=30;
    TOTALDEFPRICE=3600; TOTALPRICE=3800;
    APPLYDATE   = catx("-",yest_date,"09.12.05");
    APPROVETIME = catx("-",yest_date,"10.03.41");
    FINISHDATE  = catx("-",yest_date,"10.20.09");
    INPUTDATE   = catx("-",yest_date,"08.55.02");
    output;

    FULLNAME="Li Na";         APPLYCODE="AP000102"; INPUTER="op02"; CONTRACTOPER="op02";
    SIGNCONTRACT="Y"; DEFPHASES="6"; STATUS="Approved"; APPROVER="mgr01";
    POSCODE="P002"; POSNAME="Riverside Store"; PROCFEE=80; SERVICEFEE=200; SUPPORTFEE=45;
    TOTALDEFPRICE=6200; TOTALPRICE=6500;
    APPLYDATE   = catx("-",yest_date,"13.40.11");
    APPROVETIME = catx("-",yest_date,"14.02.55");
    FINISHDATE  = catx("-",yest_date,"14.30.00");
    INPUTDATE   = catx("-",yest_date,"13.15.30");
    output;

    FULLNAME="Wang Fang";     APPLYCODE="AP000099"; INPUTER="op01"; CONTRACTOPER="op03";
    SIGNCONTRACT="N"; DEFPHASES="0"; STATUS="Rejected"; APPROVER="mgr02";
    POSCODE="P001"; POSNAME="Downtown Store"; PROCFEE=0; SERVICEFEE=0; SUPPORTFEE=0;
    TOTALDEFPRICE=0; TOTALPRICE=0;
    APPLYDATE   = catx("-",old_date,"09.00.00");
    APPROVETIME = catx("-",old_date,"09.45.10");
    FINISHDATE  = catx("-",old_date,"09.50.00");
    INPUTDATE   = catx("-",old_date,"08.30.00");
    output;

    drop yest_date old_date;
run;
