function w = welfare(sc, chi_g, consistent, T)
p = sc.par;
if nargin < 2 || isempty(chi_g), chi_g = p.CHI_G; end
if nargin < 3 || isempty(consistent), consistent = true; end
if nargin < 4, T = sc.T; end
disc = p.BETTA.^(0:T-1)'; types = {'R','NR'}; A = [sc.ss.a; sc.path.a(1:T-1)]; h = sc.path.h(1:T);
for k = 1:2
    c = sc.path.(['c' types{k}])(1:T); cs = sc.ss.(['c' types{k}]);
    x = c - p.VARSIGMA*[cs; c(1:end-1)]./A; xs = cs*(1 - p.VARSIGMA/sc.ss.a);
    assert(all(x > 0), 'Negative surplus consumption');
    th = ones(T,1); if consistent, th = sc.path.(['theta' types{k}])(1:T); end
    u = log(x) - p.KAPPA*th.*h.^(1+p.PHI)/(1+p.PHI); us = log(xs) - p.KAPPA*sc.ss.h^(1+p.PHI)/(1+p.PHI);
    w.priv(k) = sum(disc.*(u - us));
end
w.pub = sum(disc.*log(sc.path.cG(1:T)/sc.ss.cG));
w.priv(3) = p.OMEGA*w.priv(2) + (1-p.OMEGA)*w.priv(1);
v = exp((1-p.BETTA)/(1+chi_g)*(w.priv + chi_g*w.pub)) - 1;
w.R = v(1); w.NR = v(2); w.S = v(3);
end
