/* Mock extract standing in for IPUMS.usa_00002 (same variable names/codes as the INPUT statement). */
libname IPUMS ".";
data IPUMS.usa_00002;
  call streaminit(453);
  do i = 1 to 100;
    YEAR = 2012;
    GRADEATT = 6 + (rand('uniform') > 0.5);
    AGE = 18 + floor(rand('uniform') * 18);
    EMPSTAT = 1 + floor(rand('uniform') * 3);
    SCHLTYPE = 1 + floor(rand('uniform') * 3);
    HISPAN = floor(rand('uniform') * 3);
    SPEAKENG = 1 + floor(rand('uniform') * 6);
    RELATE = 1 + floor(rand('uniform') * 13);
    RACE = 1 + floor(rand('uniform') * 9);
    MARST = 1 + floor(rand('uniform') * 6);
    SEX = 1 + floor(rand('uniform') * 2);
    CITIZEN = 1 + floor(rand('uniform') * 3);
    NCHILD = floor(rand('uniform') * 6);
    YRSUSA2 = floor(rand('uniform') * 6);
    output;
  end;
  drop i;
run;

proc format;
value WORKING_f
  0 = "Not Working"
  1 = "Working"
;
value PRIVATE_f
  0 = "No Private Schooling"
  1 = "Private Schooling"
;
run;

data ipums;
	set IPUMS.usa_00002;
	if GRADEATT in (6,7);
	if age >=18 and age <=35;
run;

ods pdf file = 'finaldraftProcConent.pdf';

proc freq data=ipums;
	table empstat;
RUN;/*dependent variable number 1*/

proc freq data=ipums;
	table schltype;
run;/*second dependent variable */

proc freq data=ipums;
	table yrsusa2;
run;/*test to see if we have missing values*/


data IPUMS.modeledsetFinal;
	set ipums;
	
	if empstat = 1 then working = 1;
	else working = 0;/*dependent variable*/

	if schltype = 3 then private = 1;
	else private = 0;/*dependent variable*/
	
	if hispan = 0 then hispanic = 0;
	else hispanic = 1;

	if age >=18 and age <=24 then adult = 0;
	else adult = 1;

	if speakeng = 1 then noenglish = 1;
	else noenglish = 0;

	if speakeng = 4 then speakverywell = 1;
	else speakverywell = 0;

	if speakeng = 5 then speakwell = 1;
	else speakwell = 0;

	if speakeng = 6 then speaknotwell = 1;
	else speaknotwell = 0;

	if relate = 1 then hhead = 1;
	else hhead = 0;

	if relate = 2 then spouse = 1;
	else spouse = 0;

	if relate = 4 then childlaw = 1;
	else childlaw = 0;

	if relate = 5 then parent = 1;
	else parent = 0;

	if relate = 7 then sibling = 1;
	else sibling = 0;

	if relate = 8 then sibling_in_law = 1;
	else sibling_in_law = 0;

	if relate = 9 then grandchild = 1;
	else grandchild = 0;
	
	if relate = 10 then other_relative = 1;
	else other_relative = 0;

	if relate = 11 then partner_friend_visitor = 1;
	else partner_friend_visitor = 0;

	if relate = 12 then other_nonrelative = 1;
	else other_nonrelative = 0;

	if relate = 13 then inmates = 1;
	else inmates = 0;

	if race = 2 then black = 1;
	else black = 0;
	
	if race = 3 then indian_native = 1;
	else indian_native = 0;

	if race = 4 then chinese = 1;
	else chinese = 0;

	if race = 5 then japanese = 1;
	else japanese = 0;

	if race = 6 then otherasian = 1;
	else otherasian = 0;

	if race = 7 then otherrace = 1;
	else otherrace = 0;

	if race = 8 then tworace = 1;
	else tworace = 0;

	if race = 9 then threeplusrace = 1;
	else threeplusrace = 0;
	
	if marst = 1 then marriedspouse = 1;
	else marriedspouse = 0;

	if marst = 2 then marriednospouse = 1;
	else marriednospouse = 0;

	if marst in (3,4) then seperated = 1;
	else seperated = 0;

	if marst = 5 then widowed = 1;
	else widowed = 0;

	if sex = 1 then male = 1;
	else male = 0;

	if citizen = 1 then bornabroad = 1;
	else bornabroad = 0;

	if citizen = 2 then naturalized = 1;
	else naturalized = 0;

	if citizen = 3 then noncitizen = 1;
	else noncitizen = 0;

	if nchild = 1  then onechild=1;
	else onechild = 0;
	
	if nchild = 2 then twochild = 1;
	else twochild = 0;

	if nchild = 3 then threechild = 1;
	else threechild = 0;

	if nchild >=4 then fourpluschild = 1;
	else fourpluschild = 0;
	
	if yrsusa2 = 1 then live5yrsless = 1;
	else live5yrsless = 0;

	if yrsusa2 = 2 then live6to10yrs = 1;
	else live6to10yrs = 0;

	if yrsusa2 = 3 then live11to15yrs = 1;
	else live11to15yrs = 0;

	if yrsusa2 = 4 then live16to20yrs = 1;
	else live16to20yrs = 0;

	if yrsusa2 = 5 then live21ormoreyrs = 1;
	else live21ormoreyrs = 0;
run;
proc freq data=IPUMS.modeledsetFinal;
	format WORKING WORKING_F.;
	table WORKING;
run;

proc freq data=IPUMS.modeledsetFinal;
	format PRIVATE PRIVATE_F.;
	table PRIVATE;
run;

proc logistic data=IPUMS.modeledsetFinal descending;
	model working = hispanic adult noenglish speakverywell speakwell speaknotwell 
	hhead spouse childlaw sibling sibling_in_law other_relative other_nonrelative 
	black indian_native chinese japanese otherasian otherrace tworace threeplusrace 
	marriedspouse marriednospouse seperated widowed male bornabroad naturalized noncitizen
	onechild twochild threechild live5yrsless live6to10yrs live11to15yrs live16to20yrs live21ormoreyrs;
	output out = results2 pred=predprob;
run;

proc logistic data=IPUMS.modeledsetFinal descending;
	model private = hispanic adult noenglish speakverywell speakwell speaknotwell 
	hhead spouse childlaw sibling sibling_in_law other_relative other_nonrelative black 
	indian_native chinese japanese otherasian otherrace tworace threeplusrace marriedspouse 
	marriednospouse seperated widowed male bornabroad naturalized noncitizen onechild twochild 
	threechild live5yrsless live6to10yrs live11to15yrs live16to20yrs live21ormoreyrs;
	output out=results pred=predprob;
run;
