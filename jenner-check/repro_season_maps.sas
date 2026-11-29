/* Simulated stand-in for work.map in FARS Analysis.sas: 90 points with the
   same variable names (lat, long, Season). Season codes as in the analysis:
   A = Spring, B = Summer, C = Fall, D = Winter. */
data work.map;
	do i = 1 to 90;
		lat  = 30 + mod(i * 7, 17);
		long = -(80 + mod(i * 11, 40));
		Season = substr('AAAABBBBBBCCCDD', mod(i * 4, 15) + 1, 1);
		output;
	end;
	keep lat long Season;
run;

/* The four season datasets, exactly as in the analysis */
data work.Spring;
	set work.map (where=(Season eq "A"));
run;

data work.Summer;
	set work.map (where=(Season eq "B"));
run;

data work.Fall;
	set work.map (where=(Season eq "C"));
run;

data work.Winter;
	set work.map (where=(Season eq "D"));
run;

/* Rows in the dataset each map is drawn from, before and after the change.
   Before: all four PROC SGMAP steps use plotdata=work.Spring.
   After:  each uses its own season dataset. */
proc sql noprint;
	select count(*) into :n_spring from work.Spring;
	select count(*) into :n_summer from work.Summer;
	select count(*) into :n_fall   from work.Fall;
	select count(*) into :n_winter from work.Winter;
quit;

data work.compare;
	length Map $8;
	Map = 'Spring'; Before = &n_spring; After = &n_spring; output;
	Map = 'Summer'; Before = &n_spring; After = &n_summer; output;
	Map = 'Fall';   Before = &n_spring; After = &n_fall;   output;
	Map = 'Winter'; Before = &n_spring; After = &n_winter; output;
run;

title "Points drawn on each seasonal map";
proc print data=work.compare noobs;
run;
title;
