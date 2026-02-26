% Created by Hao, March 2016

clear;clc;

[Y,z] = drawGmm(200);

figure,
subplot(1,3,1);
title('Data with true labels','FontSize',12);
scatterMixture(Y,z);

%% Gibbs sampling
tic
params = dpmm(Y,100);
toc

subplot(1,3,2);
title('Clustering - Gibbs sampling','FontSize',12);
scatterMixture(Y,params(end).classes);


%% Variational inference

opts = mkopts_bj(10);
opts.sis = 10;
% opts.sis = 5;
% opts = mkopts_bjrnd(10);
% opts = mkopts_vdp;
opts.get_q_of_z = 1;
result = vdpgm(Y', opts);

[~, assign] = max(result.q_of_z, [], 2);

% figure,
% subplot(1,2,1);
% title('generative clusters');
% scatterMixture(Y,z);
subplot(1,3,3);
title('Clustering - Variational inference','FontSize',12);
scatterMixture(Y,assign);


