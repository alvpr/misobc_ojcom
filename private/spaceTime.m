function st = spaceTime(P,trials)
%SPACETIME Figures 3, 4, 8, 9 and 10. Stream order is common, U1, U2.
rs8 = splitGrid(16,4,0.95);
rs6 = splitGrid(16,2,0.95);
rs4 = splitGrid(4,2,0.85);
noma8 = powerGrid(16,0.95);
noma4 = powerGrid(4,0.85);
ot = squareQam(256).';
% Each row holds SER and BER. The same 256-QAM decisions give ST-OT
% symbol errors and the per-axis errors for orthogonal PAM (ST-NOMA).
strong = detect(ot,P,2,trials);
weak = detect(ot,0.1*P,2,trials);
rs = detect(rs8,P,2,trials);
other = detect(rs8,0.1*P,2,trials);
baseline = referenceSic(P,trials);
st.equal = [mean(rs(1:2,:),1);strong(2,:);strong(1,:);baseline];
a = detect(noma8,P,2,trials);
b = detect(noma8,0.1*P,2,trials);
common = max(rs(1,1),other(1,1));
st.unequal = [(common+rs(2,1))/2;(common+other(3,1))/2; ...
    a(1,1);b(2,1);strong(1,1);weak(1,1)];
r = detect(rs6,P,2,trials);
st.medium = (2*r(1)+r(2))/3;
r = detect(rs8,P,4,trials);
st.high = mean(r(1:2));
r = detect(rs4,P,4,trials);
t = detect(squareQam(16).',P,4,trials);
st.low = [mean(r(1:2));t(2);t(1)];
a = detect(noma4,P,2,trials);
b = detect(noma4,0.1*P,2,trials);
st.noma2 = [a(1);b(2)];
a = detect(noma8,P,4,trials);
b = detect(noma8,0.1*P,4,trials);
st.noma4 = [a(1);b(2)];
end

function grid = splitGrid(M,L,a)
% Unit-energy u. The per-antenna factor sqrt(P/N) is applied in detect.
pam = (1-L:2:L-1)/sqrt((L^2-1)/3);
grid = sqrt(a)*squareQam(M).' + sqrt((1-a)/2)*(pam+1i*reshape(pam,1,1,[]));
end

function grid = powerGrid(M,a)
% Unit-energy w. Here a is the fraction assigned to the weaker user.
x = squareQam(M);
grid = sqrt(1-a)*x.' + sqrt(a)*x;
end

function rates = detect(grid,P,n,trials)
% P includes the user's channel variance by Rayleigh scaling.
% All superpositions here have a Cartesian product as their support.
% Map the sliced coordinates back to their original stream indices.
x = grid(:)*sqrt(P/n);
levels = unique(real(x));
L = numel(levels);
edges = [-Inf; (levels(1:end-1)+levels(2:end))/2; Inf];
slice = @(z) discretize(real(z),edges)+L*(discretize(imag(z),edges)-1);
lookup = zeros(L^2,1);
lookup(slice(x)) = 1:numel(x);
assert(all(lookup>0),'Superposition must be a complete square grid.')
if iscolumn(grid)
    labels = [(0:L^2-1).' mod((0:L^2-1).',L)];
else
    dims = size(grid);
    labels = mod(floor((0:numel(x)-1).'./cumprod([1 dims(1:end-1)])),dims);
end
counts = zeros(size(labels,2),2);
bitLabels = labels;
if n==2
    % First column is square QAM, remaining columns are PAM coordinates.
    % The two power-domain QAM streams in Fig. 4/9 require SER only.
    bitLabels = grayLabels(labels);
end
for first = 1:4096:trials
    m = min(4096,trials-first+1);
    h = cn(m,n);
    g = sum(abs(h).^2,2);
    tx = randi(numel(x),m,1);
    if n == 2
        % Section V. Independent slot noises have combined variance 1/g.
        y = x(tx)+cn(m,1)./sqrt(g);
        rx = lookup(slice(y));
    else
        rx = pairML(h,g,x,tx,levels,edges,lookup);
    end
    counts(:,1) = counts(:,1)+sum(labels(tx,:)~=labels(rx,:),1).';
    if n==2 && (iscolumn(grid) || ndims(grid)==3)
        counts(:,2) = counts(:,2)+bitErrors(bitLabels(tx,:),bitLabels(rx,:),max(labels)+1);
    end
end
rates = counts/trials;
end

function rx = pairML(h,g,x,tx,levels,edges,lookup)
% Jafarkhani code. Positions 1 and 4 have normalized Gram matrix
% [1 rho; rho 1]. The other pair has the same marginal error law.
% Generate matched-filter noise with this covariance, then condition
% on position 4 and slice position 1 exactly, avoiding M^2 searches.
m = numel(tx);
rho = 2*real(conj(h(:,1)).*h(:,4)-conj(h(:,2)).*h(:,3))./g;
z = cn(m,2)./sqrt(g);
rotated = x.'*exp(1i*pi/4);
x4 = reshape(rotated(randi(numel(x),m,1)),[],1);
y1 = x(tx)+rho.*x4+z(:,1);
y4 = x4+rho.*x(tx)+rho.*z(:,1)+sqrt(max(0,1-rho.^2)).*z(:,2);
u = y1-rho*rotated;
ir = discretize(real(u),edges);
iq = discretize(imag(u),edges);
metric = abs(y4-rotated).^2 + ...
    levels(ir).*(levels(ir)-2*real(u)) + levels(iq).*(levels(iq)-2*imag(u));
[~,j] = min(metric,[],2);
k = (1:m).'+m*(j-1);
rx = lookup(ir(k)+numel(levels)*(iq(k)-1));
end

function rate = referenceSic(P,trials)
% Fig. 3 baseline [24], common Alamouti block with perfect SIC.
C = sqrt(0.95*P/2)*squareQam(16);
B = sqrt(0.05*P/2)*squareQam(4);
[b1,b2] = ndgrid(B,B);
count = zeros(2,2);
labels = grayLabels((0:15).');
for first = 1:4096:trials
    m = min(4096,trials-first+1);
    h = cn(m,2);
    z = sum(h.*cn(m,2),2);
    g = sum(abs(h).^2,2);
    ic = randi(16,m,1);
    b = B(randi(4,m,4));
    y = g.*reshape(C(ic),[],1)+sum(abs(h).^2.*b(:,1:2),2)+ ...
        conj(h(:,1)).*h(:,2).*sum(b(:,3:4),2)+z;
    [~,dc] = min(abs(y-g*C),[],2);
    grid = h(:,1)*b1(:).'+h(:,2)*b2(:).';
    ix = randi(16,m,1);
    % Unit slot noise after ideal cancellation.
    z = z./sqrt(g);
    y = grid((1:m).'+m*(ix-1))+z;
    [~,dx] = min(abs(y-grid),[],2);
    tx = [labels(ic,1) floor((ix-1)/4)];
    rx = [labels(dc,1) floor((dx-1)/4)];
    count = count+[sum(tx~=rx,1).' bitErrors(tx,rx,[16 4])];
end
rate = mean(count,1)/trials;
end

function bits = grayLabels(labels)
% Reflect the binary code separately along each QAM axis and each PAM.
gray = @(v) bitxor(v,floor(v/2));
L = sqrt(max(labels(:,1))+1);
bits = gray(labels);
bits(:,1) = gray(mod(labels(:,1),L))+L*gray(floor(labels(:,1)/L));
end

function errors = bitErrors(tx,rx,sizes)
bits = log2(sizes);
delta = bitxor(tx,rx);
errors = zeros(numel(bits),1);
for j = 1:max(bits)
    errors = errors+sum(bitget(delta,j),1).';
end
errors = errors./bits(:);
end
