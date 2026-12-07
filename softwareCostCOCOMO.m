%% Software development cost, COCOMO II.2000 Post-Architecture model
% Lukas Sonnleitner, Avionics & Controls Lead, Team 11
% Software RDT&E line for the X-2 (Fulmar) cost model at about 3M lines of code.
% Model numbers are from the COCOMO II Model Definition Manual, Version 2.1 (USC Center for Software Engineering, 2000).
% Labor rate and the other RDT&E and production lines are from CoDR backup slide B6 (unitCostDAPCA.m run at 9,886 lb).
clear; clc;

%% Size
KSLOC = 3000; % thousand source lines of code, CoDR slide 27 ("about 3M lines"), treated as all new code

%% COCOMO II.2000 calibration constants
A = 2.94; % effort constant [Manual Sec. 1.2]
B = 0.91; % effort exponent base [Manual Sec. 1.2]
C = 3.67; % schedule constant [Manual Sec. 1.2]
D = 0.28; % schedule exponent base [Manual Sec. 1.2]

%% Scale factors, all rated nominal [Manual Sec. 3.1, Table 10]
PREC = 3.72; % precedentedness: carrier UAV autonomy has been done before (X-47B, MQ-25) but is not routine
FLEX = 3.04; % development flexibility: must conform to DO-178C and Navy airworthiness, some freedom in how
RESL = 4.24; % architecture and risk resolution: architecture is PDR work (slide 27), nothing resolved yet
TEAM = 3.29; % team cohesion: no basis to rate it above or below nominal at CoDR
PMAT = 4.68; % process maturity: nominal is CMM Level 2 [Manual Table 15]

E = B + 0.01*(PREC + FLEX + RESL + TEAM + PMAT); % effort exponent [Manual Eq. 12]
F = D + 0.2*(E - B); % schedule exponent [Manual Sec. 1.2, Eq. 2]

%% Effort multipliers for safety-critical flight software (all others nominal = 1.00)
RELY = 1.26; % very high: failure is a risk to human life, flight control is safety critical (slides 27, 34) [Manual Table 17]
CPLX = 1.34; % very high: real-time distributed control over a dual 1553 bus (slide 34) [Manual Table 20]
DOCU = 1.11; % high: DO-178C life-cycle data is more documentation than nominal [Manual Table 22]
TIME = 1.11; % high: assumed 70% use of available execution time on the flight computers [Manual Table 23]
EAF = RELY*CPLX*DOCU*TIME; % effort adjustment factor

%% Labor cost
hr_PM = 152; % hours per person-month [Manual Sec. 3]
rate = 115*313.689/229.594; % $/hr FY2024, engineering rate in unitCostDAPCA.m (2012 $ x CPI-U), $157/hr on B6
mil = 1.2; % +20% modern military factor, same factor unitCostDAPCA.m puts on all labor

%% Case 1: all effort multipliers nominal
PM1 = A*KSLOC^E; % person-months [Manual Eq. 11, all EM = 1]
TDEV1 = C*PM1^F; % months, SCED nominal so PM_NS = PM [Manual Sec. 1.2, Eq. 2]
SW1 = PM1*hr_PM*rate*mil/1e6; % $M FY2024

%% Case 2: safety-critical effort multipliers
PM2 = A*KSLOC^E*EAF; % person-months [Manual Eq. 11]
TDEV2 = C*PM2^F; % months [Manual Sec. 1.2, Eq. 2]
SW2 = PM2*hr_PM*rate*mil/1e6; % $M FY2024

%% Program cost with the new software line
RDTE_other = 873 + 594 + 174 + 79; % $M, B6 engineering + tooling + development support + flight test
PROD = 8230; % $M, B6 production total for 500 aircraft (engine GFE)
Q = 500; % aircraft, RFP 4(j)

RDTE1 = RDTE_other + SW1;
RDTE2 = RDTE_other + SW2;
UC1 = (RDTE1 + PROD)/Q; % $M per aircraft including RDT&E
UC2 = (RDTE2 + PROD)/Q;

fprintf('Nominal: %.0f PM, %.0f months, software $%.0fM, RDT&E $%.0fM, unit cost incl. RDT&E $%.1fM\n', PM1, TDEV1, SW1, RDTE1, UC1);
fprintf('Safety-critical: %.0f PM, %.0f months, software $%.0fM, RDT&E $%.0fM, unit cost incl. RDT&E $%.1fM\n', PM2, TDEV2, SW2, RDTE2, UC2);
