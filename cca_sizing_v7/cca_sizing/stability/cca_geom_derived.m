function ac = cca_geom_derived(ac)
%CCA_GEOM_DERIVED  Areas, MACs and aerodynamic-centre stations of the
%   stabilators and fins from their panel inputs. Call it again after you
%   change any panel input (the sizing sweeps do this).

ac.Sh = 2*ac.bh_panel*(ac.crh + ac.cth)/2; % ft^2, exposed both sides (65.9)
lh = ac.cth/ac.crh;
ac.lam_h = lh;
ac.cbar_h = 2/3*ac.crh*(1 + lh + lh^2)/(1 + lh); % ft
ac.ymac_h = ac.bh_panel/3*(1 + 2*lh)/(1 + lh); % ft from the stabilator root
ac.x_ac_h = ac.x_LE_root_h + ac.ymac_h*tan(ac.sweep_LE_h) + 0.25*ac.cbar_h; % ft (31.7)
ac.AR_h = (2*ac.bh_panel)^2/ac.Sh; % (3.41)
ac.bh = 2*(ac.y_root_h + ac.bh_panel); % ft, tip to tip (19.0)

ac.Sv = 2*ac.bv_panel*(ac.crv + ac.ctv)/2; % ft^2, both fins (58.7)
lv = ac.ctv/ac.crv;
ac.cbar_v = 2/3*ac.crv*(1 + lv + lv^2)/(1 + lv); % ft
ac.ymac_v = ac.bv_panel/3*(1 + 2*lv)/(1 + lv); % ft along the fin
ac.x_ac_v = ac.x_LE_root_v + ac.ymac_v*tan(ac.sweep_LE_v) + 0.25*ac.cbar_v; % ft (27.2)
ac.z_ac_v = ac.z_root_v + ac.ymac_v*sin(ac.Gam_v); % ft above body axis (3.1)
ac.y_ac_v = ac.y_root_v + ac.ymac_v*cos(ac.Gam_v); % ft from centreline (3.8)
ac.AR_v = ac.bv_panel^2/(ac.Sv/2)*ac.AR_v_endplate; % per fin (1.23)
end
