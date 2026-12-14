function j = perf_setSegments(j, typeName, field, value)
%PERF_SETSEGMENTS Set FIELD to VALUE on every strike-mission segment of TYPENAME.
    segs = j.missions.carrier_strike.segments;
    isCell = iscell(segs); if ~isCell, segs = num2cell(segs); end
    for k = 1:numel(segs)
        if strcmp(segs{k}.type, typeName), segs{k}.(field) = value; end
    end
    if ~isCell, segs = [segs{:}]; end
    j.missions.carrier_strike.segments = segs;
end
