function p = proj_path(varargin)
%PROJ_PATH  Absolute path inside the Team 11 repository.
%   p = proj_path('src','data','aircraft','cca_requirements_x2.json')
%   Works whether or not team11_main.prj is open, and from any current
%   folder, so scripts never depend on where MATLAB happens to be.
try
    root = char(currentProject().RootFolder);
catch
    % No project open: this file lives in <root>/utilities/
    root = fileparts(fileparts(mfilename('fullpath')));
end
p = fullfile(root, varargin{:});
end
