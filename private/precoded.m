function [result,rs] = precoded(P,n,alpha,trials,scenario)
%PRECODED Two-user Rayleigh channel with unit receiver noise.
% Each row is an independent realization. Columns index antennas or users.
% P is the total transmit power. n is N. The caller supplies alpha.
% c, p, x are W_0i, W_i, and the gain of the undesired private symbol.
% ce and pe are their estimated common and desired private magnitudes.
unequal = scenario == "unequal";
variance = [1 1-0.9*unequal]; % sigma_i^2, Section III
fraction = P^(-alpha);
if scenario == "noise" || isinf(alpha)
    fraction = 0;
end
estimateVariance = variance*(1-fraction);
blind = fraction==1; % At 0 dB the estimate vanishes. Use random beam directions.
if blind
    estimateVariance = variance;
end
sdPower = P*fliplr(variance)/sum(variance); % P_1 sigma_1^2 = P_2 sigma_2^2
rsPower = P;
if scenario == "noise"
    % Section VIII-B, Eq. (11) has one interfering private stream.
    share = (1-0.95)/2;
    sdPower = sdPower/(1+0.5*P^(1-alpha));
    rsPower = P/(1+share*P^(1-alpha));
end
% weight is beta_1 log2(M_0) / R_1. The private alphabet is 4-QAM.
if n == 4
    candidates = [0.9 0.95 0.975];
    weight = 1/2;
else
    candidates = [0.6 0.8 0.9];
    weight = 1/3;
end
sd = zeros(1,2);
noma = zeros(1,2);
errors = zeros(2,3);
for start = 1:4096:trials
    m = min(4096,trials-start+1);
    h1 = sqrt(estimateVariance(1))*cn(m,n);
    h2 = sqrt(estimateVariance(2))*cn(m,n);
    [c,p,x,ce,pe] = beams(h1,h2,variance*fraction,blind);
    if n == 4 || unequal
        A = squareQam(2^n);
        id = randi(numel(A),m,2);
        tx = reshape(A(id),m,2).*sqrt(sdPower);
        y = p.*tx + x.*fliplr(tx) + cn(m,2);
        for u = 1:2
            [~,ix] = min(abs(y(:,u)-p(:,u)*sqrt(sdPower(u))*A),[],2);
            sd(u) = sd(u)+nnz(ix~=id(:,u));
        end
    end
    if unequal
        % With perfect CSIR the receiver sees the actual projected channel.
        gain = abs(c);
        a = 0.85+0.1*(n==4);
        points = sqrt(P*(1-a))*A.' + sqrt(P*a)*A;
        index = randi(numel(points),m,1);
        y = gain.*points(index) + cn(m,2);
        for u = 1:2
            [~,ix] = min(abs(y(:,u)-gain(:,u)*points(:).'),[],2);
            stride = numel(A)^(u-1);
            noma(u) = noma(u)+nnz(mod(floor((ix-1)/stride),numel(A)) ~= ...
                mod(floor((index-1)/stride),numel(A)));
        end
        continue
    end
    % C and B are the unit-energy common and private source alphabets.
    C = squareQam(2^n);
    B = squareQam(4);
    fixed = candidates(2);
    fixedSplit = fixed*ones(m,1);
    if scenario == "equal"
        splits = [selectPower(ce,pe,P,C,B,candidates),fixedSplit];
    else
        splits = fixedSplit;
    end
    for j = 1:size(splits,2)
        a = splits(:,j);
        % P_0 = aP and P_1 = P_2 = (1-a)P/2.
        common = c.*sqrt(rsPower*a);
        private = p.*sqrt(rsPower*(1-a)/2);
        ic = randi(numel(C),m,1);
        ip = randi(4,m,2);
        y = common.*reshape(C(ic),[],1) + private.*B(ip) + ...
            x.*sqrt(rsPower*(1-a)/2).*B(fliplr(ip)) + cn(m,2);
        % Joint ML over common and desired private symbols, with the
        % other user's private term treated as noise (Section IV-B).
        [bc,bp] = ndgrid(C,B);
        for u = 1:2
            grid = common(:,u)*bc(:).' + private(:,u)*bp(:).';
            [~,ix] = min(abs(y(:,u)-grid),[],2);
            [dc,dp] = ind2sub(size(bc),ix);
            errors(j,u) = errors(j,u)+nnz(dc~=ic);
            if u == 1
                errors(j,3) = errors(j,3)+nnz(dp~=ip(:,u));
            end
        end
    end
end

% Take the worse common-stream SER only after counting all trials.
rs = (weight*max(errors(:,1:2),[],2)+(1-weight)*errors(:,3)).'/trials;
switch scenario
    case "unequal"
        result = [sd noma].'/trials;
    case "noise"
        result = [sd(1)/trials rs(1)];
    otherwise
        result = sd(1)/trials;
end
end

function [c,p,x,ce,pe] = beams(h1,h2,err,blind)
% h1,h2 represent estimated channels. g1,g2 are actual channels.
% In the zero-estimate case, h1,h2 only specify random beam directions.
% w1,w2 are normalized ZF projections. w is the common beam.
inner = @(a,b) sum(conj(a).*b,2);
unit = @(a) a./vecnorm(a,2,2);
v1 = unit(h1);
v2 = unit(h2);
w1 = unit(h1-v2.*inner(v2,h1));
w2 = unit(h2-v1.*inner(v1,h2));
pe = abs([inner(h1,w1) inner(h2,w2)]);
a = h1./sqrt(1+pe(:,1).^2);
b = h2./sqrt(1+pe(:,2).^2);
ab = inner(a,b);
w = unit((inner(b,b)-abs(ab)).*a + ...
    (inner(a,a)-abs(ab)).*b.*exp(-1i*angle(ab)));
ce = abs([inner(h1,w) inner(h2,w)]);
if all(err==0)
    c = ce;
    p = pe;
    x = zeros(size(c));
    return
end
g1 = (~blind)*h1+sqrt(err(1))*cn(size(h1,1),size(h1,2));
g2 = (~blind)*h2+sqrt(err(2))*cn(size(h2,1),size(h2,2));
c = [inner(g1,w) inner(g2,w)];
if blind
    ce(:) = 0;
    pe(:) = 0;
end
w1 = w1.*exp(1i*angle(inner(h1,w)));
w2 = w2.*exp(1i*angle(inner(h2,w)));
p = [inner(g1,w1) inner(g2,w2)];
x = [inner(g1,w2) inner(g2,w1)];
end

function a = selectPower(c,p,P,C,B,choices)
% Square QAM with aligned phases factors into two identical real axes.
% Constants independent of a cancel in the sum-rate maximization.
C = unique(real(C));
B = unique(real(B));
[cc,bb] = ndgrid(C,B);
score = zeros(size(c,1),numel(choices));
for j = 1:numel(choices)
    gc = c(:)*sqrt(P*choices(j));
    gp = p(:)*sqrt(P*(1-choices(j))/2);
    joint = penalty(gc*cc(:).'+gp*bb(:).');
    % I(C;Y) = I(C,B;Y) - I(B;Y|C), and similarly for B.
    common = reshape(penalty(gp*B)-joint,[],2);
    private = reshape(penalty(gc*C)-joint,[],2);
    score(:,j) = min(common,[],2)+sum(private,2);
end
[~,ix] = max(score,[],2);
a = reshape(choices(ix),[],1);
end

function v = penalty(z)
% H(index | real observation), uniform input, Gaussian variance 1/2.
% Integrate log likelihood ratios by Gauss-Hermite quadrature. Symmetry
% pairs points at opposite ends of the list, even for superpositions.
persistent nodes weights
if isempty(nodes)
    b = sqrt((1:15)/2);
    [V,D] = eig(diag(b,1)+diag(b,-1));
    nodes = diag(D);
    weights = V(1,:).^2;
end
v = zeros(size(z,1),1);
for k = 1:size(z,2)/2
    delta = z-z(:,k);
    for j = 1:numel(nodes)
        v = v + weights(j)*log2(sum(exp(delta.*(2*nodes(j)-delta)),2));
    end
end
v = 2*v/size(z,2);
end


