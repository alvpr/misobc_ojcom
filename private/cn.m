function z = cn(m,n)
%CN Circular complex Gaussian samples with unit variance.
z = complex(randn(m,n),randn(m,n))/sqrt(2);
end
