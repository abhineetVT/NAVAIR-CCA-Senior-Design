function path = perf_variantJson(modFcn, tag)
%PERF_VARIANTJSON Write a temporary copy of the X-2 requirements JSON after
%   applying modFcn(j) -> j, for trade studies. Returns the temp file path.
    j = jsondecode(fileread(proj_path('src','data','aircraft','cca_requirements_x2.json')));
    j = modFcn(j);
    path = fullfile(tempdir, sprintf('x2_variant_%s.json', tag));
    fid = fopen(path, 'w'); fprintf(fid, '%s', jsonencode(j)); fclose(fid);
end
