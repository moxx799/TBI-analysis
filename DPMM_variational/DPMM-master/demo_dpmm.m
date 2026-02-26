% Copyright (C) 2007 Jacob Eisenstein: jacobe at mit dot edu
% distributable under GPL, see README.txt
clear;clc;

[Y,z,mu,ss,p] = drawGmm(200);
figure,
subplot(1,3,1);
title('generative clusters');
scatterMixture(Y,z);

%% Gibbs sampling
tic
params = dpmm(Y,100);
toc

subplot(1,3,2);
title('dpmm clustering');
scatterMixture(Y,params(end).classes);


%% Variational inference
opts.K = 50;
tic
[params, gammas, assign] = vdpmm(Y,opts);
toc

subplot(1,3,3);
title('vdpmm clustering');
scatterMixture(Y,assign);


