function d = reproduce(trials,folder,seed,plotFigures)
%REPRODUCE Simulate Figures 2-10 from DOI 10.1109/OJCOMS.2025.3614772.
%   reproduce(2000)                  short run, interactive figures
%   d = reproduce(1e6,"figures")     paper sample count, save PDF, PNG and MAT
%   d = reproduce(2000,"",123,false) return arrays only
arguments
    trials (1,1) double {mustBeInteger,mustBePositive,mustBeFinite} = 1e6
    folder (1,1) string = ""
    seed (1,1) double {mustBeInteger,mustBeInRange(seed,0,4294967274)} = 2025
    plotFigures (1,1) logical = true
end
previous = rng;
restore = onCleanup(@() rng(previous));
d = simulate(trials,seed);
d.seed = seed;
d.trials = trials;
d.snr = 0:2:40;
d.a = 0.5:0.01:1;
d.f2a = distances(4,4,d.a);
d.f2b = distances(16,4,d.a);
d.f2c = distances(16,16,d.a);
% Figure 5(c). Each row sets a different P_d/P. Noise variance is one.
P = 10.^(d.snr/10);
Pd = [0;0.05;0.1;0.25;0.5]*P;
alpha = 0.5;
d.f5c = 10*log10(P./(1+Pd.*P.^(-alpha)));
if folder ~= ""
    if ~isfolder(folder)
        mkdir(folder);
    end
    save(fullfile(folder,"results.mat"),'-struct','d')
end
if plotFigures
    drawFigures(d,folder)
end
end

function y = distances(M,N,a)
% Minimum distance between points carrying distinct labels per stream.
[x,z] = ndgrid(squareQam(M),squareQam(N));
dx = x(:)-x(:).';
dz = z(:)-z(:).';
y = zeros(3,numel(a));
for k = 1:numel(a)
    delta = abs(sqrt(a(k))*dx+sqrt(1-a(k))*dz);
    y(1,k) = min(delta(dx~=0));
    y(2,k) = min(delta(dz~=0));
end
y(3,:) = sqrt(y(1,:).*y(2,:));
end
