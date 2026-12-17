function d = simulate(trials,seed)
%SIMULATE Accumulate stream errors before taking the worse common SER.
% Columns are SNR points. Rows follow the legend order in reproduce.m.
snr = 0:2:40;
alpha = [0.25 0.5 1 Inf];
for k = 1:numel(snr)
    fprintf("SNR %2d dB   (%d/%d)\n",snr(k),k,numel(snr))
    rng(seed+k-1,'twister')
    P = 10^(snr(k)/10);
    st = spaceTime(P,trials);
    d.f3a(:,k) = st.equal(:,1);
    d.f3b(:,k) = st.equal(:,2);
    d.f4(:,k) = st.unequal;
    d.f10(:,k) = st.low;
    sd = zeros(4,1);
    rs = zeros(4,2);
    small = zeros(4,2);
    approx = zeros(3,2);
    for j = 1:4
        [sd(j),rs(j,:)] = precoded(P,4,alpha(j),trials,"equal");
        [~,small(j,:)] = precoded(P,2,alpha(j),trials,"equal");
        if j < 4
            approx(j,:) = precoded(P,4,alpha(j),trials,"noise");
        end
    end
    % Fixed allocation for low-quality CSIT, adaptive otherwise.
    best = [rs(1:2,2);rs(3:4,1)];
    d.f5a(:,k) = [sd;approx(:,1)];
    d.f5b(:,k) = [rs(:,2);approx(:,2)];
    d.f6(:,k) = rs(:);
    d.f7(:,k) = [sd;best];
    d.f8a(:,k) = [st.medium;reshape(flipud(small),[],1)];
    d.f8b(:,k) = [st.high;st.low(1);flipud(best)];
    for n = [2 4]
        perfect = precoded(P,n,Inf,trials,"unequal");
        partial = precoded(P,n,0.5,trials,"unequal");
        curves = [perfect(1:2);partial(1:2);perfect(3:4);partial(3:4)];
        if n == 2
            d.f9a(:,k) = [curves;st.noma2];
        else
            d.f9b(:,k) = [curves;st.noma4];
        end
    end
end
end


