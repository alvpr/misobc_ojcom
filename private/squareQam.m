function x = squareQam(M)
%SQUAREQAM Unit mean energy, in-phase coordinate varying fastest.
axis = (1-sqrt(M):2:sqrt(M)-1)/sqrt(2*(M-1)/3);
x = reshape(axis.'+1i*axis,1,[]);
end
