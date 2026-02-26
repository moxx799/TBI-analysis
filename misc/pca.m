function [T,Z] = pca(X,r)
%------------------------------------------------------------------------------------
% Principal Component Analysis 
% 
% Usage:
%   [T,Z] = pca(X,r)
%
% Input:
%   X:   n x d matrix of training samples
%        n -- number of samples
%        d -- dimensionality of training samples
%   r:   number of reduced features 
%
% Output:
%   T: d x r transformation matrix (Z=X*T)
%   Z: n x r matrix of dimensionality reduced samples 
% 
%------------------------------------------------------------------------------------

[d n] = size(X);

if nargin<2
  r = ceil(0.25*d);
end

dat_cov = cov(X');
[eig_vec eig_val] = eig(dat_cov);
diagonals = diag(eig_val);
[eigvsort eigvind] = sort(diagonals);
eig_vec_ord = eig_vec(:,flipud(eigvind));
pc_comp = eig_vec_ord;

T = pc_comp(:,1:r);
Z = T' * X;


    