function [T_dry, D, LD] = perf_thrustDrag(disc, W, alt_ft, M)
%PERF_THRUSTDRAG Dry (intermediate) thrust available and drag in level flight
%   at weight W (lb), altitude alt_ft and Mach M, from the sizing-code
%   propulsion (thrust lapse) and aerodynamics (drag polar + wave drag) models.
    st = get_state(alt_ft, M);
    V  = M * st.a;
    q  = 0.5 * st.rho * V^2;
    S  = disc.geom.S_ref;
    CL = W / (q * S);
    CD = disc.aero.compute_CD_at(st, CL, struct());
    D  = q * S * CD;
    LD = CL / CD;
    T_dry = disc.prop.T_SL * disc.prop.thrust_lapse(st, 'max');
end
