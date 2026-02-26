close all; clear;%clc
addpath(genpath('/net/hico/data/users/hao/My_Experiments/Data'));
addpath(genpath('/net/hico/data/users/hao/My_Experiments/2016_Semisupervised_clustering'));
addpath(genpath('/net/hico/data/users/hao/My_Experiments/DPMM_variational/vdpgm-bj'));
%%
% rand('seed',0); randn('seed',0);

load SpecTIR_area1_labeled_data_tr.mat;

r = 20; % uh,pu=20; galv=10

Xall = X';
Yall = y';

% Normalization
[Xall_n, ~] = normalizationfcn(Xall,Xall,2);
% Xall_n = Xall;

% PCA
m = mean(Xall_n,2);
Xall_n = bsxfun(@minus,Xall_n,m);
[T, Xall_r] = pca(Xall_n,r);
% Xall_r = Xall_n;


        
% % Gibbs Sampling
% options = [];
% options.num_iters = 30;
% options.n_components = 40; % initial # components
% options.prior_r = 1e-1; % 1e-1, 1
% options.prior_alpha = 1; % Dirichlet prior 1, 5, 10, 20
% options.isSamplingDPparameter = 0; % update alpha or not
% % options.prior_S = 0.05 *eye(size(Xall_r,1)); % 0.05
% Xall_r_centered = (Xall_r - repmat(mean(Xall_r,2),1,size(Xall_r,2)));
% options.prior_S = 2*diag(diag(Xall_r_centered * Xall_r_centered')) / size(Xall_r,2);
% 
% [hist_assignments, Ls] = dpmix_infer(Xall_r', options);
% 
% cluster_labels = zeros(size(Xall_r,2),1);
% [~, sample_id] = max(Ls(end-9:end));
% sample_id = options.num_iters - 10 + sample_id;
% for j = 1:length(cluster_labels)
%     cluster_labels(j) = find(hist_assignments{end}(j,:)==1);
% end



% Variational Inference
opts = mkopts_bjrnd(40);
opts.alpha = 10; % fixed during inference
Xall_r_centered = (Xall_r - repmat(mean(Xall_r,2),1,size(Xall_r,2)));
opts.B0 = 1*diag(diag(Xall_r_centered * Xall_r_centered')) / size(Xall_r,2);
opts.get_q_of_z = 1;
start_time = clock;
result = vdpgm_bj(Xall_r, opts);
[~, cluster_labels] = max(result.q_of_z, [], 2);



% merge clusters with labeled data from the same class

% delete small clusters
tab = tabulate(cluster_labels);
small_cluster_id = find(tab(:,2) < 20);
small_id = ismember(cluster_labels, small_cluster_id);
cluster_labels(find(small_id==1)) = [];
Yall(find(small_id==1)) = [];
Xall(:,find(small_id==1)) = [];

cluster_unique = unique(cluster_labels);
for i = 1:length(cluster_unique)
    cluster_labels(find(cluster_labels==cluster_unique(i))) = i;
end


num_cluster = length(unique(cluster_labels));
NMI = NormalizedMutualInfo(Yall, cluster_labels);
RI = RandIndex(Yall, cluster_labels);


[num_cluster NMI RI]

% X=Xall'; y=Yall'; y_cluster=cluster_labels;
