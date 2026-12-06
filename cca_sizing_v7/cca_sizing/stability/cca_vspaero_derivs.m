function v = cca_vspaero_derivs()
%CCA_VSPAERO_DERIVS  Type VSPAERO stability-run results here, then set
%   ac.use_vspaero = true in cca_sc_inputs.m. Any field left as NaN keeps the
%   empirical estimate from cca_aero_derivs.m.
%
%   How to get these numbers from the r4f model:
%   1. OpenVSP > Analysis > VSPAERO. Geometry set = AeroOML (set 3). Method:
%      Vortex Lattice is fine for derivatives at approach Mach.
%   2. Reference: Sref 320 ft^2, bref 32.0 ft, cref 11.05 ft. Set Xcg to the
%      CG you want to analyse (for example the forward CG station). Cm and Cn
%      results are about that point, so make one run per CG, or move them
%      yourself with Cm(new) = Cm(old) + CL*(x_new - x_old)/cbar.
%   3. Flow condition: Mach 0.15, AoA = the trimmed approach alpha the script
%      prints, Beta = 0.
%   4. Preferred: "Stability" tab, Stability Type = Steady. VSPAERO then
%      writes a .stab file with d/dAlpha, d/dBeta, d/dp, d/dq, d/dr columns.
%      CHECK THE HEADER OF YOUR .stab FILE for the units. Everything typed
%      here must be per radian, with rates non-dimensionalised as
%      p*b/(2V), q*c/(2V), r*b/(2V).
%   5. Control derivatives. Define the flaperons and rudders as Control
%      Surface sub-surfaces in OpenVSP, group them in Control Grouping, and
%      VSPAERO adds a d/dDelta column for each group. The stabilator is
%      all-moving, so instead run the case twice with the Stabilator geom's
%      incidence at -2 deg and +2 deg and difference CL and Cm:
%      Cm_ds = (Cm(+2) - Cm(-2))/(4*pi/180).
%   6. Flip signs where VSPAERO's deflection convention differs from the one
%      listed at the top of cca_aero_derivs.m.

v.CLa = NaN;
v.Cma = NaN;
v.CLq = NaN;
v.Cmq = NaN;
v.CLad = NaN; % VSPAERO steady runs do not give alpha-dot terms; leave NaN
v.Cmad = NaN;
v.CL0 = NaN;
v.Cm0 = NaN;
v.CLds = NaN;
v.Cmds = NaN;
v.CYb = NaN;
v.Clb = NaN;
v.Cnb = NaN;
v.CYp = NaN;
v.Clp = NaN;
v.Cnp = NaN;
v.CYr = NaN;
v.Clr = NaN;
v.Cnr = NaN;
v.Clda = NaN;
v.Cnda = NaN;
v.CYdr = NaN;
v.Cldr = NaN;
v.Cndr = NaN;
v.Clds_d = NaN;
end
