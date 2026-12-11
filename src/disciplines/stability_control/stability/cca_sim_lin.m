function [t, X] = cca_sim_lin(A, B, x0, U, dt)
%CCA_SIM_LIN  Linear simulation without the Control System Toolbox, using the
%   course's variation-of-constants solution (Section 2) over each time step
%   with the input held constant:
%       x(k+1) = e^{A dt} x(k) + [integral_0^dt e^{A s} ds] B u(k)
%   Both matrices come from one matrix exponential of the augmented matrix
%   [A B; 0 0]*dt. U has one column per time step. Same result as lsim with
%   zero-order hold.

n = size(A,1);
m = size(B,2);
E = expm([A B; zeros(m, n + m)]*dt);
Phi = E(1:n, 1:n);
Gam = E(1:n, n+1:n+m);
N = size(U,2);
X = x0;
t = 0;
for k = 1:N-1
    X(:,k+1) = Phi*X(:,k) + Gam*U(:,k);
    t(k+1) = k*dt;
end
end
