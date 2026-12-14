function out = perf_PSC()
%PERF_PSC Converged PSC (X2) strike sizing in the form the Performance & Mission
%   Ops tests use. Wraps the team helper x2_sized_design (cached per session,
%   resized automatically when cca_requirements_x2.json changes).
    D = x2_sized_design();
    fp = D.result.final_pass;
    out.disc        = D.disc;
    out.converged   = D.result.converged;
    out.W_TO        = D.result.W_TO;
    out.OEW         = fp.OEW;
    out.W_payload   = fp.W_payload;
    out.fuel_loaded = fp.W_fuel_total;
    out.fuel_burned = fp.W_fuel_burned;
    out.reserve     = fp.W_fuel_reserve;
    out.radius_nm   = fp.radius_nm;
    out.capacity    = D.disc.geom.fuel_capacity_lb;
    out.segments    = D.disc.missions;
    out.log         = fp.mission.log;
end
