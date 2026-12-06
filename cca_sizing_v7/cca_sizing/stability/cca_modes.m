function md = cca_modes(A, axis_set)
%CCA_MODES  Modal decomposition (course Section 4) and mode identification.
%
%   axis_set = 'lon' : short period = faster complex pair, phugoid = slower pair
%   axis_set = 'lat' : Dutch roll = complex pair, roll = fastest real root,
%                      spiral = slowest real root
%   For each mode: lambda, wn, zeta, tau (real roots), T2 (time to double,
%   real roots with lambda > 0), right eigenvector v and left eigenvector w
%   (rows of inv(T), so w'*v = 1, as in the course's controllability test).
%   If an expected pair is real (for example an unstable airframe whose
%   short period has split into two real roots) the mode is flagged.

[T, Lam] = eig(A);
lam = diag(Lam);
W = inv(T); % rows are left eigenvectors w_i'

md = struct('name', {}, 'lambda', {}, 'wn', {}, 'zeta', {}, 'tau', {}, 'T2', {}, 'v', {}, 'w', {}, 'idx', {});
cplx = find(imag(lam) > 1e-9);
real_i = find(abs(imag(lam)) <= 1e-9);

if strcmp(axis_set, 'lon')
    wn_c = abs(lam(cplx));
    [~, o] = sort(wn_c, 'descend');
    cplx = cplx(o);
    if length(cplx) == 2
        md(end+1) = one_mode('short period', lam, T, W, cplx(1));
        md(end+1) = one_mode('phugoid', lam, T, W, cplx(2));
    elseif length(cplx) == 1
        % one oscillatory pair: it is the phugoid if the real roots are faster
        if abs(lam(cplx(1))) < max(abs(lam(real_i)))
            md(end+1) = one_mode('phugoid', lam, T, W, cplx(1));
            rname = 'short period (real root)';
        else
            md(end+1) = one_mode('short period', lam, T, W, cplx(1));
            rname = 'phugoid (real root)';
        end
    else
        rname = 'longitudinal real root';
    end
    [~, o] = sort(abs(real(lam(real_i))), 'descend');
    real_i = real_i(o);
    for k = 1:length(real_i)
        md(end+1) = one_mode(rname, lam, T, W, real_i(k));
    end
else
    for k = 1:length(cplx)
        md(end+1) = one_mode('Dutch roll', lam, T, W, cplx(k));
    end
    [~, o] = sort(abs(real(lam(real_i))), 'descend');
    real_i = real_i(o);
    if length(cplx) == 1 && length(real_i) == 2
        md(end+1) = one_mode('roll', lam, T, W, real_i(1));
        md(end+1) = one_mode('spiral', lam, T, W, real_i(2));
    else
        for k = 1:length(real_i)
            md(end+1) = one_mode('lateral real root', lam, T, W, real_i(k));
        end
    end
end
end

function m = one_mode(name, lam, T, W, i)
m.name = name;
m.lambda = lam(i);
m.wn = abs(lam(i));
m.zeta = -real(lam(i))/abs(lam(i));
m.tau = NaN;
m.T2 = NaN;
if abs(imag(lam(i))) <= 1e-9
    if real(lam(i)) < 0
        m.tau = -1/real(lam(i));
    else
        m.T2 = log(2)/real(lam(i));
    end
    m.zeta = NaN;
end
m.v = T(:,i);
m.w = W(i,:).';
m.idx = i;
end
