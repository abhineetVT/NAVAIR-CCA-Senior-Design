classdef ScaledCcaAero < CcaAero
%SCALEDCCAAERO  CcaAero with CD0 multiplied by a constant (sensitivity studies
%   only). CcaAero's drag properties are immutable, so the scale is applied by
%   overriding cd0_buildup. Not used by the normal sizing runs.
    properties (SetAccess = immutable)
        cd0_scale = 1
    end
    methods
        function obj = ScaledCcaAero(geom, c)
            obj@CcaAero(geom);
            obj.cd0_scale = c;
        end
        function CD0 = cd0_buildup(obj, state)
            CD0 = obj.cd0_scale * cd0_buildup@CcaAero(obj, state);
        end
    end
end
